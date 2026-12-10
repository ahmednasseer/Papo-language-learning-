/**
 * DynamoDB implementations. Every learner key starts with the user id
 * taken from the verified Firebase token, never from the request body
 * («user ID من التوكن»). One on-demand table keeps the free tier («الباك إند على AWS», «تكلفة الباك إند»).
 */
import { DynamoDBClient, TransactionCanceledException, ConditionalCheckFailedException } from '@aws-sdk/client-dynamodb';
import {
  BatchGetCommand,
  DynamoDBDocumentClient,
  GetCommand,
  PutCommand,
  QueryCommand,
  TransactWriteCommand,
  BatchWriteCommand,
  DeleteCommand,
  UpdateCommand,
  ScanCommand,
} from '@aws-sdk/lib-dynamodb';
import type { AcceptedEvent } from '../domain/events.js';
import type { LearnerState } from '../domain/progress.js';
import { ConflictError, type LearnerRepo, type StoredState } from '../domain/sync.js';
import type { AiStore, UsageKind } from '../domain/ai.js';
import type { LiveClassRecord } from '../domain/live.js';
import type { ClassRepo, TeacherApplication, TeacherRepo } from '../domain/teaching.js';

const pk = (userId: string) => `USER#${userId}`;
const eventSk = (eventId: string) => `EVENT#${eventId}`;
const STATE_SK = 'STATE';
/** Items that are not about one learner. */
const GLOBAL_PK = 'GLOBAL';
const CLASSES_PK = 'CLASSES';

function doc(client: DynamoDBClient): DynamoDBDocumentClient {
  return DynamoDBDocumentClient.from(client, { marshallOptions: { removeUndefinedValues: true } });
}

export class DynamoLearnerRepo implements LearnerRepo {
  private readonly doc: DynamoDBDocumentClient;

  constructor(
    private readonly table: string,
    client: DynamoDBClient = new DynamoDBClient({}),
  ) {
    this.doc = doc(client);
  }

  async seen(userId: string, ids: readonly string[]): Promise<Set<string>> {
    const found = new Set<string>();
    for (let i = 0; i < ids.length; i += 100) {
      const chunk = ids.slice(i, i + 100);
      const res = await this.doc.send(
        new BatchGetCommand({
          RequestItems: {
            [this.table]: {
              Keys: chunk.map((id) => ({ pk: pk(userId), sk: eventSk(id) })),
              ProjectionExpression: 'sk',
            },
          },
        }),
      );
      for (const item of res.Responses?.[this.table] ?? []) {
        found.add(String(item['sk']).slice('EVENT#'.length));
      }
    }
    return found;
  }

  async commit(userId: string, events: readonly AcceptedEvent[], state: LearnerState, expectedRev: number): Promise<void> {
    // A transaction takes up to 100 items: state + 99 events. Bigger
    // batches are split; only the last one carries the state and the lock.
    try {
      for (let i = 0; i < events.length; i += 99) {
        const chunk = events.slice(i, i + 99);
        const last = i + 99 >= events.length;
        await this.doc.send(
          new TransactWriteCommand({
            TransactItems: [
              ...chunk.map((e) => ({
                Put: {
                  TableName: this.table,
                  Item: { pk: pk(userId), sk: eventSk(e.eventId), ...e },
                  // Append-only: an event is never overwritten («سجل إجابات ما يتعدّلش»).
                  ConditionExpression: 'attribute_not_exists(sk)',
                },
              })),
              ...(last
                ? [
                    {
                      Put: {
                        TableName: this.table,
                        Item: { pk: pk(userId), sk: STATE_SK, state, rev: expectedRev + 1 },
                        ConditionExpression: expectedRev === 0 ? 'attribute_not_exists(sk) OR rev = :r' : 'rev = :r',
                        ExpressionAttributeValues: { ':r': expectedRev },
                      },
                    },
                  ]
                : []),
            ],
          }),
        );
      }
    } catch (e) {
      if (e instanceof TransactionCanceledException) throw new ConflictError();
      throw e;
    }
  }

  async state(userId: string): Promise<StoredState | null> {
    const res = await this.doc.send(new GetCommand({ TableName: this.table, Key: { pk: pk(userId), sk: STATE_SK } }));
    const s = res.Item?.['state'] as LearnerState | undefined;
    return s === undefined ? null : { state: s, rev: Number(res.Item?.['rev'] ?? 0) };
  }

  /** «مسح الحساب»: everything under the user's key goes (events, state, AI usage, consent). */
  async deleteAll(userId: string): Promise<void> {
    let start: Record<string, unknown> | undefined;
    do {
      const page = await this.doc.send(
        new QueryCommand({
          TableName: this.table,
          KeyConditionExpression: 'pk = :p',
          ExpressionAttributeValues: { ':p': pk(userId) },
          ProjectionExpression: 'pk, sk',
          ...(start ? { ExclusiveStartKey: start } : {}),
        }),
      );
      const keys = page.Items ?? [];
      for (let i = 0; i < keys.length; i += 25) {
        await this.doc.send(
          new BatchWriteCommand({
            RequestItems: {
              [this.table]: keys.slice(i, i + 25).map((k) => ({ DeleteRequest: { Key: { pk: k['pk'], sk: k['sk'] } } })),
            },
          }),
        );
      }
      start = page.LastEvaluatedKey;
    } while (start);
  }
}

/** AI usage counters, consent and reports (ADR-0010, «موافقة قبل الـ AI», «مسح الحساب»). */
export class DynamoAiStore implements AiStore {
  private readonly doc: DynamoDBDocumentClient;
  constructor(
    private readonly table: string,
    client: DynamoDBClient = new DynamoDBClient({}),
  ) {
    this.doc = doc(client);
  }

  private async bump(key: { pk: string; sk: string }, limit: number, ttlDays = 3): Promise<boolean> {
    try {
      await this.doc.send(
        new UpdateCommand({
          TableName: this.table,
          Key: key,
          UpdateExpression: 'ADD used :one SET expiresAt = if_not_exists(expiresAt, :ttl)',
          ConditionExpression: 'attribute_not_exists(used) OR used < :limit',
          ExpressionAttributeValues: { ':one': 1, ':limit': limit, ':ttl': Math.floor(Date.now() / 1000) + ttlDays * 86400 },
        }),
      );
      return true;
    } catch (e) {
      if (e instanceof ConditionalCheckFailedException) return false;
      throw e;
    }
  }

  async consume(userId: string, day: string, kind: UsageKind, limit: number, globalLimit: number) {
    if ((await this.used(userId, day, kind)) >= limit) return 'user_limit' as const;
    if (!(await this.bump({ pk: GLOBAL_PK, sk: `AIUSE#${day}` }, globalLimit))) return 'global_limit' as const;
    if (!(await this.bump({ pk: pk(userId), sk: `AIUSE#${kind}#${day}` }, limit))) return 'user_limit' as const;
    return 'ok' as const;
  }

  async used(userId: string, day: string, kind: UsageKind): Promise<number> {
    const r = await this.doc.send(new GetCommand({ TableName: this.table, Key: { pk: pk(userId), sk: `AIUSE#${kind}#${day}` } }));
    return Number(r.Item?.['used'] ?? 0);
  }

  async consent(userId: string) {
    const r = await this.doc.send(new GetCommand({ TableName: this.table, Key: { pk: pk(userId), sk: 'AICONSENT' } }));
    return r.Item ? { version: Number(r.Item['version']), provider: String(r.Item['provider']) } : null;
  }

  async setConsent(userId: string, c: { version: number; provider: string } | null) {
    await this.doc.send(
      new PutCommand({
        TableName: this.table,
        Item: c === null ? { pk: pk(userId), sk: 'AICONSENT_WITHDRAWN', at: new Date().toISOString() } : { pk: pk(userId), sk: 'AICONSENT', ...c, at: new Date().toISOString() },
      }),
    );
    if (c === null) {
      await this.doc.send(new DeleteCommand({ TableName: this.table, Key: { pk: pk(userId), sk: 'AICONSENT' } }));
    }
  }

  async report(userId: string, text: string, wrongCorrection: boolean, at: Date) {
    await this.doc.send(
      new PutCommand({
        TableName: this.table,
        Item: { pk: 'REPORTS', sk: `${at.toISOString()}#${userId.slice(0, 12)}`, kind: 'ai', text, wrongCorrection },
      }),
    );
  }
}

/** Live classes, all under one partition: a handful of classes a week. */
export class DynamoLiveRepo implements ClassRepo {
  private readonly doc: DynamoDBDocumentClient;
  constructor(
    private readonly table: string,
    client: DynamoDBClient = new DynamoDBClient({}),
  ) {
    this.doc = doc(client);
  }

  async classes(): Promise<LiveClassRecord[]> {
    const r = await this.doc.send(
      new QueryCommand({ TableName: this.table, KeyConditionExpression: 'pk = :p', ExpressionAttributeValues: { ':p': CLASSES_PK } }),
    );
    return (r.Items ?? []).map((i) => i['record'] as LiveClassRecord);
  }

  async get(classId: string): Promise<LiveClassRecord | null> {
    const r = await this.doc.send(new GetCommand({ TableName: this.table, Key: { pk: CLASSES_PK, sk: classId } }));
    return (r.Item?.['record'] as LiveClassRecord | undefined) ?? null;
  }

  async saveLearners(classId: string, learners: string[], expected: string[]): Promise<boolean> {
    try {
      await this.doc.send(
        new UpdateCommand({
          TableName: this.table,
          Key: { pk: CLASSES_PK, sk: classId },
          UpdateExpression: 'SET #r.learners = :next',
          ConditionExpression: '#r.learners = :expected',
          ExpressionAttributeNames: { '#r': 'record' },
          ExpressionAttributeValues: { ':next': learners, ':expected': expected },
        }),
      );
      return true;
    } catch (e) {
      if (e instanceof ConditionalCheckFailedException) return false;
      throw e;
    }
  }

  async report(userId: string, classId: string, reason: string, at: Date): Promise<void> {
    await this.doc.send(
      new PutCommand({
        TableName: this.table,
        Item: { pk: 'REPORTS', sk: `${at.toISOString()}#${userId.slice(0, 12)}`, kind: 'live', classId, reason: reason.slice(0, 200) },
      }),
    );
  }

  async create(c: LiveClassRecord): Promise<void> {
    await this.doc.send(
      new PutCommand({ TableName: this.table, Item: { pk: CLASSES_PK, sk: c.id, record: c }, ConditionExpression: 'attribute_not_exists(sk)' }),
    );
  }

  async end(classId: string, at: string): Promise<boolean> {
    try {
      await this.doc.send(
        new UpdateCommand({
          TableName: this.table,
          Key: { pk: CLASSES_PK, sk: classId },
          UpdateExpression: 'SET #r.endedAt = :at',
          ConditionExpression: 'attribute_exists(sk) AND attribute_not_exists(#r.endedAt)',
          ExpressionAttributeNames: { '#r': 'record' },
          ExpressionAttributeValues: { ':at': at },
        }),
      );
      return true;
    } catch (e) {
      if (e instanceof ConditionalCheckFailedException) return false;
      throw e;
    }
  }
}

/** P13 applications under one key, so the admin list is one query; few rows, reviewed by a person. */
const TEACHER_APPS_PK = 'TEACHER_APPS';

export class DynamoTeacherRepo implements TeacherRepo {
  private readonly doc: DynamoDBDocumentClient;
  constructor(
    private readonly table: string,
    client: DynamoDBClient = new DynamoDBClient({}),
  ) {
    this.doc = doc(client);
  }

  async application(userId: string): Promise<TeacherApplication | null> {
    const r = await this.doc.send(new GetCommand({ TableName: this.table, Key: { pk: TEACHER_APPS_PK, sk: userId } }));
    return (r.Item?.['application'] as TeacherApplication | undefined) ?? null;
  }

  async saveApplication(a: TeacherApplication): Promise<void> {
    await this.doc.send(new PutCommand({ TableName: this.table, Item: { pk: TEACHER_APPS_PK, sk: a.userId, application: a } }));
  }

  async deleteApplication(userId: string): Promise<void> {
    await this.doc.send(new DeleteCommand({ TableName: this.table, Key: { pk: TEACHER_APPS_PK, sk: userId } }));
  }

  async applications(): Promise<TeacherApplication[]> {
    const out: TeacherApplication[] = [];
    let start: Record<string, unknown> | undefined;
    do {
      const r = await this.doc.send(
        new QueryCommand({
          TableName: this.table,
          KeyConditionExpression: 'pk = :p',
          ExpressionAttributeValues: { ':p': TEACHER_APPS_PK },
          ExclusiveStartKey: start,
        }),
      );
      for (const i of r.Items ?? []) out.push(i['application'] as TeacherApplication);
      start = r.LastEvaluatedKey;
    } while (start !== undefined);
    return out;
  }
}

/**
 * The admin dashboard's reads (ADR-0040). A full scan is fine at today's
 * size and inside the free tier («تكلفة الباك إند»); when the table grows, the
 * overview moves to counters kept up to date on write.
 */
export class DynamoAdminReader {
  private readonly doc: DynamoDBDocumentClient;
  constructor(
    private readonly table: string,
    client: DynamoDBClient = new DynamoDBClient({}),
  ) {
    this.doc = doc(client);
  }

  /** Every item, without event payload text beyond what the overview counts. */
  async scanAll(): Promise<Record<string, unknown>[]> {
    const out: Record<string, unknown>[] = [];
    let start: Record<string, unknown> | undefined;
    do {
      const r = await this.doc.send(
        new ScanCommand({
          TableName: this.table,
          ProjectionExpression: 'pk, sk, #st, #ty, #dy, payload, used, application, #rc',
          ExpressionAttributeNames: { '#st': 'state', '#ty': 'type', '#dy': 'day', '#rc': 'record' },
          ExclusiveStartKey: start,
        }),
      );
      out.push(...(r.Items ?? []));
      start = r.LastEvaluatedKey;
    } while (start !== undefined);
    return out;
  }

  /** One learner's latest events, newest first. */
  async events(userId: string, limit = 100): Promise<Record<string, unknown>[]> {
    const items: Record<string, unknown>[] = [];
    let start: Record<string, unknown> | undefined;
    do {
      const r = await this.doc.send(
        new QueryCommand({
          TableName: this.table,
          KeyConditionExpression: 'pk = :p AND begins_with(sk, :e)',
          ExpressionAttributeValues: { ':p': pk(userId), ':e': 'EVENT#' },
          ExclusiveStartKey: start,
        }),
      );
      items.push(...(r.Items ?? []));
      start = r.LastEvaluatedKey;
    } while (start !== undefined && items.length < 2000);
    return items
      .sort((a, b) => String(b['receivedAt'] ?? '').localeCompare(String(a['receivedAt'] ?? '')))
      .slice(0, limit)
      .map((e) => ({ type: e['type'], day: e['day'], receivedAt: e['receivedAt'], payload: e['payload'] }));
  }

  /** Reports from the AI and live rooms, newest first («مسح الحساب»: text only, no user name). */
  async reports(limit = 100): Promise<Record<string, unknown>[]> {
    const r = await this.doc.send(
      new QueryCommand({ TableName: this.table, KeyConditionExpression: 'pk = :p', ExpressionAttributeValues: { ':p': 'REPORTS' }, ScanIndexForward: false, Limit: limit }),
    );
    return (r.Items ?? []).map((i) => ({ at: String(i['sk']).split('#')[0], kind: i['kind'], text: i['text'], reason: i['reason'], classId: i['classId'], wrongCorrection: i['wrongCorrection'] }));
  }
}

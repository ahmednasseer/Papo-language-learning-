/** In-memory fakes for the repository interfaces («باك إند قابل للنقل»). */
import type { AcceptedEvent } from '../src/domain/events.js';
import type { LearnerState } from '../src/domain/progress.js';
import { ConflictError, type LearnerRepo, type StoredState } from '../src/domain/sync.js';
import type { AiStore, UsageKind } from '../src/domain/ai.js';
import type { LiveClassRecord } from '../src/domain/live.js';
import type { ClassRepo, TeacherApplication, TeacherRepo } from '../src/domain/teaching.js';

export class MemoryRepo implements LearnerRepo {
  events = new Map<string, AcceptedEvent>();
  st: StoredState | null = null;
  /** Set to make the next commit fail once, like a concurrent writer. */
  conflictOnce = false;

  async seen(_u: string, ids: readonly string[]) {
    return new Set(ids.filter((i) => this.events.has(i)));
  }
  async commit(_u: string, events: readonly AcceptedEvent[], state: LearnerState, expectedRev: number) {
    if (this.conflictOnce) {
      this.conflictOnce = false;
      throw new ConflictError();
    }
    if ((this.st?.rev ?? 0) !== expectedRev) throw new ConflictError();
    if (events.some((e) => this.events.has(e.eventId))) throw new ConflictError();
    for (const e of events) this.events.set(e.eventId, e);
    this.st = { state, rev: expectedRev + 1 };
  }
  async state() {
    return this.st;
  }
  async deleteAll() {
    this.events.clear();
    this.st = null;
  }
}

export class MemoryAiStore implements AiStore {
  usage = new Map<string, number>();
  consents = new Map<string, { version: number; provider: string }>();
  reports: string[] = [];
  async consume(userId: string, day: string, kind: UsageKind, limit: number, globalLimit: number) {
    const g = this.usage.get(`G#${day}`) ?? 0;
    const u = this.usage.get(`${userId}#${kind}#${day}`) ?? 0;
    if (u >= limit) return 'user_limit' as const;
    if (g >= globalLimit) return 'global_limit' as const;
    this.usage.set(`G#${day}`, g + 1);
    this.usage.set(`${userId}#${kind}#${day}`, u + 1);
    return 'ok' as const;
  }
  async used(userId: string, day: string, kind: UsageKind) {
    return this.usage.get(`${userId}#${kind}#${day}`) ?? 0;
  }
  async consent(userId: string) {
    return this.consents.get(userId) ?? null;
  }
  async setConsent(userId: string, c: { version: number; provider: string } | null) {
    if (c === null) this.consents.delete(userId);
    else this.consents.set(userId, c);
  }
  async report(_u: string, text: string) {
    this.reports.push(text);
  }
}

export class MemoryLiveRepo implements ClassRepo {
  constructor(public records: LiveClassRecord[]) {}
  async classes() {
    return this.records;
  }
  async get(id: string) {
    const c = this.records.find((r) => r.id === id);
    // A copy, like a database read.
    return c ? structuredClone(c) : null;
  }
  async saveLearners(id: string, learners: string[], expected: string[]) {
    const c = this.records.find((r) => r.id === id);
    if (!c || JSON.stringify(c.learners) !== JSON.stringify(expected)) return false;
    c.learners = [...learners];
    return true;
  }
  async create(c: LiveClassRecord) {
    this.records.push(structuredClone(c));
  }
  async end(id: string, at: string) {
    const c = this.records.find((r) => r.id === id);
    if (!c || c.endedAt !== undefined) return false;
    c.endedAt = at;
    return true;
  }
}

export class MemoryTeacherRepo implements TeacherRepo {
  apps = new Map<string, TeacherApplication>();
  async application(userId: string) {
    const a = this.apps.get(userId);
    return a ? structuredClone(a) : null;
  }
  async saveApplication(a: TeacherApplication) {
    this.apps.set(a.userId, structuredClone(a));
  }
  async applications() {
    return [...this.apps.values()].map((a) => structuredClone(a));
  }
  async deleteApplication(userId: string) {
    this.apps.delete(userId);
  }
}

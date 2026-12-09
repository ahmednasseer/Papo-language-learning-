/**
 * The sync use case, written against a repository interface so it runs
 * the same with DynamoDB, Postgres or an in-memory fake («باك إند قابل للنقل»).
 */
import { checkEvent, isoDay, type AcceptedEvent, type IncomingEvent } from './events.js';
import { apply, emptyState, streak, upgrade, type LearnerState } from './progress.js';

/** The state changed (or the event exists) between read and write. */
export class ConflictError extends Error {
  constructor() {
    super('conflict');
  }
}

export interface StoredState {
  state: LearnerState;
  /** Optimistic lock: every write bumps it, so two writers never lose gems. */
  rev: number;
}

export interface LearnerRepo {
  /** Ids already stored for this learner among [ids] («UUID لكل حدث»). */
  seen(userId: string, ids: readonly string[]): Promise<Set<string>>;
  /**
   * Appends events and saves the new state together, only if the stored
   * rev is still [expectedRev]. Throws [ConflictError] otherwise, or when an
   * event id already exists (append-only, «سجل إجابات ما يتعدّلش»).
   */
  commit(userId: string, events: readonly AcceptedEvent[], state: LearnerState, expectedRev: number): Promise<void>;
  state(userId: string): Promise<StoredState | null>;
  deleteAll(userId: string): Promise<void>;
}

export async function load(repo: LearnerRepo, userId: string): Promise<StoredState> {
  const stored = await repo.state(userId);
  return stored === null ? { state: emptyState(), rev: 0 } : { state: upgrade(stored.state), rev: stored.rev };
}

/**
 * Read, decide, write with an optimistic lock; retried a few times on a
 * conflict. [decide] returns the events to append (or null to write nothing)
 * and a result for the caller.
 */
export async function transact<T>(
  repo: LearnerRepo,
  userId: string,
  decide: (s: LearnerState) => { events: AcceptedEvent[] | null; result: T },
  attempts = 3,
): Promise<T> {
  for (let i = 0; ; i++) {
    const { state, rev } = await load(repo, userId);
    const { events, result } = decide(state);
    if (events === null || events.length === 0) return result;
    try {
      await repo.commit(userId, events, apply(state, events), rev);
      return result;
    } catch (e) {
      if (!(e instanceof ConflictError) || i + 1 >= attempts) throw e;
    }
  }
}

/** A server-written event (ADR-0009): same log, same replay («سجل إجابات ما يتعدّلش»). */
export function serverEvent(
  eventId: string,
  type: AcceptedEvent['type'],
  payload: Record<string, unknown>,
  now: Date,
): AcceptedEvent {
  return {
    eventId,
    seq: Number.MAX_SAFE_INTEGER,
    type,
    schemaVersion: 1,
    createdAt: now.toISOString(),
    receivedAt: now.toISOString(),
    day: isoDay(now),
    payload,
  };
}

export interface SyncRequest {
  appBuild: number;
  events: IncomingEvent[];
}

export interface SyncResponse {
  accepted: string[];
  rejected: Record<string, string>;
  xp: number;
  streak: number;
  gems: number;
  freezes: number;
  /** «شاشة التحديث الإجباري»: below this build the app shows a calm update screen. */
  minSupportedBuild: number;
}

export const MAX_BATCH = 200;

export async function sync(
  repo: LearnerRepo,
  userId: string,
  req: SyncRequest,
  now: Date,
  minSupportedBuild: number,
): Promise<SyncResponse> {
  const batch = req.events.slice(0, MAX_BATCH);
  const seen = await repo.seen(userId, batch.map((e) => e.eventId));
  const accepted: string[] = [];
  const rejected: Record<string, string> = {};
  const fresh: AcceptedEvent[] = [];
  for (const e of batch) {
    if (seen.has(e.eventId)) {
      // Already stored: acknowledge again, never store twice («UUID لكل حدث»).
      accepted.push(e.eventId);
      continue;
    }
    const v = checkEvent(e, now);
    if (v.ok) {
      fresh.push(v.event);
      accepted.push(e.eventId);
    } else {
      rejected[e.eventId] = v.reason;
    }
  }
  const after = await transact(repo, userId, () => ({ events: fresh, result: null })).then(() => load(repo, userId));
  return {
    accepted,
    rejected,
    xp: after.state.xp,
    streak: streak(after.state, isoDay(now)),
    gems: after.state.gems,
    freezes: after.state.freezes,
    minSupportedBuild,
  };
}

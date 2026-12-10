/**
 * What the Papo team does from the admin dashboard (ADR-0038). Pure domain:
 * the dashboard's own login (Cognito) is checked by API Gateway before this runs.
 */
import { load, serverEvent, transact, type LearnerRepo } from './sync.js';

/** «الجواهر من التعلم أو المتجر» (ADR-0038): one grant is capped and always carries a reason. */
export const MAX_GRANT = 1000;
const REQUEST_ID = /^[A-Za-z0-9_-]{8,64}$/;
/** Firebase user ids: letters and digits, up to 128. */
export const USER_ID = /^[A-Za-z0-9_-]{1,128}$/;

export async function learnerSummary(repo: LearnerRepo, userId: string) {
  const stored = await repo.state(userId);
  if (stored === null) return { found: false as const };
  const { state } = await load(repo, userId);
  return { found: true as const, gems: state.gems, gemsBought: state.gemsBought, xp: state.xp, activeDays: state.activeDays.length };
}

export type GrantResult =
  | { ok: true; gems: number }
  | { ok: false; reason: 'bad_user' | 'not_found' | 'bad_amount' | 'needs_reason' | 'bad_request_id' | 'not_enough_gems' };

type AdjustInput = { userId: unknown; amount: unknown; reason: unknown; requestId: unknown };

export function grantGems(repo: LearnerRepo, adminId: string, input: AdjustInput, now: Date): Promise<GrantResult> {
  return adjustGems(repo, adminId, input, 'grant', now);
}

/** ADR-0040: takes gems back, never more than the learner has. */
export function deductGems(repo: LearnerRepo, adminId: string, input: AdjustInput, now: Date): Promise<GrantResult> {
  return adjustGems(repo, adminId, input, 'deduct', now);
}

async function adjustGems(repo: LearnerRepo, adminId: string, input: AdjustInput, kind: 'grant' | 'deduct', now: Date): Promise<GrantResult> {
  const userId = String(input.userId ?? '');
  const amount = Number(input.amount);
  const reason = String(input.reason ?? '').trim().slice(0, 200);
  const requestId = String(input.requestId ?? '');
  if (!USER_ID.test(userId)) return { ok: false, reason: 'bad_user' };
  if (!Number.isInteger(amount) || amount < 1 || amount > MAX_GRANT) return { ok: false, reason: 'bad_amount' };
  if (reason.length < 3) return { ok: false, reason: 'needs_reason' };
  if (!REQUEST_ID.test(requestId)) return { ok: false, reason: 'bad_request_id' };
  // Only learners who already exist: a typo in the id must not create a new learner.
  if ((await repo.state(userId)) === null) return { ok: false, reason: 'not_found' };
  // The same request id never adds twice (a double click or a retry).
  const eventId = `${kind}-${requestId}`;
  if ((await repo.seen(userId, [eventId])).has(eventId)) {
    return { ok: true, gems: (await load(repo, userId)).state.gems };
  }
  return transact(repo, userId, (s) => {
    if (kind === 'deduct' && s.gems < amount) return { events: null, result: { ok: false, reason: 'not_enough_gems' } as GrantResult };
    const type = kind === 'grant' ? 'gems_granted' : 'gems_deducted';
    return {
      events: [serverEvent(eventId, type, { gems: amount, reason, by: adminId }, now)],
      result: { ok: true, gems: kind === 'grant' ? s.gems + amount : s.gems - amount } as GrantResult,
    };
  });
}

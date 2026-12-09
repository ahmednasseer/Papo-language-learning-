/**
 * «الميزات بالجواهر مش بالأيام» (ADR-0020): nothing opens by days any more. Core learning is free
 * and open from day one; features with a running cost (Papo AI, live classes) open with gems at a
 * fixed, visible price. The server owns every price and every spend («السيرفر بيحسب XP والسلسلة»,
 * «السعر ظاهر وثابت»); nothing here is random («ممنوع العشوائية»). Pure TypeScript («باك إند قابل للنقل»).
 */
import { createHash } from 'node:crypto';
import { isoDay } from './events.js';
import type { LearnerState } from './progress.js';
import { load, serverEvent, transact, type LearnerRepo } from './sync.js';

/** 🔵 One «يوم كلام» with Papo AI: 15 gems = three new lessons (5 each, «الجواهر على تعلّم حقيقي»). */
export const AI_DAY_PRICE = 15;
/** 🔵 A story before its unit. Free once the unit is reached («الطريقة الصح هي الافتراضية»). */
export const EARLY_STORY_PRICE = 40;
/** 🔵 Gems that come with each month of Plus («الجواهر من التعلم أو المتجر»). */
export const PLUS_MONTHLY_GEMS = 500;
/** Store product ids of the Plus subscription (the exam pack is not Plus). */
export const PLUS_PRODUCTS: ReadonlySet<string> = new Set(['papo_plus_monthly', 'papo_plus_yearly']);

export const EARLY_STORY_PREFIX = 'story-early:';
const STORY_ID = /^[a-z0-9-]{1,40}$/;

export function isEarlyStoryItem(itemId: unknown): itemId is string {
  return typeof itemId === 'string' && itemId.startsWith(EARLY_STORY_PREFIX) && STORY_ID.test(itemId.slice(EARLY_STORY_PREFIX.length));
}

export function plusActive(s: LearnerState, day: string): boolean {
  return s.plusUntil !== null && s.plusUntil >= day;
}

export type AiAccessReason = 'plus' | 'pass' | 'trial' | 'locked';

export interface AiAccess {
  open: boolean;
  reason: AiAccessReason;
  /** Shown before paying; 0 when nothing is due today. */
  price: number;
  gems: number;
}

/**
 * Who may talk to Papo AI today. Plus: every day. A day already paid: open.
 * Never used before: the first day is free («أول يوم ببلاش»). Otherwise locked until the
 * learner pays one «يوم كلام» with a tap and a confirmation.
 */
export function aiAccess(s: LearnerState, day: string): AiAccess {
  if (plusActive(s, day)) return { open: true, reason: 'plus', price: 0, gems: s.gems };
  if (s.aiDays.includes(day)) return { open: true, reason: 'pass', price: 0, gems: s.gems };
  if (!s.aiTrialUsed) return { open: true, reason: 'trial', price: 0, gems: s.gems };
  return { open: false, reason: 'locked', price: AI_DAY_PRICE, gems: s.gems };
}

export type UnlockResult = { ok: true; gems: number } | { ok: false; reason: 'not_enough_gems' };

/** What /v1/ai needs from the learner's wallet; the in-memory and Dynamo repos both fit. */
export interface AiWallet {
  access(userId: string, now: Date): Promise<AiAccess>;
  /** Pays one «يوم كلام». Paying twice the same day costs nothing the second time. */
  unlockDay(userId: string, now: Date): Promise<UnlockResult>;
  /** Records the free first day, once, when the first message is sent. */
  startTrial(userId: string, now: Date): Promise<void>;
}

export class LearnerAiWallet implements AiWallet {
  constructor(private readonly repo: LearnerRepo) {}

  async access(userId: string, now: Date): Promise<AiAccess> {
    const { state } = await load(this.repo, userId);
    return aiAccess(state, isoDay(now));
  }

  async unlockDay(userId: string, now: Date): Promise<UnlockResult> {
    const day = isoDay(now);
    return transact(this.repo, userId, (s) => {
      const a = aiAccess(s, day);
      if (a.open) return { events: null, result: { ok: true, gems: s.gems } as UnlockResult };
      if (s.gems < AI_DAY_PRICE) return { events: null, result: { ok: false, reason: 'not_enough_gems' } as UnlockResult };
      const ev = serverEvent(`ai-day-${day}`, 'ai_day_unlocked', { day, price: AI_DAY_PRICE }, now);
      return { events: [ev], result: { ok: true, gems: s.gems - AI_DAY_PRICE } as UnlockResult };
    });
  }

  async startTrial(userId: string, now: Date): Promise<void> {
    const day = isoDay(now);
    await transact(this.repo, userId, (s) => ({
      events: s.aiTrialUsed || s.aiDays.includes(day) || plusActive(s, day) ? null : [serverEvent(`ai-trial-${userId.slice(0, 40)}`, 'ai_day_unlocked', { day, price: 0, trial: true }, now)],
      result: undefined,
    }));
  }
}

/** The store's answer about a subscription purchase. */
export interface SubscriptionVerifier {
  verify(p: { platform: 'android' | 'ios'; productId: string; token: string }): Promise<{ valid: boolean; expiresAt?: string }>;
}

export type PlusResult = { granted: true; gems: number; until: string } | { granted: false; reason: 'unknown_product' | 'invalid_receipt' | 'already_granted' };

/**
 * One month of Plus: Papo AI every day and PLUS_MONTHLY_GEMS, granted once per subscription
 * token and calendar month, after the store confirms it («فوترة المتجر جوه التطبيق»).
 */
export async function grantPlusMonth(
  repo: LearnerRepo,
  verifier: SubscriptionVerifier,
  userId: string,
  proof: { platform: 'android' | 'ios'; productId: string; token: string },
  now: Date,
): Promise<PlusResult> {
  if (!PLUS_PRODUCTS.has(proof.productId)) return { granted: false, reason: 'unknown_product' };
  const day = isoDay(now);
  const eventId = 'plus-' + createHash('sha256').update(`${proof.platform}:${proof.token}:${day.slice(0, 7)}`).digest('hex').slice(0, 48);
  if ((await repo.seen(userId, [eventId])).has(eventId)) return { granted: false, reason: 'already_granted' };
  const store = await verifier.verify(proof);
  if (!store.valid) return { granted: false, reason: 'invalid_receipt' };
  const until = (store.expiresAt ?? shiftDays(day, 31)).slice(0, 10);
  return transact(repo, userId, (s) => {
    const ev = serverEvent(eventId, 'plus_month_granted', { until, gems: PLUS_MONTHLY_GEMS, productId: proof.productId }, now);
    return { events: [ev], result: { granted: true, gems: s.gems + PLUS_MONTHLY_GEMS, until } as PlusResult };
  });
}

function shiftDays(day: string, by: number): string {
  const d = new Date(day + 'T12:00:00Z');
  d.setUTCDate(d.getUTCDate() + by);
  return d.toISOString().slice(0, 10);
}

/**
 * Gem packs bought through store billing only («فوترة المتجر جوه التطبيق», ADR-0009). The
 * server credits gems after the store confirms the receipt («السيرفر بيحسب XP والسلسلة»). The
 * app acknowledges the purchase only after this answers "credited"; on
 * Google Play an unacknowledged purchase is refunded by the store, so a
 * refused credit (for example the minors' cap) never keeps anyone's money.
 */
import { createHash } from 'node:crypto';
import { serverEvent, transact, load, type LearnerRepo } from './sync.js';
import { canBuyGems, GEM_PACKS, MINOR_MONTHLY_PACKS, month, type BuyVerdict } from './wallet.js';
import { isoDay } from './events.js';

export type Platform = 'android' | 'ios';

export interface PurchaseProof {
  platform: Platform;
  productId: string;
  /** Play purchase token, or the App Store transaction id. */
  token: string;
}

/** The store's own answer about one purchase. */
export interface ReceiptVerifier {
  verify(p: PurchaseProof): Promise<{ valid: boolean; reason?: string }>;
}

export interface GemStatus {
  gems: number;
  gemsBought: number;
  parentConsent: boolean;
  packsThisMonth: number;
  monthlyCap: number | null;
  verdicts: Record<string, BuyVerdict>;
}

export async function gemStatus(repo: LearnerRepo, userId: string, adult: boolean, now: Date): Promise<GemStatus> {
  const { state } = await load(repo, userId);
  const day = isoDay(now);
  return {
    gems: state.gems,
    gemsBought: state.gemsBought,
    parentConsent: state.parentConsent,
    packsThisMonth: state.packsByMonth[month(day)] ?? 0,
    monthlyCap: adult ? null : MINOR_MONTHLY_PACKS,
    verdicts: Object.fromEntries(Object.keys(GEM_PACKS).map((id) => [id, canBuyGems(state, id, adult, day)])),
  };
}

export type CreditResult =
  | { credited: true; gems: number }
  | { credited: false; reason: BuyVerdict | 'invalid_receipt' | 'already_credited' };

/** Event id from the receipt: the same receipt can never credit twice. */
export function purchaseEventId(p: PurchaseProof): string {
  return 'purchase-' + createHash('sha256').update(`${p.platform}:${p.token}`).digest('hex').slice(0, 48);
}

export async function verifyAndCredit(
  repo: LearnerRepo,
  verifier: ReceiptVerifier,
  userId: string,
  proof: PurchaseProof,
  adult: boolean,
  now: Date,
): Promise<CreditResult> {
  const eventId = purchaseEventId(proof);
  if ((await repo.seen(userId, [eventId])).has(eventId)) {
    const { state } = await load(repo, userId);
    return { credited: true, gems: state.gems };
  }
  const before = await load(repo, userId);
  const verdict = canBuyGems(before.state, proof.productId, adult, isoDay(now));
  if (verdict !== 'allowed') return { credited: false, reason: verdict };
  const store = await verifier.verify(proof);
  if (!store.valid) return { credited: false, reason: 'invalid_receipt' };
  const gems = GEM_PACKS[proof.productId]!;
  return transact(repo, userId, (s) => {
    const again = canBuyGems(s, proof.productId, adult, isoDay(now));
    if (again !== 'allowed') return { events: null, result: { credited: false, reason: again } as CreditResult };
    const ev = serverEvent(eventId, 'gems_purchased', { productId: proof.productId, gems, platform: proof.platform }, now);
    return { events: [ev], result: { credited: true, gems: s.gems + gems } as CreditResult };
  });
}

/**
 * «الفلوس والصغيرين»: a parent's consent for a learner who did not confirm 18+.
 * Recorded once, as an event. ⚖️ The legal form of this consent (and the
 * store's own family approval) needs a lawyer's check before launch.
 */
export async function giveParentConsent(repo: LearnerRepo, userId: string, now: Date): Promise<void> {
  await transact(repo, userId, (s) => ({
    events: s.parentConsent ? null : [serverEvent(`parent-consent-${userId.slice(0, 40)}`, 'parent_consent_given', {}, now)],
    result: undefined,
  }));
}

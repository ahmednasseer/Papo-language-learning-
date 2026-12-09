/**
 * Gems the server owns («السيرفر بيحسب XP والسلسلة»): earned from learning («الجواهر على تعلّم حقيقي») or bought
 * through store billing only («الجواهر من التعلم أو المتجر», ADR-0009). Pure TypeScript («باك إند قابل للنقل»).
 *
 * Safeguards that must stay (ADR-0009):
 * - nothing random, ever («ممنوع العشوائية»): every pack and gift has a fixed amount;
 * - gems never buy lessons, hints, XP or league advantage («الجواهر للحاجات الاختيارية», «مفيش boosts في الدوري»);
 *   they open only the features with a running cost (Papo AI, live classes) and a story before
 *   its unit («الميزات بالجواهر مش بالأيام», ADR-0020, see feature_access.ts);
 * - learners who did not confirm 18+ need a parent's consent and have a
 *   monthly cap («الفلوس والصغيرين»).
 */
import type { LearnerState } from './progress.js';

/** Store product id → gems. Fixed, round numbers («السعر ظاهر وثابت», «الفلوس والصغيرين»). */
export const GEM_PACKS: Readonly<Record<string, number>> = {
  papo_gems_100: 100,
  papo_gems_500: 500,
  papo_gems_1200: 1200,
};

/** «الفلوس والصغيرين» 🔵: one pack a month for learners who did not confirm 18+. */
export const MINOR_MONTHLY_PACKS = 1;

export type BuyVerdict = 'allowed' | 'needs_parent_consent' | 'monthly_cap_reached' | 'unknown_product';

export function month(day: string): string {
  return day.slice(0, 7);
}

export function canBuyGems(s: LearnerState, productId: string, adult: boolean, day: string): BuyVerdict {
  if (GEM_PACKS[productId] === undefined) return 'unknown_product';
  if (adult) return 'allowed';
  if (!s.parentConsent) return 'needs_parent_consent';
  const bought = s.packsByMonth[month(day)] ?? 0;
  return bought >= MINOR_MONTHLY_PACKS ? 'monthly_cap_reached' : 'allowed';
}

/** What gems can buy: optional things only («الجواهر للحاجات الاختيارية»). */
export type ShopKind = 'freeze' | 'giftFreeze' | 'outfit' | 'theme' | 'story';

export interface ShopItem {
  id: string;
  price: number;
  kind: ShopKind;
}

/** Consumables: a freeze is used up, not owned. A gifted freeze goes to a friend. */
export const FREEZE_ITEMS: ReadonlySet<ShopKind> = new Set<ShopKind>(['freeze', 'giftFreeze']);

/** The server's price list; the app's copy is only for display («السعر ظاهر وثابت»). */
export const SHOP_ITEMS: readonly ShopItem[] = [
  { id: 'freeze', price: 50, kind: 'freeze' },
  { id: 'gift-freeze', price: 50, kind: 'giftFreeze' },
  { id: 'outfit-scarf', price: 120, kind: 'outfit' },
  { id: 'theme-night', price: 150, kind: 'theme' },
  { id: 'story-berlin', price: 200, kind: 'story' },
];

/** Live-class gifts («هدايا اللايف»): fixed price, shown before sending, no odds. */
export interface LiveGift {
  id: string;
  nameAr: string;
  price: number;
  icon: 'tea' | 'flower' | 'book';
}

export const LIVE_GIFTS: readonly LiveGift[] = [
  { id: 'gift-tea', nameAr: 'كوباية شاي', price: 10, icon: 'tea' },
  { id: 'gift-flower', nameAr: 'وردة', price: 30, icon: 'flower' },
  { id: 'gift-book', nameAr: 'كتاب', price: 100, icon: 'book' },
];

export function canSpend(s: LearnerState, amount: number): boolean {
  return Number.isInteger(amount) && amount >= 0 && s.gems >= amount;
}

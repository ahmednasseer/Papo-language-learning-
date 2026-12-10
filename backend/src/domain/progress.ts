/**
 * Server-owned XP, streak and gems («السيرفر بيحسب XP والسلسلة»). The device only shows
 * previews until this answers («رقم السيرفر يكسب»).
 */
import type { AcceptedEvent } from './events.js';
import { EARLY_STORY_PRICE, isEarlyStoryItem } from './feature_access.js';
import { FREEZE_ITEMS, month, SHOP_ITEMS } from './wallet.js';

/** «XP عادل»: full XP for new lessons; repeating a lesson within 7 days pays 20%. */
export const XP_LESSON = 15;
export const XP_PERFECT = 20;
export const XP_STORY = 18;
export const REPEAT_WINDOW_DAYS = 7;
export const REPEAT_SHARE = 0.2;

/** «الجواهر على تعلّم حقيقي»: gems only for real learning; «سقف الجواهر اليومي»: a public daily cap. */
export const GEMS_PER_LESSON = 5;
export const GEMS_DAILY_CAP = 30;

/** «حماية السلسلة»: two free freezes to start, three at most. */
export const START_FREEZES = 2;
export const MAX_FREEZES = 3;

export interface LearnerState {
  xp: number;
  gems: number;
  freezes: number;
  /** Days (yyyy-mm-dd) with a finished lesson or story. */
  activeDays: string[];
  /** lessonId → last completion day, for the repeat rule. */
  lastCompleted: Record<string, string>;
  /** day → gems earned that day, for the cap. */
  gemsByDay: Record<string, number>;
  chestsOpened: string[];
  weekendProtection: boolean;
  /** Bought through store billing, kept apart for refunds and EU rules (ADR-0009). */
  gemsBought: number;
  /** yyyy-mm → packs bought, for the minors' cap («الفلوس والصغيرين»). */
  packsByMonth: Record<string, number>;
  parentConsent: boolean;
  /** Shop item ids owned (outfits, themes, stories). */
  owned: string[];
  /** Days with Papo AI open, paid or free (ADR-0020). */
  aiDays: string[];
  /** The free first «يوم كلام» was used («الميزات بالجواهر مش بالأيام»). */
  aiTrialUsed: boolean;
  /** Last day of the Plus month the store confirmed, or null. */
  plusUntil: string | null;
}

export function emptyState(): LearnerState {
  return {
    xp: 0,
    gems: 0,
    freezes: START_FREEZES,
    activeDays: [],
    lastCompleted: {},
    gemsByDay: {},
    chestsOpened: [],
    weekendProtection: true,
    gemsBought: 0,
    packsByMonth: {},
    parentConsent: false,
    owned: [],
    aiDays: [],
    aiTrialUsed: false,
    plusUntil: null,
  };
}

/** Older stored states miss the newer fields («الداتابيز بتتغير بالإضافة بس»: additive only). */
export function upgrade(s: Partial<LearnerState>): LearnerState {
  return { ...emptyState(), ...s };
}

function daysBetween(a: string, b: string): number {
  return Math.round((Date.parse(b) - Date.parse(a)) / 86_400_000);
}

function addGems(s: LearnerState, day: string, amount: number): void {
  const today = s.gemsByDay[day] ?? 0;
  const room = Math.max(0, GEMS_DAILY_CAP - today);
  const granted = Math.min(room, amount);
  s.gems += granted;
  s.gemsByDay[day] = today + granted;
}

/** Applies accepted events in seq order. Pure: returns a new state. */
export function apply(state: LearnerState, events: readonly AcceptedEvent[]): LearnerState {
  const s: LearnerState = structuredClone(state);
  for (const e of [...events].sort((a, b) => a.seq - b.seq)) {
    switch (e.type) {
      case 'lesson_completed': {
        const lessonId = String(e.payload['lessonId'] ?? '');
        const perfect = e.payload['perfect'] === true;
        const base = perfect ? XP_PERFECT : XP_LESSON;
        const last = s.lastCompleted[lessonId];
        const repeat = last !== undefined && daysBetween(last, e.day) < REPEAT_WINDOW_DAYS;
        s.xp += repeat ? Math.round(base * REPEAT_SHARE) : base;
        if (!repeat) addGems(s, e.day, GEMS_PER_LESSON);
        s.lastCompleted[lessonId] = e.day;
        if (!s.activeDays.includes(e.day)) s.activeDays.push(e.day);
        break;
      }
      case 'story_completed': {
        if (e.payload['repeat'] !== true) s.xp += XP_STORY;
        if (!s.activeDays.includes(e.day)) s.activeDays.push(e.day);
        break;
      }
      case 'chest_opened': {
        const packId = String(e.payload['packId'] ?? '');
        if (packId === '' || s.chestsOpened.includes(packId)) break;
        // The chest's contents are fixed by the pack, never random («ممنوع العشوائية»).
        s.chestsOpened.push(packId);
        s.gems += Number(e.payload['gems'] ?? 0);
        s.freezes = Math.min(MAX_FREEZES, s.freezes + Number(e.payload['freezes'] ?? 0));
        break;
      }
      case 'shop_purchase_requested': {
        // The price comes from the server's list, never from the app («السعر ظاهر وثابت»).
        const itemId = e.payload['itemId'];
        if (isEarlyStoryItem(itemId)) {
          // A story before its unit («الميزات بالجواهر مش بالأيام»): fixed price, owned once.
          if (s.owned.includes(itemId) || s.gems < EARLY_STORY_PRICE) break;
          s.owned.push(itemId);
          s.gems -= EARLY_STORY_PRICE;
          break;
        }
        const item = SHOP_ITEMS.find((i) => i.id === itemId);
        if (item === undefined || s.gems < item.price) break;
        if (FREEZE_ITEMS.has(item.kind)) {
          if (item.kind === 'freeze' && s.freezes >= MAX_FREEZES) break;
          if (item.kind === 'freeze') s.freezes += 1;
        } else if (s.owned.includes(item.id)) {
          break;
        } else {
          s.owned.push(item.id);
        }
        s.gems -= item.price;
        break;
      }
      case 'gems_purchased': {
        const gems = Number(e.payload['gems'] ?? 0);
        s.gems += gems;
        s.gemsBought += gems;
        const m = month(e.day);
        s.packsByMonth[m] = (s.packsByMonth[m] ?? 0) + 1;
        break;
      }
      case 'gems_granted': {
        // ADR-0038: added by the team, not bought, so not in gemsBought or the minors' cap.
        s.gems += Math.max(0, Number(e.payload['gems'] ?? 0));
        break;
      }
      case 'gems_deducted': {
        // ADR-0040: the team's correction; the wallet never goes below zero.
        s.gems = Math.max(0, s.gems - Math.max(0, Number(e.payload['gems'] ?? 0)));
        break;
      }
      case 'gift_sent':
      case 'class_booked': {
        // Checked before the event was written; applied again on replay.
        s.gems = Math.max(0, s.gems - Number(e.payload['price'] ?? 0));
        break;
      }
      case 'ai_day_unlocked': {
        // Checked before the event was written (feature_access.ts); a replay applies it once.
        const day = String(e.payload['day'] ?? e.day);
        if (s.aiDays.includes(day)) break;
        s.aiDays.push(day);
        s.gems = Math.max(0, s.gems - Number(e.payload['price'] ?? 0));
        // Any opened day, free or paid, means the free first day is behind us.
        s.aiTrialUsed = true;
        break;
      }
      case 'plus_month_granted': {
        const until = String(e.payload['until'] ?? '');
        s.gems += Number(e.payload['gems'] ?? 0);
        if (s.plusUntil === null || until > s.plusUntil) s.plusUntil = until;
        break;
      }
      case 'class_cancelled': {
        s.gems += Number(e.payload['refund'] ?? 0);
        break;
      }
      case 'parent_consent_given': {
        s.parentConsent = true;
        break;
      }
      default:
        break;
    }
  }
  s.activeDays.sort();
  return s;
}

/**
 * Streak by the server's days («ساعة الموبايل مش مصدقة»). A missed day is covered by a
 * freeze, and Friday/Saturday are free with weekend protection («حماية السلسلة»).
 * The streak continues with one lesson, no XP target («السلسلة بدرس واحد»).
 */
export function streak(s: LearnerState, today: string): number {
  const active = new Set(s.activeDays);
  let freezes = s.freezes;
  let count = 0;
  let cursor = today;
  if (!active.has(cursor)) cursor = shift(cursor, -1);
  for (let guard = 0; guard < 4000; guard++) {
    if (active.has(cursor)) {
      count++;
    } else {
      const weekday = new Date(cursor + 'T12:00:00Z').getUTCDay();
      const weekend = weekday === 5 || weekday === 6;
      if (s.weekendProtection && weekend) {
        // Protected day: neither counts nor breaks.
      } else if (freezes > 0) {
        freezes--;
      } else {
        break;
      }
    }
    cursor = shift(cursor, -1);
    if (s.activeDays.length > 0 && cursor < s.activeDays[0]!) break;
  }
  return count;
}

function shift(day: string, by: number): string {
  const d = new Date(day + 'T12:00:00Z');
  d.setUTCDate(d.getUTCDate() + by);
  return d.toISOString().slice(0, 10);
}

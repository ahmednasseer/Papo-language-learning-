/**
 * Numbers for the admin dashboard's overview and learners table (ADR-0040,
 * «الأرقام بتحكي»). Pure: takes the table's raw items, so it is tested
 * without AWS. Reads only ids, counts and days, never names or message text.
 */
import { emptyState, streak, type LearnerState } from './progress.js';

export interface RawItem {
  pk: string;
  sk: string;
  [k: string]: unknown;
}

export interface LearnerRow {
  userId: string;
  xp: number;
  gems: number;
  gemsBought: number;
  daysActive: number;
  firstActive: string | null;
  lastActive: string | null;
  streak: number;
  plus: boolean;
}

export interface Overview {
  today: string;
  learners: { total: number; activeToday: number; activeYesterday: number; active7d: number; active7dBefore: number; new7d: number };
  lessons: { byDay: { day: string; count: number }[]; last7d: number; prev7d: number };
  aiTurns: { today: number; yesterday: number };
  gems: { bought: number; granted30d: number; inWallets: number };
  teachers: { pending: number; approved: number };
  classes: { upcoming: number };
  reports: { last7d: number };
}

const DAY = 86_400_000;
export const isoDay = (d: Date) => d.toISOString().slice(0, 10);
const daysAgo = (today: string, n: number) => isoDay(new Date(Date.parse(today) - n * DAY));

export function learnerRow(userId: string, raw: unknown, today: string): LearnerRow {
  const s = { ...emptyState(), ...(raw as Partial<LearnerState>) } as LearnerState;
  const days = [...(s.activeDays ?? [])].sort();
  return {
    userId,
    xp: s.xp,
    gems: s.gems,
    gemsBought: s.gemsBought,
    daysActive: days.length,
    firstActive: days[0] ?? null,
    lastActive: days[days.length - 1] ?? null,
    streak: streak(s, today),
    plus: s.plusUntil !== null && s.plusUntil >= today,
  };
}

export function learnerRows(items: readonly RawItem[], today: string): LearnerRow[] {
  return items
    .filter((i) => i.pk.startsWith('USER#') && i.sk === 'STATE')
    .map((i) => learnerRow(i.pk.slice('USER#'.length), i['state'], today))
    .sort((a, b) => (b.lastActive ?? '').localeCompare(a.lastActive ?? '') || b.xp - a.xp);
}

export function overview(items: readonly RawItem[], now: Date): Overview {
  const today = isoDay(now);
  const rows = learnerRows(items, today);
  const within = (day: string | null, from: number, to: number) => day !== null && day >= daysAgo(today, from) && day <= daysAgo(today, to);
  const activeDays = items
    .filter((i) => i.pk.startsWith('USER#') && i.sk === 'STATE')
    .map((i) => ((i['state'] as Partial<LearnerState> | undefined)?.activeDays ?? []) as string[]);
  const activeIn = (from: number, to: number) => activeDays.filter((days) => days.some((d) => within(d, from, to))).length;

  const lessonDays = new Map<string, number>();
  for (let n = 13; n >= 0; n--) lessonDays.set(daysAgo(today, n), 0);
  let bought = 0;
  let granted30d = 0;
  let reports7d = 0;
  let pending = 0;
  let approved = 0;
  let upcoming = 0;
  let aiToday = 0;
  let aiYesterday = 0;
  for (const i of items) {
    if (i.pk.startsWith('USER#') && i.sk.startsWith('EVENT#')) {
      const day = String(i['day'] ?? '');
      if (i['type'] === 'lesson_completed' && lessonDays.has(day)) lessonDays.set(day, lessonDays.get(day)! + 1);
      if (i['type'] === 'gems_granted' && within(day, 29, 0)) granted30d += Number((i['payload'] as Record<string, unknown>)?.['gems'] ?? 0);
    } else if (i.pk === 'REPORTS') {
      if (within(i.sk.slice(0, 10), 6, 0)) reports7d++;
    } else if (i.pk === 'TEACHER_APPS') {
      const st = (i['application'] as Record<string, unknown> | undefined)?.['status'];
      if (st === 'pending') pending++;
      if (st === 'approved') approved++;
    } else if (i.pk === 'CLASSES') {
      const r = i['record'] as Record<string, unknown> | undefined;
      if (r && !r['endedAt'] && Date.parse(String(r['startsAt'])) + 3_600_000 > now.getTime()) upcoming++;
    } else if (i.pk === 'GLOBAL' && i.sk === `AIUSE#${today}`) {
      aiToday = Number(i['used'] ?? 0);
    } else if (i.pk === 'GLOBAL' && i.sk === `AIUSE#${daysAgo(today, 1)}`) {
      aiYesterday = Number(i['used'] ?? 0);
    }
  }
  for (const r of rows) bought += r.gemsBought;
  const byDay = [...lessonDays].map(([day, count]) => ({ day, count }));
  const sum = (a: { count: number }[]) => a.reduce((t, x) => t + x.count, 0);
  return {
    today,
    learners: {
      total: rows.length,
      activeToday: rows.filter((r) => r.lastActive === today).length,
      activeYesterday: activeIn(1, 1),
      active7d: activeIn(6, 0),
      active7dBefore: activeIn(13, 7),
      new7d: rows.filter((r) => within(r.firstActive, 6, 0)).length,
    },
    lessons: { byDay, last7d: sum(byDay.slice(7)), prev7d: sum(byDay.slice(0, 7)) },
    aiTurns: { today: aiToday, yesterday: aiYesterday },
    gems: { bought, granted30d, inWallets: rows.reduce((t, r) => t + r.gems, 0) },
    teachers: { pending, approved },
    classes: { upcoming },
    reports: { last7d: reports7d },
  };
}

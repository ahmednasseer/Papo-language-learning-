import { describe, expect, it } from 'vitest';
import { checkEvent, type IncomingEvent } from '../src/domain/events.js';
import { apply, emptyState, GEMS_DAILY_CAP, MAX_FREEZES, streak, XP_PERFECT } from '../src/domain/progress.js';
import { sync } from '../src/domain/sync.js';
import { MemoryRepo } from './memory.js';
import type { AcceptedEvent } from '../src/domain/events.js';

const now = new Date('2026-11-26T18:00:00Z');

function ev(id: string, type: string, payload: Record<string, unknown>, seq = 1, createdAt = now.toISOString()): IncomingEvent {
  return { eventId: id, seq, type, schemaVersion: 1, createdAt, payload };
}

describe('event intake («نسخة schema في كل حدث», «dead-letter», «ساعة الموبايل مش مصدقة»)', () => {
  it('rejects unknown types and schemas alone', () => {
    expect(checkEvent(ev('abcdefgh-1', 'hack', {}), now)).toEqual({ ok: false, reason: 'unknown_type' });
    expect(checkEvent({ ...ev('abcdefgh-2', 'lesson_completed', {}), schemaVersion: 99 }, now)).toMatchObject({ ok: false });
  });
  it('a phone clock far in the past cannot pick the day', () => {
    const v = checkEvent(ev('abcdefgh-3', 'lesson_completed', { localDate: '2026-01-01' }, 1, '2026-01-01T10:00:00Z'), now);
    expect(v.ok && v.event.day).toBe('2026-11-26');
  });
});

describe('XP, gems, streak are computed on the server («السيرفر بيحسب XP والسلسلة»)', () => {
  const lesson = (id: string, day: string, seq: number, perfect = true) =>
    ({ ...ev(id, 'lesson_completed', { lessonId: 'a1-u1-l1', perfect }, seq), type: 'lesson_completed', receivedAt: '', day }) as AcceptedEvent;

  it('repeating a lesson within 7 days gives 20% XP and no gems («XP عادل»)', () => {
    const s = apply(emptyState(), [lesson('e1', '2026-11-20', 1), lesson('e2', '2026-11-22', 2)]);
    expect(s.xp).toBe(XP_PERFECT + Math.round(XP_PERFECT * 0.2));
    expect(s.gems).toBe(5);
  });

  it('gems have a public daily cap («سقف الجواهر اليومي»)', () => {
    const events = Array.from({ length: 20 }, (_, i) => ({
      ...lesson(`g${i}`, '2026-11-26', i),
      payload: { lessonId: `l${i}`, perfect: true },
    })) as AcceptedEvent[];
    expect(apply(emptyState(), events).gems).toBe(GEMS_DAILY_CAP);
  });

  it('chest reward is fixed and opens once; freezes cap at 3 («ممنوع العشوائية», «حماية السلسلة»)', () => {
    const chest = (id: string, seq: number) =>
      ({ ...ev(id, 'chest_opened', { packId: 'a1-u1', gems: 20, freezes: 1 }, seq), type: 'chest_opened', receivedAt: '', day: '2026-11-26' }) as AcceptedEvent;
    const s = apply(emptyState(), [chest('c1', 1), chest('c2', 2)]);
    expect(s.gems).toBe(20);
    expect(s.freezes).toBe(MAX_FREEZES);
  });

  it('streak: freezes cover a missed day, weekend protection skips Fri/Sat', () => {
    const s = { ...emptyState(), activeDays: ['2026-11-23', '2026-11-24', '2026-11-26'], freezes: 1 };
    expect(streak(s, '2026-11-26')).toBe(3);
    const noFreeze = { ...s, freezes: 0, weekendProtection: false };
    expect(streak(noFreeze, '2026-11-26')).toBe(1);
  });
});

describe('sync use case («UUID لكل حدث», «ترتيب الأحداث», «dead-letter»)', () => {
  it('stores once, acks repeats, rejects bad events without blocking', async () => {
    const repo = new MemoryRepo();
    const a = ev('id-aaaaaaa1', 'lesson_completed', { lessonId: 'a1-u1-l1', perfect: true }, 1);
    const bad = ev('id-aaaaaaa2', 'nope', {}, 2);
    const r1 = await sync(repo, 'u1', { appBuild: 1, events: [a, bad] }, now, 1);
    expect(r1.accepted).toEqual(['id-aaaaaaa1']);
    expect(Object.keys(r1.rejected)).toEqual(['id-aaaaaaa2']);
    expect(r1.xp).toBe(XP_PERFECT);
    const r2 = await sync(repo, 'u1', { appBuild: 1, events: [a] }, now, 1);
    expect(r2.accepted).toEqual(['id-aaaaaaa1']);
    expect(r2.xp).toBe(XP_PERFECT);
    expect(repo.events.size).toBe(1);
    expect(r2.minSupportedBuild).toBe(1);
  });
});

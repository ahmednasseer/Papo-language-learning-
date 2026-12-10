import { describe, expect, it } from 'vitest';
import { book, joinTicket } from '../src/domain/live.js';
import { apply, createClass, decide, endClass, isAdmin, listApplications, teacherStatus } from '../src/domain/teaching.js';
import { MemoryLiveRepo, MemoryRepo, MemoryTeacherRepo } from './memory.js';

const now = new Date('2026-12-09T12:00:00Z');
const SECRET = '0123456789abcdef0123456789abcdef';
const form = { name: 'سارة علي', levels: 'A1–A2', kinds: 'كلام', certificate: 'Goethe C1' };
const inTwoHours = new Date(now.getTime() + 2 * 60 * 60_000).toISOString();
const classInput = { titleAr: 'اطلب أكلك في مطعم', titleDe: 'Im Restaurant', level: 'A1', startsAt: inTwoHours, seatsMax: 4, priceGems: 0 };

async function approvedTeacher() {
  const teachers = new MemoryTeacherRepo();
  const live = new MemoryLiveRepo([]);
  await apply(teachers, 't1', form, now);
  await decide(teachers, 'admin', 't1', true, '', now);
  return { teachers, live };
}

describe('teacher applies («مفيش مسار مقطوع»)', () => {
  it('needs a name and a certificate, then waits as pending', async () => {
    const teachers = new MemoryTeacherRepo();
    const live = new MemoryLiveRepo([]);
    expect(await apply(teachers, 't1', { name: ' ', certificate: 'x' }, now)).toEqual({ ok: false, reason: 'missing_fields' });
    expect((await teacherStatus(teachers, live, 't1', now)).status).toBe('none');
    expect(await apply(teachers, 't1', form, now)).toEqual({ ok: true, status: 'pending' });
    expect(await teacherStatus(teachers, live, 't1', now)).toMatchObject({ status: 'pending', name: 'سارة علي', classes: [] });
  });

  it('a rejected teacher sees the note and can apply again; an approved one cannot', async () => {
    const teachers = new MemoryTeacherRepo();
    const live = new MemoryLiveRepo([]);
    await apply(teachers, 't1', form, now);
    await decide(teachers, 'admin', 't1', false, 'محتاجين صورة الشهادة', now);
    expect(await teacherStatus(teachers, live, 't1', now)).toMatchObject({ status: 'rejected', note: 'محتاجين صورة الشهادة' });
    expect((await apply(teachers, 't1', form, now)).ok).toBe(true);
    await decide(teachers, 'admin', 't1', true, '', now);
    expect(await apply(teachers, 't1', form, now)).toEqual({ ok: false, reason: 'already_approved' });
  });
});

describe('admin approves teachers (ADR-0035)', () => {
  it('only a custom claim or the allow-list is an admin', () => {
    expect(isAdmin({ admin: 'true' }, 'u', [])).toBe(true);
    expect(isAdmin({ admin: true }, 'u', [])).toBe(true);
    expect(isAdmin({ admin: 'false' }, 'u', [])).toBe(false);
    expect(isAdmin(undefined, 'boss', ['boss'])).toBe(true);
    expect(isAdmin({}, 'u', ['boss'])).toBe(false);
  });

  it('lists pending first; decides once; never on your own application', async () => {
    const teachers = new MemoryTeacherRepo();
    await apply(teachers, 'late', form, new Date('2026-12-09T13:00:00Z'));
    await apply(teachers, 'early', form, new Date('2026-12-09T11:00:00Z'));
    await apply(teachers, 'done', form, now);
    await decide(teachers, 'admin', 'done', true, '', now);
    expect((await listApplications(teachers)).map((a) => a.userId)).toEqual(['early', 'late', 'done']);
    expect(await decide(teachers, 'admin', 'done', false, '', now)).toEqual({ ok: false, reason: 'not_pending' });
    expect(await decide(teachers, 'admin', 'ghost', true, '', now)).toEqual({ ok: false, reason: 'not_found' });
    expect(await decide(teachers, 'early', 'early', true, '', now)).toEqual({ ok: false, reason: 'self' });
    expect((await teachers.application('done'))?.decidedBy).toBe('admin');
  });
});

describe('teacher runs a class', () => {
  it('only approved teachers create classes', async () => {
    const teachers = new MemoryTeacherRepo();
    const live = new MemoryLiveRepo([]);
    await apply(teachers, 't1', form, now);
    expect(await createClass(teachers, live, 't1', classInput, now)).toEqual({ ok: false, reason: 'not_teacher' });
  });

  it('checks title, level, time, seats ≤ 6 and the fixed prices', async () => {
    const { teachers, live } = await approvedTeacher();
    const bad = async (over: Record<string, unknown>) => {
      const r = await createClass(teachers, live, 't1', { ...classInput, ...over }, now);
      return r.ok ? 'ok' : r.reason;
    };
    expect(await bad({ titleAr: 'ا' })).toBe('bad_title');
    expect(await bad({ level: 'C2' })).toBe('bad_level');
    expect(await bad({ startsAt: now.toISOString() })).toBe('bad_time');
    expect(await bad({ startsAt: 'tomorrow' })).toBe('bad_time');
    expect(await bad({ seatsMax: 7 })).toBe('bad_seats');
    expect(await bad({ seatsMax: 0 })).toBe('bad_seats');
    expect(await bad({ priceGems: 75 })).toBe('bad_price');
    expect(live.records).toHaveLength(0);
  });

  it('creates, shows on the dashboard, refuses an overlap, fills only the opened seats', async () => {
    const { teachers, live } = await approvedTeacher();
    const r = await createClass(teachers, live, 't1', classInput, now, () => 'k1');
    expect(r).toMatchObject({ ok: true, class: { id: 'k1', teacherName: 'سارة علي', seatsMax: 4, priceGems: 0, ended: false } });
    expect((await createClass(teachers, live, 't1', classInput, now)).ok).toBe(false);
    expect((await teacherStatus(teachers, live, 't1', now)).classes.map((c) => c.id)).toEqual(['k1']);
    const learners = new MemoryRepo();
    for (const u of ['a', 'b', 'c', 'd']) expect((await book(learners, live, u, 'k1', now)).ok).toBe(true);
    expect(await book(learners, live, 'e', 'k1', now)).toEqual({ ok: false, reason: 'full' });
  });

  it('the teacher enters as teacher, ends the class, and then the room is closed', async () => {
    const { teachers, live } = await approvedTeacher();
    await createClass(teachers, live, 't1', classInput, now, () => 'k1');
    await book(new MemoryRepo(), live, 'a', 'k1', now);
    const atClass = new Date(Date.parse(inTwoHours) - 5 * 60_000);
    const t = joinTicket((await live.get('k1'))!, 't1', 1, SECRET, atClass)!;
    expect(t).toMatchObject({ isTeacher: true, maxMembers: 5, titleAr: 'اطلب أكلك في مطعم', level: 'A1', seatsMax: 4 });
    expect(await endClass(live, 'a', 'k1', atClass)).toEqual({ ok: false, reason: 'not_teacher' });
    expect(await endClass(live, 't1', 'k1', atClass)).toEqual({ ok: true });
    expect(await endClass(live, 't1', 'k1', atClass)).toEqual({ ok: false, reason: 'already_ended' });
    expect(joinTicket((await live.get('k1'))!, 'a', 1, SECRET, atClass)).toBeNull();
    expect((await teacherStatus(teachers, live, 't1', atClass)).classes).toEqual([]);
  });
});

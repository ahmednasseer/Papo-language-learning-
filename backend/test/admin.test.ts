import { describe, expect, it } from 'vitest';
import { deductGems, grantGems, learnerSummary, MAX_GRANT } from '../src/domain/admin.js';
import { learnerRows, overview, type RawItem } from '../src/domain/admin_stats.js';
import { emptyState } from '../src/domain/progress.js';
import { fileKey, listContent, manifest, MANIFEST_KEY, readPack, savePack, type ContentStore } from '../src/domain/content.js';
import { checkEvent } from '../src/domain/events.js';
import { load, serverEvent, transact } from '../src/domain/sync.js';
import { MemoryRepo } from './memory.js';

const now = new Date('2026-12-10T12:00:00Z');

async function learner() {
  const repo = new MemoryRepo();
  await transact(repo, 'u1', () => ({ events: [serverEvent('seed-1', 'gems_purchased', { gems: 100 }, now)], result: undefined }));
  return repo;
}
const grant = (amount: unknown, reason: unknown = 'تعويض عن مشكلة', requestId = 'req-00000001', userId = 'u1') => ({ userId, amount, reason, requestId });

describe('the team adds gems from the dashboard (ADR-0038, «الجواهر من التعلم أو المتجر»)', () => {
  it('adds them with a reason, and never counts them as bought', async () => {
    const repo = await learner();
    expect(await grantGems(repo, 'boss', grant(50), now)).toEqual({ ok: true, gems: 150 });
    const s = (await load(repo, 'u1')).state;
    expect(s.gems).toBe(150);
    expect(s.gemsBought).toBe(100);
    expect([...repo.events.values()].find((e) => e.type === 'gems_granted')?.payload).toEqual({ gems: 50, reason: 'تعويض عن مشكلة', by: 'boss' });
  });

  it('the same request never adds twice', async () => {
    const repo = await learner();
    await grantGems(repo, 'boss', grant(50), now);
    expect(await grantGems(repo, 'boss', grant(50), now)).toEqual({ ok: true, gems: 150 });
  });

  it('refuses no reason, a bad amount, or a learner who does not exist', async () => {
    const repo = await learner();
    expect(await grantGems(repo, 'boss', grant(50, ' '), now)).toEqual({ ok: false, reason: 'needs_reason' });
    for (const a of [0, -5, 2.5, MAX_GRANT + 1, 'x']) expect(await grantGems(repo, 'boss', grant(a), now)).toEqual({ ok: false, reason: 'bad_amount' });
    // MemoryRepo holds one learner whatever the id, so "nobody" is an empty repo.
    expect(await grantGems(new MemoryRepo(), 'boss', grant(5, 'سبب', 'req-00000002', 'ghost'), now)).toEqual({ ok: false, reason: 'not_found' });
    expect(await grantGems(repo, 'boss', grant(5, 'سبب', 'req-00000002', 'bad id!'), now)).toEqual({ ok: false, reason: 'bad_user' });
    expect((await load(repo, 'u1')).state.gems).toBe(100);
  });

  it('the app can never send a grant itself', () => {
    const v = checkEvent({ eventId: 'abcdefgh-9', seq: 1, type: 'gems_granted', schemaVersion: 1, createdAt: now.toISOString(), payload: { gems: 999 } }, now);
    expect(v).toEqual({ ok: false, reason: 'unknown_type' });
  });

  it('shows a learner, or says there is none', async () => {
    const repo = await learner();
    expect(await learnerSummary(repo, 'u1')).toMatchObject({ found: true, gems: 100 });
    expect(await learnerSummary(new MemoryRepo(), 'u1')).toEqual({ found: false });
  });
});

class MemoryContent implements ContentStore {
  objects = new Map<string, { body: string; cache: string }>();
  order: string[] = [];
  async getText(key: string) {
    return this.objects.get(key)?.body ?? null;
  }
  async put(key: string, body: string, _type: string, cache: string) {
    this.objects.set(key, { body, cache });
    this.order.push(key);
  }
}

async function published() {
  const store = new MemoryContent();
  const img = { path: 'images/apfel.svg', sha256: 'a'.repeat(64), bytes: 10, kind: 'image' };
  const pack = '{"lessons":[{"image":"images/apfel.svg"}]}';
  const first = await savePack(store, 'packs/a1_u1.json', pack, 0, now);
  // savePack refuses missing images, so the image is published first, as publish_content.py does.
  expect(first).toMatchObject({ ok: false, reason: 'missing_images', missingImages: ['images/apfel.svg'] });
  await store.put(MANIFEST_KEY, JSON.stringify({ schema: 1, version: 5, files: [img] }), 'application/json', '');
  expect(await savePack(store, 'packs/a1_u1.json', pack, 5, now)).toMatchObject({ ok: true });
  store.order = [];
  return store;
}

describe('the team edits the curriculum (ADR-0038, «باقات المحتوى بـ hash», «التعديل من السيرفر مش بنسخة»)', () => {
  it('publishes the file under its hash, then the manifest last with a newer version', async () => {
    const store = await published();
    const before = await manifest(store);
    const r = await savePack(store, 'packs/a1_u1.json', '{"lessons":[]}', before.version, now);
    expect(r.ok).toBe(true);
    const after = await manifest(store);
    expect(after.version).toBeGreaterThan(before.version);
    const f = after.files.find((x) => x.path === 'packs/a1_u1.json')!;
    expect(store.order).toEqual([fileKey(f), MANIFEST_KEY]);
    expect(store.objects.get(fileKey(f))?.cache).toContain('immutable');
    expect(after.files).toHaveLength(2);
    expect(await readPack(store, 'packs/a1_u1.json')).toEqual({ ok: true, version: after.version, text: '{"lessons":[]}' });
  });

  it('adds a new pack and lists it', async () => {
    const store = await published();
    const v = (await manifest(store)).version;
    await savePack(store, 'packs/stories_a2.json', '{}', v, now);
    expect((await listContent(store)).files.map((f) => [f.path, f.kind])).toContainEqual(['packs/stories_a2.json', 'stories']);
  });

  it('refuses bad JSON, bad names, or an edit made on an old version', async () => {
    const store = await published();
    const v = (await manifest(store)).version;
    expect(await savePack(store, 'packs/a1_u1.json', '{bad', v, now)).toEqual({ ok: false, reason: 'bad_json' });
    for (const p of ['../x.json', 'packs/A1.json', 'images/x.json', 'packs/x.js']) expect(await savePack(store, p, '{}', v, now)).toEqual({ ok: false, reason: 'bad_path' });
    expect(await savePack(store, 'packs/a1_u1.json', '{}', v - 1, now)).toEqual({ ok: false, reason: 'stale_version' });
    expect(store.order).toEqual([]);
  });
});

describe('the team takes gems back (ADR-0040)', () => {
  it('deducts with a reason, never below zero, never twice', async () => {
    const repo = await learner();
    const take = (amount: number, requestId = 'req-00000009') => ({ userId: 'u1', amount, reason: 'إضافة غلط', requestId });
    expect(await deductGems(repo, 'boss', take(500), now)).toEqual({ ok: false, reason: 'not_enough_gems' });
    expect(await deductGems(repo, 'boss', take(40), now)).toEqual({ ok: true, gems: 60 });
    expect(await deductGems(repo, 'boss', take(40), now)).toEqual({ ok: true, gems: 60 });
    expect((await load(repo, 'u1')).state.gemsBought).toBe(100);
  });
});

describe('dashboard numbers («الأرقام بتحكي»)', () => {
  const today = new Date('2026-12-10T12:00:00Z');
  const state = (activeDays: string[], extra: Record<string, unknown> = {}) => ({ ...emptyState(), activeDays, ...extra });
  const items: RawItem[] = [
    { pk: 'USER#a', sk: 'STATE', state: state(['2026-12-01', '2026-12-09', '2026-12-10'], { xp: 300, gems: 40, gemsBought: 100 }) },
    { pk: 'USER#b', sk: 'STATE', state: state(['2026-11-20']) },
    { pk: 'USER#c', sk: 'STATE', state: state(['2026-12-08'], { plusUntil: '2027-01-01' }) },
    { pk: 'USER#a', sk: 'EVENT#1', type: 'lesson_completed', day: '2026-12-10' },
    { pk: 'USER#a', sk: 'EVENT#2', type: 'lesson_completed', day: '2026-12-02' },
    { pk: 'USER#a', sk: 'EVENT#3', type: 'gems_granted', day: '2026-12-05', payload: { gems: 25 } },
    { pk: 'TEACHER_APPS', sk: 't1', application: { status: 'pending' } },
    { pk: 'TEACHER_APPS', sk: 't2', application: { status: 'approved' } },
    { pk: 'REPORTS', sk: '2026-12-09T10:00:00.000Z#x', kind: 'ai' },
    { pk: 'REPORTS', sk: '2026-11-01T10:00:00.000Z#y', kind: 'ai' },
    { pk: 'GLOBAL', sk: 'AIUSE#2026-12-10', used: 12 },
    { pk: 'CLASSES', sk: 'c1', record: { startsAt: '2026-12-11T10:00:00Z' } },
    { pk: 'CLASSES', sk: 'c2', record: { startsAt: '2026-12-01T10:00:00Z', endedAt: '2026-12-01T11:00:00Z' } },
  ];

  it('counts learners, activity, lessons by day, gems, teachers, classes, reports and AI', () => {
    const o = overview(items, today);
    expect(o.learners).toEqual({ total: 3, activeToday: 1, activeYesterday: 1, active7d: 2, active7dBefore: 1, new7d: 1 });
    expect(o.lessons.byDay).toHaveLength(14);
    expect(o.lessons.last7d).toBe(1);
    expect(o.lessons.prev7d).toBe(1);
    expect(o.gems).toEqual({ bought: 100, granted30d: 25, inWallets: 40 });
    expect(o.teachers).toEqual({ pending: 1, approved: 1 });
    expect(o.classes.upcoming).toBe(1);
    expect(o.reports.last7d).toBe(1);
    expect(o.aiTurns).toEqual({ today: 12, yesterday: 0 });
  });

  it('lists learners, most recently active first, with Plus and streak', () => {
    const rows = learnerRows(items, '2026-12-10');
    expect(rows.map((r) => r.userId)).toEqual(['a', 'c', 'b']);
    expect(rows[0]).toMatchObject({ xp: 300, gems: 40, daysActive: 3, firstActive: '2026-12-01', lastActive: '2026-12-10', plus: false });
    expect(rows[0]!.streak).toBe(2);
    expect(rows[1]!.plus).toBe(true);
  });
});

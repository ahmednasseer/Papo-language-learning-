import { createDecipheriv } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { book, cancel, joinTicket, MAX_LEARNERS, sendGift, TOKEN_SECONDS, zegoToken04, type LiveClassRecord } from '../src/domain/live.js';
import { verifyAndCredit } from '../src/domain/purchases.js';
import { load } from '../src/domain/sync.js';
import { MemoryLiveRepo, MemoryRepo } from './memory.js';

const now = new Date('2026-11-27T12:00:00Z');
const SECRET = '0123456789abcdef0123456789abcdef';

function cls(over: Partial<LiveClassRecord> = {}): LiveClassRecord {
  return {
    id: 'c1',
    titleAr: 'الـAkkusativ ببساطة',
    titleDe: 'Akkusativ einfach',
    level: 'A1',
    teacherName: 'Frau Weber',
    teacherUserId: 'teacher-1',
    teacherRating: 4.9,
    startsAt: '2026-11-27T12:05:00Z',
    priceGems: 0,
    learners: [],
    ...over,
  };
}

async function richLearner(repo: MemoryRepo, uid: string) {
  await verifyAndCredit(repo, { verify: async () => ({ valid: true }) }, uid, { platform: 'android', productId: 'papo_gems_500', token: `t-${uid}` }, true, now);
}

describe('live classes («اللايف 6 بالكتير», ADR-0004)', () => {
  it('six learners at most', async () => {
    const repo = new MemoryRepo();
    const live = new MemoryLiveRepo([cls()]);
    for (let i = 0; i < MAX_LEARNERS; i++) expect((await book(repo, live, `u${i}`, 'c1', now)).ok).toBe(true);
    expect(await book(repo, live, 'u7', 'c1', now)).toEqual({ ok: false, reason: 'full' });
  });

  it('a gem class takes the price; cancelling gives it back; free classes cost nothing', async () => {
    const repo = new MemoryRepo();
    const live = new MemoryLiveRepo([cls({ id: 'paid', priceGems: 150, startsAt: '2026-11-28T12:00:00Z' }), cls()]);
    expect(await book(repo, live, 'poor', 'paid', now)).toEqual({ ok: false, reason: 'not_enough_gems' });
    expect((await live.get('paid'))!.learners).toEqual([]);
    await richLearner(repo, 'u1');
    expect((await book(repo, live, 'u1', 'paid', now)).ok).toBe(true);
    expect((await load(repo, 'u1')).state.gems).toBe(350);
    expect(await cancel(repo, live, 'u1', 'paid', now)).toBe(true);
    expect((await load(repo, 'u1')).state.gems).toBe(500);
    expect((await book(repo, live, 'poor', 'c1', now)).ok).toBe(true);
  });
});

describe('gifts («هدايا اللايف»)', () => {
  it('fixed price, only inside a class you joined, one gift_sent event', async () => {
    const repo = new MemoryRepo();
    const live = new MemoryLiveRepo([cls({ learners: ['u1'] })]);
    expect(await sendGift(repo, live, 'u1', 'c1', 'gift-tea', 'req-00001', now)).toEqual({ ok: false, reason: 'not_enough_gems' });
    await richLearner(repo, 'u1');
    expect(await sendGift(repo, live, 'u1', 'c1', 'gift-tea', 'req-00002', now)).toEqual({ ok: true, gems: 490 });
    expect(await sendGift(repo, live, 'u2', 'c1', 'gift-tea', 'req-00003', now)).toEqual({ ok: false, reason: 'not_in_class' });
    expect(await sendGift(repo, live, 'u1', 'c1', 'gift-mystery-box', 'req-00004', now)).toEqual({ ok: false, reason: 'unknown_gift' });
    const sent = [...repo.events.values()].filter((e) => e.type === 'gift_sent');
    expect(sent).toHaveLength(1);
    expect(sent[0]!.payload).toMatchObject({ giftId: 'gift-tea', price: 10, teacherUserId: 'teacher-1' });
  });
});

describe('ZEGO join token (ADR-0011)', () => {
  it('token04 decrypts with the secret to the expected claims', () => {
    const iv = Buffer.from('fedcba9876543210');
    const t = zegoToken04(123456, 'u1', SECRET, TOKEN_SECONDS, now, '', { nonce: 42, iv });
    expect(t.startsWith('04')).toBe(true);
    const bin = Buffer.from(t.slice(2), 'base64');
    const expire = Number(bin.readBigInt64BE(0));
    const ivLen = bin.readUInt16BE(8);
    const ivRead = bin.subarray(10, 10 + ivLen);
    const encLen = bin.readUInt16BE(10 + ivLen);
    const enc = bin.subarray(12 + ivLen, 12 + ivLen + encLen);
    const d = createDecipheriv('aes-256-cbc', Buffer.from(SECRET), ivRead);
    const claims = JSON.parse(Buffer.concat([d.update(enc), d.final()]).toString());
    expect(claims).toMatchObject({ app_id: 123456, user_id: 'u1', nonce: 42, expire, payload: '' });
    expect(expire - claims.ctime).toBe(15 * 60);
  });

  it('only booked learners and the teacher, only around class time, alias names', () => {
    const c = cls({ learners: ['u1'] });
    const t = joinTicket(c, 'u1', 1, SECRET, now)!;
    expect(t).toMatchObject({ roomId: 'class_c1', userName: 'learner-1', isTeacher: false, maxMembers: 7 });
    expect(joinTicket(c, 'stranger', 1, SECRET, now)).toBeNull();
    expect(joinTicket(c, 'u1', 1, SECRET, new Date('2026-11-27T10:00:00Z'))).toBeNull();
    expect(joinTicket(c, 'teacher-1', 1, SECRET, now)?.isTeacher).toBe(true);
    expect(() => zegoToken04(1, 'u', 'short', 60, now)).toThrow();
  });
});

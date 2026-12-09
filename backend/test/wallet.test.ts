import { describe, expect, it } from 'vitest';
import { checkEvent } from '../src/domain/events.js';
import { gemStatus, giveParentConsent, purchaseEventId, verifyAndCredit, type ReceiptVerifier } from '../src/domain/purchases.js';
import { load, sync } from '../src/domain/sync.js';
import { GEM_PACKS, LIVE_GIFTS, SHOP_ITEMS } from '../src/domain/wallet.js';
import { MemoryRepo } from './memory.js';

const now = new Date('2026-11-27T12:00:00Z');
const okStore: ReceiptVerifier = { verify: async () => ({ valid: true }) };
const badStore: ReceiptVerifier = { verify: async () => ({ valid: false, reason: 'state_1' }) };
const proof = (token: string, productId = 'papo_gems_100') => ({ platform: 'android' as const, productId, token });

describe('gem packs through store billing only (ADR-0009, «الجواهر من التعلم أو المتجر», «الفلوس والصغيرين»)', () => {
  it('credits a verified receipt once, and keeps bought gems apart', async () => {
    const repo = new MemoryRepo();
    const r1 = await verifyAndCredit(repo, okStore, 'u1', proof('tok-1'), true, now);
    expect(r1).toEqual({ credited: true, gems: 100 });
    const again = await verifyAndCredit(repo, okStore, 'u1', proof('tok-1'), true, now);
    expect(again).toEqual({ credited: true, gems: 100 });
    const { state } = await load(repo, 'u1');
    expect(state.gems).toBe(100);
    expect(state.gemsBought).toBe(100);
    expect(repo.events.has(purchaseEventId(proof('tok-1')))).toBe(true);
  });

  it('a receipt the store does not confirm credits nothing', async () => {
    const repo = new MemoryRepo();
    expect(await verifyAndCredit(repo, badStore, 'u1', proof('tok-x'), true, now)).toEqual({ credited: false, reason: 'invalid_receipt' });
    expect((await load(repo, 'u1')).state.gems).toBe(0);
  });

  it('unknown products are refused before the store is asked', async () => {
    let asked = false;
    const spy: ReceiptVerifier = { verify: async () => ((asked = true), { valid: true }) };
    const r = await verifyAndCredit(new MemoryRepo(), spy, 'u1', proof('t', 'papo_gems_999999'), true, now);
    expect(r).toEqual({ credited: false, reason: 'unknown_product' });
    expect(asked).toBe(false);
  });

  it('minors need a parent and have a monthly cap of one pack', async () => {
    const repo = new MemoryRepo();
    expect(await verifyAndCredit(repo, okStore, 'kid', proof('k1'), false, now)).toEqual({ credited: false, reason: 'needs_parent_consent' });
    await giveParentConsent(repo, 'kid', now);
    expect((await verifyAndCredit(repo, okStore, 'kid', proof('k2'), false, now)).credited).toBe(true);
    expect(await verifyAndCredit(repo, okStore, 'kid', proof('k3'), false, now)).toEqual({ credited: false, reason: 'monthly_cap_reached' });
    const status = await gemStatus(repo, 'kid', false, now);
    expect(status.monthlyCap).toBe(1);
    expect(status.verdicts['papo_gems_500']).toBe('monthly_cap_reached');
    // Next month the cap starts again.
    expect((await verifyAndCredit(repo, okStore, 'kid', proof('k4'), false, new Date('2026-12-02T10:00:00Z'))).credited).toBe(true);
  });

  it('a concurrent write is retried, never loses gems', async () => {
    const repo = new MemoryRepo();
    await verifyAndCredit(repo, okStore, 'u1', proof('a'), true, now);
    repo.conflictOnce = true;
    await verifyAndCredit(repo, okStore, 'u1', proof('b'), true, now);
    expect((await load(repo, 'u1')).state.gems).toBe(200);
  });

  it('the app cannot send server-only wallet events', () => {
    for (const type of ['gems_purchased', 'gift_sent', 'class_booked', 'parent_consent_given']) {
      const v = checkEvent({ eventId: 'abcdefgh-9', seq: 1, type, schemaVersion: 1, createdAt: now.toISOString(), payload: { gems: 9999 } }, now);
      expect(v).toEqual({ ok: false, reason: 'unknown_type' });
    }
  });
});

describe('safeguards that stay («الجواهر للحاجات الاختيارية», «السعر ظاهر وثابت», «ممنوع العشوائية», «هدايا اللايف»)', () => {
  it('every pack and gift has one fixed amount; nothing random', () => {
    for (const gems of Object.values(GEM_PACKS)) expect(Number.isInteger(gems)).toBe(true);
    for (const g of LIVE_GIFTS) expect(Number.isInteger(g.price) && g.price > 0).toBe(true);
  });

  it('gems buy optional things only: no lessons, hints, XP or boosts', () => {
    const allowed = new Set(['freeze', 'giftFreeze', 'outfit', 'theme', 'story']);
    for (const i of SHOP_ITEMS) expect(allowed.has(i.kind)).toBe(true);
  });

  it('the server price wins over a price the app sends', async () => {
    const repo = new MemoryRepo();
    await verifyAndCredit(repo, okStore, 'u1', proof('p'), true, now);
    const e = { eventId: 'shop-0001', seq: 1, type: 'shop_purchase_requested', schemaVersion: 1, createdAt: now.toISOString(), payload: { itemId: 'theme-night', price: 1 } };
    const r = await sync(repo, 'u1', { appBuild: 1, events: [e] }, now, 1);
    // 150 on the server's list, so 100 gems are not enough and nothing is spent.
    expect(r.gems).toBe(100);
    expect((await load(repo, 'u1')).state.owned).toEqual([]);
    const f = { ...e, eventId: 'shop-0002', payload: { itemId: 'freeze', price: 0 } };
    const r2 = await sync(repo, 'u1', { appBuild: 1, events: [f] }, now, 1);
    expect(r2.gems).toBe(50);
    expect(r2.freezes).toBe(3);
  });
});

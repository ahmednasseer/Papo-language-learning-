import { describe, expect, it } from 'vitest';
import { CONSENT_VERSION, handleAi, type AiDeps, type AiProvider } from '../src/domain/ai.js';
import { AI_DAY_PRICE, EARLY_STORY_PRICE, grantPlusMonth, LearnerAiWallet, PLUS_MONTHLY_GEMS, aiAccess, type SubscriptionVerifier } from '../src/domain/feature_access.js';
import { apply, emptyState } from '../src/domain/progress.js';
import { load, serverEvent, transact } from '../src/domain/sync.js';
import { MemoryAiStore, MemoryRepo } from './memory.js';

const day1 = new Date('2026-11-27T12:00:00Z');
const day2 = new Date('2026-11-28T12:00:00Z');

const provider: AiProvider = { id: 'fake', displayName: 'Fake', chat: async () => '{"de":"Hallo","ar":"أهلاً","corrections":[]}' };
const chat = { scenario: 'cafe', level: 'A1', history: [{ learner: true, text: 'Hallo' }] };

async function giveGems(repo: MemoryRepo, uid: string, gems: number) {
  await transact(repo, uid, () => ({ events: [serverEvent(`seed-${gems}-${Math.random()}`, 'gems_purchased', { gems }, day1)], result: undefined }));
}

function deps(repo: MemoryRepo, now: Date): AiDeps {
  return { provider, store: new MemoryAiStore(), wallet: new LearnerAiWallet(repo), limits: { dailyTurns: 20, dailyVoiceTurns: 5, globalDailyTurns: 100 }, enabled: true, now };
}

describe('«الميزات بالجواهر مش بالأيام» (ADR-0020)', () => {
  it('Papo AI is open on the very first day, free, with no waiting days', async () => {
    const repo = new MemoryRepo();
    const d = deps(repo, day1);
    await handleAi('consent', 'u1', { given: true, version: CONSENT_VERSION }, d);
    const status = await handleAi('status', 'u1', {}, d);
    expect(status.body['access']).toMatchObject({ open: true, reason: 'trial', price: 0 });
    expect((await handleAi('chat', 'u1', chat, d)).status).toBe(200);
    expect((await load(repo, 'u1')).state.aiTrialUsed).toBe(true);
  });

  it('the next day costs a fixed, visible price; paying needs enough gems and is charged once', async () => {
    const repo = new MemoryRepo();
    const d1 = deps(repo, day1);
    await handleAi('consent', 'u1', { given: true, version: CONSENT_VERSION }, d1);
    await handleAi('chat', 'u1', chat, d1);
    const d2 = { ...deps(repo, day2), store: d1.store };
    const locked = await handleAi('chat', 'u1', chat, d2);
    expect(locked.status).toBe(402);
    expect(locked.body).toMatchObject({ error: 'needs_gems', price: AI_DAY_PRICE, gems: 0 });
    expect((await handleAi('unlock', 'u1', {}, d2)).status).toBe(402);
    await giveGems(repo, 'u1', 20);
    const paid = await handleAi('unlock', 'u1', {}, d2);
    expect(paid.body).toMatchObject({ ok: true, gems: 20 - AI_DAY_PRICE });
    // Paying again the same day charges nothing.
    expect((await handleAi('unlock', 'u1', {}, d2)).body).toMatchObject({ ok: true, gems: 20 - AI_DAY_PRICE });
    expect((await handleAi('chat', 'u1', chat, d2)).status).toBe(200);
    expect((await load(repo, 'u1')).state.gems).toBe(20 - AI_DAY_PRICE);
  });

  it('Plus opens every day and adds a fixed number of gems once per month and token', async () => {
    const repo = new MemoryRepo();
    const ok: SubscriptionVerifier = { verify: async () => ({ valid: true, expiresAt: '2026-12-27T00:00:00Z' }) };
    const proof = { platform: 'android' as const, productId: 'papo_plus_monthly', token: 'sub-1' };
    expect(await grantPlusMonth(repo, ok, 'u1', proof, day1)).toEqual({ granted: true, gems: PLUS_MONTHLY_GEMS, until: '2026-12-27' });
    expect(await grantPlusMonth(repo, ok, 'u1', proof, day2)).toEqual({ granted: false, reason: 'already_granted' });
    const s = (await load(repo, 'u1')).state;
    expect(s.gems).toBe(PLUS_MONTHLY_GEMS);
    expect(aiAccess({ ...s, aiTrialUsed: true }, '2026-12-20')).toMatchObject({ open: true, reason: 'plus' });
    expect(aiAccess({ ...s, aiTrialUsed: true }, '2026-12-28')).toMatchObject({ open: false, reason: 'locked' });
  });

  it('Plus is never granted without the store, nor for other products', async () => {
    const repo = new MemoryRepo();
    const bad: SubscriptionVerifier = { verify: async () => ({ valid: false }) };
    expect(await grantPlusMonth(repo, bad, 'u1', { platform: 'android', productId: 'papo_plus_yearly', token: 't' }, day1)).toEqual({ granted: false, reason: 'invalid_receipt' });
    expect(await grantPlusMonth(repo, bad, 'u1', { platform: 'android', productId: 'papo_gems_100', token: 't' }, day1)).toEqual({ granted: false, reason: 'unknown_product' });
    expect((await load(repo, 'u1')).state.gems).toBe(0);
  });

  it('a story before its unit has a fixed server price and is owned once', () => {
    const buy = (id: string, seq: number) => ({ ...serverEvent(`b${seq}`, 'gems_purchased', {}, day1), seq, type: 'shop_purchase_requested' as const, payload: { itemId: id, price: 1 } });
    let s = { ...emptyState(), gems: 100 };
    s = apply(s, [buy('story-early:vienna-3', 1)]);
    expect(s.gems).toBe(100 - EARLY_STORY_PRICE);
    s = apply(s, [buy('story-early:vienna-3', 2)]);
    expect(s.gems).toBe(100 - EARLY_STORY_PRICE);
    expect(apply({ ...emptyState(), gems: 100 }, [buy('story-early:../x', 3)]).gems).toBe(100);
  });
});

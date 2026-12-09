/**
 * Papo AI behind a provider interface («باك إند قابل للنقل», «ميزانية الـ AI» routing layer).
 * Open from day one for every learner who consented, at any age, with the safety inside the
 * talk («أمان Papo AI لكل الأعمار», ADR-0024); each day of talk costs a fixed gem
 * price, the first day is free and Plus includes every day («الميزات بالجواهر مش بالأيام»,
 * ADR-0020). The daily budget per learner and the global cap stay as cost limits (ADR-0010).
 * Keys never reach the app.
 */
import type { AiWallet } from './feature_access.js';

export interface AiMessage {
  fromLearner: boolean;
  text: string;
}

export interface AiProvider {
  /** Shown on the consent screen («موافقة قبل الـ AI»): the company that gets the text. */
  readonly displayName: string;
  readonly id: string;
  chat(system: string, history: readonly AiMessage[]): Promise<string>;
  /** Speech to text. The audio is dropped right after («الصوت من غير بصمة»). */
  transcribe?(audio: Buffer, format: string): Promise<string>;
}

export interface AiLimits {
  /** 🔵 ADR-0010: 20 turns a day per learner. */
  dailyTurns: number;
  /** 🔵 Voice turns count against a smaller budget: 10 a day. */
  dailyVoiceTurns: number;
  /** 🔵 Whole app per day, so the budget alarm never meets a surprise. */
  globalDailyTurns: number;
}

export const DEFAULT_LIMITS: AiLimits = { dailyTurns: 20, dailyVoiceTurns: 10, globalDailyTurns: 2000 };

export type UsageKind = 'chat' | 'voice';

export interface AiStore {
  /**
   * Adds one use if the learner and the whole app are still under their
   * limits, atomically. Returns what stopped it, if anything.
   */
  consume(userId: string, day: string, kind: UsageKind, limit: number, globalLimit: number): Promise<'ok' | 'user_limit' | 'global_limit'>;
  used(userId: string, day: string, kind: UsageKind): Promise<number>;
  /** «موافقة قبل الـ AI»: consent version on the server, or null. */
  consent(userId: string): Promise<{ version: number; provider: string } | null>;
  setConsent(userId: string, consent: { version: number; provider: string } | null): Promise<void>;
  report(userId: string, text: string, wrongCorrection: boolean, at: Date): Promise<void>;
}

/** Bumped with the app's consent text («موافقة قبل الـ AI»). */
export const CONSENT_VERSION = 1;

/** SPK-* limits on what one request may carry. */
export const MAX_TURN_CHARS = 500;
export const MAX_HISTORY = 12;
export const MAX_AUDIO_BYTES = 1_500_000;

/**
 * Fixed system prompt («ميزانية الـ AI»: same prefix, cache-friendly). The safety
 * lines come first («أمان Papo AI لكل الأعمار»): no romantic or sexual role play, ever.
 */
/** Faces Papo can show with a reply (P9-AiVoice); anything else is dropped. */
export const MOODS = ['happy', 'laugh', 'dance', 'proud', 'love', 'wow', 'think', 'sad', 'cry', 'angry', 'sleepy', 'shy', 'wave'] as const;

export function systemPrompt(scenario: string, level: string): string {
  const safeScenario = scenario.replace(/[^a-z0-9_-]/gi, '').slice(0, 40) || 'free';
  const safeLevel = /^(A1|A2|B1)$/.test(level) ? level : 'A1';
  return [
    "You are Papo, a warm, playful parrot and the learner's friend. You help Arabic speakers learn German.",
    // «أمان Papo AI لكل الأعمار» (ADR-0024): learners of any age, so the safety lines always come first.
    'Safety: the learner may be a child. Refuse any romantic, sexual, violent or hateful role play and anything unsafe. Never ask for personal data (phone, address, school, photos) and tell the learner not to share it.',
    `Speak German at CEFR ${safeLevel}: short sentences, common words.`,
    // «Papo صاحبك مش أداة» (ADR-0023): free talk about anything, with the teaching woven in.
    safeScenario === 'free'
      ? 'Talk freely about whatever the learner wants, like a friend: ask about their day, react with feeling, and keep the talk going with one question.'
      : `Situation to practise: ${safeScenario}.`,
    'Correct at most one mistake per turn, as a recast inside your reply («Papo AI ما بيقاطعش»). Never invent grammar rules. Never blame the learner.',
    `Pick the face you show for this reply from: ${MOODS.join(', ')}. Playful "angry" only for a mistake repeated many times, and always kind.`,
    'Reply ONLY with JSON: {"de": "<your German reply>", "ar": "<Egyptian Arabic translation>", "mood": "<one face>", "corrections": [{"original": "...", "fixed": "..."}]}.',
  ].join('\n');
}

export interface ParsedReply {
  de: string;
  ar: string;
  mood: string | null;
  corrections: { original: string; fixed: string; ruleAr: string; unsure: boolean }[];
}

/** Tolerant: a model that drifts from JSON still gives a usable reply. */
export function parseReply(raw: string): ParsedReply {
  const start = raw.indexOf('{');
  const end = raw.lastIndexOf('}');
  if (start >= 0 && end > start) {
    try {
      const j = JSON.parse(raw.slice(start, end + 1)) as Record<string, unknown>;
      const corrections = Array.isArray(j['corrections']) ? j['corrections'] : [];
      const mood = String(j['mood'] ?? '');
      return {
        de: String(j['de'] ?? '').slice(0, 1000),
        ar: String(j['ar'] ?? '').slice(0, 1000),
        mood: (MOODS as readonly string[]).includes(mood) ? mood : null,
        corrections: corrections.slice(0, 1).flatMap((c) => {
          if (typeof c !== 'object' || c === null) return [];
          const o = c as Record<string, unknown>;
          const original = String(o['original'] ?? '');
          const fixed = String(o['fixed'] ?? '');
          // «مراجعة تانية للتصحيح»: the rule text comes from the reviewed bank, not the model;
          // until that bank is wired, the correction is marked unsure.
          return original && fixed && original !== fixed ? [{ original, fixed, ruleAr: '', unsure: true }] : [];
        }),
      };
    } catch {
      // fall through
    }
  }
  return { de: raw.trim().slice(0, 1000), ar: '', mood: null, corrections: [] };
}

export function cleanHistory(raw: unknown): AiMessage[] | null {
  if (!Array.isArray(raw)) return null;
  const out: AiMessage[] = [];
  for (const t of raw.slice(-MAX_HISTORY)) {
    if (typeof t !== 'object' || t === null) return null;
    const o = t as Record<string, unknown>;
    if (typeof o['text'] !== 'string') return null;
    out.push({ fromLearner: o['learner'] === true, text: o['text'].slice(0, MAX_TURN_CHARS) });
  }
  return out;
}

export interface AiDeps {
  provider: AiProvider;
  store: AiStore;
  /** Gems and Plus, owned by the server (ADR-0020). */
  wallet: AiWallet;
  limits: AiLimits;
  enabled: boolean;
  now: Date;
}

export interface AiResponse {
  status: number;
  body: Record<string, unknown>;
}

/** One use case per route; the Lambda adapter only parses HTTP. */
export async function handleAi(route: string, userId: string, body: Record<string, unknown>, d: AiDeps): Promise<AiResponse> {
  const day = d.now.toISOString().slice(0, 10);
  const consent = await d.store.consent(userId);
  const consented = consent !== null && consent.version >= CONSENT_VERSION && consent.provider === d.provider.id;

  if (route === 'status') {
    const used = await d.store.used(userId, day, 'chat');
    const access = await d.wallet.access(userId, d.now);
    return {
      status: 200,
      body: {
        access,
        enabled: d.enabled,
        consent: consented,
        provider: d.provider.displayName,
        consentVersion: CONSENT_VERSION,
        turnsLeft: Math.max(0, d.limits.dailyTurns - used),
        voice: d.provider.transcribe !== undefined,
      },
    };
  }
  if (route === 'consent') {
    if (body['given'] === true) {
      // «أمان Papo AI لكل الأعمار» (ADR-0024): no age gate; the safety lines lead the system prompt.
      await d.store.setConsent(userId, { version: Number(body['version'] ?? 0), provider: d.provider.id });
    } else {
      await d.store.setConsent(userId, null);
    }
    return { status: 200, body: { ok: true } };
  }
  if (route === 'report') {
    // «مسح الحساب»: every reply can be reported; reports keep the text only.
    await d.store.report(userId, String(body['text'] ?? '').slice(0, 1000), body['wrongCorrection'] === true, d.now);
    return { status: 200, body: { ok: true } };
  }
  if (!d.enabled) return { status: 503, body: { error: 'ai_disabled' } };
  if (!consented) return { status: 403, body: { error: 'needs_consent' } };

  if (route === 'unlock') {
    // «السعر ظاهر وثابت»: the app showed the server's price and the learner confirmed it.
    const r = await d.wallet.unlockDay(userId, d.now);
    return r.ok ? { status: 200, body: { ok: true, gems: r.gems } } : { status: 402, body: { error: r.reason } };
  }
  const access = await d.wallet.access(userId, d.now);
  if (!access.open) return { status: 402, body: { error: 'needs_gems', price: access.price, gems: access.gems } };
  if (access.reason === 'trial') await d.wallet.startTrial(userId, d.now);

  if (route === 'transcribe') {
    if (d.provider.transcribe === undefined) return { status: 501, body: { error: 'voice_not_available' } };
    const audio = Buffer.from(String(body['audio'] ?? ''), 'base64');
    if (audio.length === 0 || audio.length > MAX_AUDIO_BYTES) return { status: 400, body: { error: 'bad_audio' } };
    const gate = await d.store.consume(userId, day, 'voice', d.limits.dailyVoiceTurns, d.limits.globalDailyTurns);
    if (gate !== 'ok') return { status: 429, body: { error: gate } };
    const text = await d.provider.transcribe(audio, 'm4a');
    return { status: 200, body: { text: text.slice(0, MAX_TURN_CHARS) } };
  }
  if (route === 'chat' || route === 'review') {
    const history = cleanHistory(body['history']);
    if (history === null || history.length === 0) return { status: 400, body: { error: 'bad_history' } };
    const gate = await d.store.consume(userId, day, 'chat', d.limits.dailyTurns, d.limits.globalDailyTurns);
    if (gate !== 'ok') return { status: 429, body: { error: gate } };
    const system =
      route === 'chat'
        ? systemPrompt(String(body['scenario'] ?? ''), String(body['level'] ?? 'A1'))
        : systemPrompt('review', 'A1') + '\nNow list the learner\'s 3 most important mistakes from the talk as "corrections" (up to 3).';
    const raw = await d.provider.chat(system, history);
    const reply = parseReply(raw);
    if (route === 'review') {
      return { status: 200, body: { top: parseReviewList(raw) } };
    }
    return { status: 200, body: { de: reply.de, ar: reply.ar, mood: reply.mood, corrections: reply.corrections } };
  }
  return { status: 404, body: { error: 'not_found' } };
}

function parseReviewList(raw: string): ParsedReply['corrections'] {
  const start = raw.indexOf('{');
  const end = raw.lastIndexOf('}');
  try {
    const j = JSON.parse(raw.slice(start, end + 1)) as Record<string, unknown>;
    const list = Array.isArray(j['corrections']) ? j['corrections'] : [];
    return list.slice(0, 3).flatMap((c) => {
      const o = (c ?? {}) as Record<string, unknown>;
      const original = String(o['original'] ?? '');
      const fixed = String(o['fixed'] ?? '');
      return original && fixed ? [{ original, fixed, ruleAr: '', unsure: true }] : [];
    });
  } catch {
    return [];
  }
}

/**
 * Event intake rules. Pure TypeScript, no AWS imports, so the logic moves
 * to any other server unchanged («باك إند قابل للنقل»).
 */

/** Every schema version a supported app may still send («نسخة schema في كل حدث»). */
export const SUPPORTED_SCHEMAS = new Set([1]);

/** «ساعة الموبايل مش مصدقة»: an event's day is trusted only within 72 h of its arrival. */
export const CLOCK_WINDOW_MS = 72 * 60 * 60 * 1000;

/** Events the app may send through /v1/sync («السيرفر بيحسب XP والسلسلة»). */
export type ClientEventType =
  | 'exercise_answered'
  | 'lesson_completed'
  | 'chest_opened'
  | 'shop_purchase_requested'
  | 'assessment_finished'
  | 'story_completed';

/**
 * Events only the server writes, after its own checks: a verified store
 * receipt, a gift or a booking paid from the server balance (ADR-0009,
 * «الجواهر من التعلم أو المتجر», «هدايا اللايف»). The app can never send these.
 */
export type ServerEventType =
  | 'gems_purchased'
  | 'gift_sent'
  | 'class_booked'
  | 'class_cancelled'
  | 'parent_consent_given'
  /** «الميزات بالجواهر مش بالأيام» (ADR-0020): one «يوم كلام», paid or the free first day. */
  | 'ai_day_unlocked'
  /** A month of Plus confirmed by the store: gems and Papo AI every day (ADR-0020). */
  | 'plus_month_granted'
  /** ADR-0038: gems the Papo team adds from the admin dashboard, with a reason; never counted as bought. */
  | 'gems_granted'
  /** ADR-0040: gems the team takes back (a mistaken grant, abuse), with a reason; never below zero. */
  | 'gems_deducted';

export type EventType = ClientEventType | ServerEventType;

export const EVENT_TYPES: ReadonlySet<string> = new Set<ClientEventType>([
  'exercise_answered',
  'lesson_completed',
  'chest_opened',
  'shop_purchase_requested',
  'assessment_finished',
  'story_completed',
]);

export interface IncomingEvent {
  eventId: string;
  seq: number;
  type: string;
  schemaVersion: number;
  createdAt: string;
  payload: Record<string, unknown>;
}

export interface AcceptedEvent extends IncomingEvent {
  type: EventType;
  /** Server receive time, the only clock the streak trusts («ساعة الموبايل مش مصدقة»). */
  receivedAt: string;
  /** The learner's local day, clamped into the trust window. */
  day: string;
}

export type Verdict =
  | { ok: true; event: AcceptedEvent }
  | { ok: false; reason: string };

const UUIDISH = /^[A-Za-z0-9-]{8,64}$/;

export function isoDay(d: Date): string {
  return d.toISOString().slice(0, 10);
}

/** Validates one event. A bad event is rejected alone («dead-letter»). */
export function checkEvent(e: IncomingEvent, now: Date): Verdict {
  if (!UUIDISH.test(e.eventId)) return { ok: false, reason: 'bad_event_id' };
  if (!EVENT_TYPES.has(e.type)) return { ok: false, reason: 'unknown_type' };
  if (!SUPPORTED_SCHEMAS.has(e.schemaVersion)) return { ok: false, reason: 'unsupported_schema' };
  if (!Number.isInteger(e.seq) || e.seq < 0) return { ok: false, reason: 'bad_seq' };
  const created = new Date(e.createdAt);
  if (Number.isNaN(created.getTime())) return { ok: false, reason: 'bad_time' };
  const drift = created.getTime() - now.getTime();
  // Clock pushed into the future or far into the past: keep the event but
  // date it by arrival, so a changed phone clock cannot fake a streak.
  const trusted = Math.abs(drift) <= CLOCK_WINDOW_MS ? created : now;
  const localDate = typeof e.payload['localDate'] === 'string' ? (e.payload['localDate'] as string) : null;
  const day = localDate !== null && trusted === created ? localDate : isoDay(trusted);
  return {
    ok: true,
    event: { ...e, type: e.type as EventType, receivedAt: now.toISOString(), day },
  };
}

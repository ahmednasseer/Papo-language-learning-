/**
 * Live classes («اللايف 6 بالكتير», ADR-0004, ADR-0011) and gifts («هدايا اللايف», ADR-0009).
 * Pure TypeScript («باك إند قابل للنقل»): the ZEGO token is plain crypto, no SDK.
 */
import { createCipheriv, randomBytes, randomInt } from 'node:crypto';
import { serverEvent, transact, type LearnerRepo } from './sync.js';
import { canSpend, LIVE_GIFTS } from './wallet.js';

/** «اللايف 6 بالكتير»: six learners at most, plus the teacher. */
export const MAX_LEARNERS = 6;
export const CLASS_MINUTES = 45;
/** The room opens 10 minutes early and closes 15 minutes late. */
export const OPEN_EARLY_MS = 10 * 60_000;
export const CLOSE_LATE_MS = 15 * 60_000;
/** ADR-0011: short-lived join tokens; the app renews them in the room. */
export const TOKEN_SECONDS = 15 * 60;

export interface LiveClassRecord {
  id: string;
  titleAr: string;
  titleDe: string;
  level: string;
  teacherName: string;
  teacherUserId: string;
  teacherRating: number;
  startsAt: string;
  /** Fixed gem price shown on the class; 0 if the teacher makes it free («الميزات بالجواهر مش بالأيام», ADR-0020). */
  priceGems: number;
  learners: string[];
  /** P10: «حصة جماعية» / «دايرة كلام» / «كورس كامل». Optional on older records. */
  kind?: 'group' | 'talk' | 'course';
  /** One line about the teacher, for the teacher sheet (P10). */
  teacherBio?: string;
  /** How many learners this teacher taught on Papo. */
  teacherStudents?: number;
  /** The teacher may open fewer than six seats; never more («اللايف 6 بالكتير»). */
  seatsMax?: number;
  /** Set when the teacher ends the class; the room closes for everyone. */
  endedAt?: string;
}

export const seatsOf = (c: LiveClassRecord) => Math.min(c.seatsMax ?? MAX_LEARNERS, MAX_LEARNERS);

export interface LiveRepo {
  classes(): Promise<LiveClassRecord[]>;
  get(classId: string): Promise<LiveClassRecord | null>;
  /** Saves [learners] only if the stored list still equals [expected]. */
  saveLearners(classId: string, learners: string[], expected: string[]): Promise<boolean>;
}

export function publicClass(c: LiveClassRecord, userId: string) {
  return {
    id: c.id,
    titleAr: c.titleAr,
    titleDe: c.titleDe,
    level: c.level,
    teacherName: c.teacherName,
    teacherRating: c.teacherRating,
    startsAt: c.startsAt,
    priceGems: c.priceGems,
    seatsTaken: c.learners.length,
    seatsMax: seatsOf(c),
    ended: c.endedAt !== undefined,
    booked: c.learners.includes(userId),
    kind: c.kind ?? 'group',
    teacherBio: c.teacherBio ?? '',
    teacherStudents: c.teacherStudents ?? 0,
  };
}

export type BookResult = { ok: true } | { ok: false; reason: 'not_found' | 'full' | 'already_booked' | 'not_enough_gems' | 'started' | 'busy' };

export async function book(learners: LearnerRepo, live: LiveRepo, userId: string, classId: string, now: Date): Promise<BookResult> {
  const c = await live.get(classId);
  if (c === null) return { ok: false, reason: 'not_found' };
  if (c.learners.includes(userId)) return { ok: false, reason: 'already_booked' };
  if (c.endedAt !== undefined) return { ok: false, reason: 'started' };
  if (c.learners.length >= seatsOf(c)) return { ok: false, reason: 'full' };
  if (Date.parse(c.startsAt) + CLASS_MINUTES * 60_000 < now.getTime()) return { ok: false, reason: 'started' };
  // Seat first (conditional), then gems; the seat is given back if the gems fail.
  const before = [...c.learners];
  const next = [...before, userId];
  if (!(await live.saveLearners(classId, next, before))) return { ok: false, reason: 'busy' };
  const paid = await transact(learners, userId, (s) => {
    if (!canSpend(s, c.priceGems)) return { events: null, result: false };
    const events = c.priceGems === 0 ? null : [serverEvent(`book-${classId}-${now.getTime()}`, 'class_booked', { classId, price: c.priceGems }, now)];
    return { events, result: true };
  });
  if (!paid) {
    await live.saveLearners(classId, before, next);
    return { ok: false, reason: 'not_enough_gems' };
  }
  return { ok: true };
}

/** Cancelling before the class starts gives the gems back in full. */
export async function cancel(learners: LearnerRepo, live: LiveRepo, userId: string, classId: string, now: Date): Promise<boolean> {
  const c = await live.get(classId);
  if (c === null || !c.learners.includes(userId)) return false;
  if (Date.parse(c.startsAt) <= now.getTime()) return false;
  const before = [...c.learners];
  const next = before.filter((u) => u !== userId);
  if (!(await live.saveLearners(classId, next, before))) return false;
  if (c.priceGems > 0) {
    await transact(learners, userId, () => ({
      events: [serverEvent(`cancel-${classId}-${now.getTime()}`, 'class_cancelled', { classId, refund: c.priceGems }, now)],
      result: undefined,
    }));
  }
  return true;
}

export function canJoin(c: LiveClassRecord, userId: string, now: Date): boolean {
  if (c.endedAt !== undefined) return false;
  const start = Date.parse(c.startsAt);
  const open = now.getTime() >= start - OPEN_EARLY_MS && now.getTime() <= start + CLASS_MINUTES * 60_000 + CLOSE_LATE_MS;
  return open && (c.learners.includes(userId) || c.teacherUserId === userId);
}

export type GiftResult = { ok: true; gems: number } | { ok: false; reason: 'unknown_gift' | 'not_in_class' | 'not_enough_gems' };

/**
 * «هدايا اللايف»: a fixed-price gift to the teacher of a class the learner is in.
 * Only a `gift_sent` event is recorded. How the value reaches the teacher
 * is an open owner and lawyer decision (ADR-0009 ⚖️).
 */
export async function sendGift(
  learners: LearnerRepo,
  live: LiveRepo,
  userId: string,
  classId: string,
  giftId: string,
  requestId: string,
  now: Date,
): Promise<GiftResult> {
  const gift = LIVE_GIFTS.find((g) => g.id === giftId);
  if (gift === undefined) return { ok: false, reason: 'unknown_gift' };
  const c = await live.get(classId);
  if (c === null || !c.learners.includes(userId)) return { ok: false, reason: 'not_in_class' };
  return transact(learners, userId, (s) => {
    if (!canSpend(s, gift.price)) return { events: null, result: { ok: false, reason: 'not_enough_gems' } as GiftResult };
    const ev = serverEvent(`gift-${requestId}`, 'gift_sent', { classId, giftId, price: gift.price, teacherUserId: c.teacherUserId }, now);
    return { events: [ev], result: { ok: true, gems: s.gems - gift.price } as GiftResult };
  });
}

/**
 * ZEGO token04 (ZEGO's server assistant format): "04" + base64 of
 * expire(int64 BE) | ivLen(uint16 BE) | iv | cipherLen(uint16 BE) | cipher,
 * where cipher = AES-CBC(PKCS7) of the JSON claims with the 32-character
 * ServerSecret as key. ⚠️ Check one token against ZEGO's official
 * generator (github.com/ZEGOCLOUD/zego_server_assistant) before launch.
 */
export function zegoToken04(
  appId: number,
  userId: string,
  serverSecret: string,
  effectiveSeconds: number,
  now: Date,
  payload = '',
  rnd: { nonce?: number; iv?: Buffer } = {},
): string {
  if (serverSecret.length !== 32) throw new Error('ZEGO server secret must be 32 characters');
  const ctime = Math.floor(now.getTime() / 1000);
  const expire = ctime + effectiveSeconds;
  const claims = JSON.stringify({
    app_id: appId,
    user_id: userId,
    nonce: rnd.nonce ?? randomInt(-2147483648, 2147483647),
    ctime,
    expire,
    payload,
  });
  const iv = rnd.iv ?? randomBytes(16);
  const cipher = createCipheriv('aes-256-cbc', Buffer.from(serverSecret, 'utf8'), iv);
  const encrypted = Buffer.concat([cipher.update(claims, 'utf8'), cipher.final()]);
  const head = Buffer.alloc(8);
  head.writeBigInt64BE(BigInt(expire));
  const ivLen = Buffer.alloc(2);
  ivLen.writeUInt16BE(iv.length);
  const encLen = Buffer.alloc(2);
  encLen.writeUInt16BE(encrypted.length);
  return '04' + Buffer.concat([head, ivLen, iv, encLen, encrypted]).toString('base64');
}

export interface JoinTicket {
  appId: number;
  roomId: string;
  userId: string;
  userName: string;
  token: string;
  teacherUserId: string;
  isTeacher: boolean;
  expiresIn: number;
  maxMembers: number;
  /** The room header (P11): title, level and the seats the teacher opened. */
  titleAr: string;
  level: string;
  seatsMax: number;
}

/** The user name in the room is an alias, never the real name («أقل بيانات شخصية»). */
export function joinTicket(c: LiveClassRecord, userId: string, appId: number, secret: string, now: Date): JoinTicket | null {
  if (!canJoin(c, userId, now)) return null;
  const isTeacher = c.teacherUserId === userId;
  const seat = isTeacher ? 0 : c.learners.indexOf(userId) + 1;
  return {
    appId,
    roomId: `class_${c.id}`,
    userId,
    userName: isTeacher ? c.teacherName : `learner-${seat}`,
    token: zegoToken04(appId, userId, secret, TOKEN_SECONDS, now),
    teacherUserId: c.teacherUserId,
    isTeacher,
    expiresIn: TOKEN_SECONDS,
    maxMembers: seatsOf(c) + 1,
    titleAr: c.titleAr,
    level: c.level,
    seatsMax: seatsOf(c),
  };
}

/**
 * The teacher and admin journeys («مفيش مسار مقطوع», ADR-0034, ADR-0035):
 * a teacher applies, a person on the Papo team approves or rejects, and an
 * approved teacher makes classes, enters the room and ends the class.
 * Pure TypeScript («باك إند قابل للنقل»).
 */
import { randomUUID } from 'node:crypto';
import { MAX_LEARNERS, publicClass, type LiveClassRecord, type LiveRepo } from './live.js';

export type ApplicationStatus = 'pending' | 'approved' | 'rejected';

export interface TeacherApplication {
  userId: string;
  name: string;
  levels: string;
  kinds: string;
  certificate: string;
  status: ApplicationStatus;
  appliedAt: string;
  decidedAt?: string;
  /** Who decided; kept for the audit trail, never shown to the teacher. */
  decidedBy?: string;
  /** A short reason, shown to the teacher on a rejection. */
  note?: string;
}

export interface TeacherRepo {
  application(userId: string): Promise<TeacherApplication | null>;
  saveApplication(a: TeacherApplication): Promise<void>;
  applications(): Promise<TeacherApplication[]>;
  /** «مسح الحساب»: the name and certificate go with the account. */
  deleteApplication(userId: string): Promise<void>;
}

/** What a teacher may make; classes are created only by approved teachers. */
export interface ClassRepo extends LiveRepo {
  create(c: LiveClassRecord): Promise<void>;
  /** Marks the class ended; returns false if it was already ended. */
  end(classId: string, at: string): Promise<boolean>;
}

const FIELD_MAX = 300;
const clean = (v: unknown, max = FIELD_MAX) => String(v ?? '').trim().slice(0, max);

export type ApplyResult = { ok: true; status: ApplicationStatus } | { ok: false; reason: 'missing_fields' | 'already_approved' };

/**
 * P13: apply in 3 steps. A pending or rejected application can be sent
 * again (it goes back to pending); an approved teacher cannot re-apply.
 */
export async function apply(repo: TeacherRepo, userId: string, form: Record<string, unknown>, now: Date): Promise<ApplyResult> {
  const name = clean(form['name'], 80);
  const certificate = clean(form['certificate']);
  if (name.length === 0 || certificate.length === 0) return { ok: false, reason: 'missing_fields' };
  const old = await repo.application(userId);
  if (old?.status === 'approved') return { ok: false, reason: 'already_approved' };
  await repo.saveApplication({
    userId,
    name,
    levels: clean(form['levels'], 20),
    kinds: clean(form['kinds'], 40),
    certificate,
    status: 'pending',
    appliedAt: now.toISOString(),
  });
  return { ok: true, status: 'pending' };
}

/** What the teacher screen needs: where the application stands and the teacher's own classes. */
export async function teacherStatus(repo: TeacherRepo, live: LiveRepo, userId: string, now: Date) {
  const a = await repo.application(userId);
  const status = a?.status ?? 'none';
  const classes =
    status === 'approved'
      ? (await live.classes())
          .filter((c) => c.teacherUserId === userId && Date.parse(c.startsAt) + 60 * 60_000 > now.getTime() && c.endedAt === undefined)
          .sort((x, y) => x.startsAt.localeCompare(y.startsAt))
          .map((c) => publicClass(c, userId))
      : [];
  return { status, name: a?.name ?? '', note: status === 'rejected' ? (a?.note ?? '') : '', classes };
}

/**
 * Admin gate: a Firebase custom claim `admin` set from the Firebase console
 * or Admin SDK, or a user id in the ADMIN_UIDS allow-list. API Gateway
 * passes JWT claims as strings, so `"true"` counts too.
 */
export function isAdmin(claims: Record<string, unknown> | undefined, userId: string, allowList: readonly string[]): boolean {
  const c = claims?.['admin'];
  return c === true || c === 'true' || allowList.includes(userId);
}

/** The admin list: pending first, oldest first, so nobody waits longest. */
export async function listApplications(repo: TeacherRepo) {
  const all = await repo.applications();
  const rank: Record<ApplicationStatus, number> = { pending: 0, rejected: 1, approved: 2 };
  return all
    .sort((a, b) => rank[a.status] - rank[b.status] || a.appliedAt.localeCompare(b.appliedAt))
    .map((a) => ({ userId: a.userId, name: a.name, levels: a.levels, kinds: a.kinds, certificate: a.certificate, status: a.status, appliedAt: a.appliedAt }));
}

export type DecideResult = { ok: true; status: ApplicationStatus } | { ok: false; reason: 'not_found' | 'not_pending' | 'self' };

export async function decide(
  repo: TeacherRepo,
  adminId: string,
  applicantId: string,
  approve: boolean,
  note: unknown,
  now: Date,
): Promise<DecideResult> {
  if (adminId === applicantId) return { ok: false, reason: 'self' };
  const a = await repo.application(applicantId);
  if (a === null) return { ok: false, reason: 'not_found' };
  if (a.status !== 'pending') return { ok: false, reason: 'not_pending' };
  const status: ApplicationStatus = approve ? 'approved' : 'rejected';
  await repo.saveApplication({ ...a, status, decidedAt: now.toISOString(), decidedBy: adminId, note: clean(note, 200) });
  return { ok: true, status };
}

/** «السعر ظاهر وثابت»: a teacher picks from fixed prices; 0 keeps free classes alive (ADR-0004). */
export const CLASS_PRICES: readonly number[] = [0, 50, 100, 150, 200];
export const LEVELS: readonly string[] = ['A1', 'A2', 'B1', 'B2'];
/** A class is made at least 15 minutes ahead and at most 60 days ahead. */
export const MIN_LEAD_MS = 15 * 60_000;
export const MAX_LEAD_MS = 60 * 24 * 60 * 60_000;

export type CreateResult =
  | { ok: true; class: ReturnType<typeof publicClass> }
  | { ok: false; reason: 'not_teacher' | 'bad_title' | 'bad_level' | 'bad_time' | 'bad_seats' | 'bad_price' | 'overlap' };

export async function createClass(
  teachers: TeacherRepo,
  live: ClassRepo,
  userId: string,
  input: Record<string, unknown>,
  now: Date,
  newId: () => string = () => randomUUID().replaceAll('-', '').slice(0, 20),
): Promise<CreateResult> {
  const a = await teachers.application(userId);
  if (a?.status !== 'approved') return { ok: false, reason: 'not_teacher' };
  const titleAr = clean(input['titleAr'], 80);
  if (titleAr.length < 3) return { ok: false, reason: 'bad_title' };
  const level = clean(input['level'], 4);
  if (!LEVELS.includes(level)) return { ok: false, reason: 'bad_level' };
  const startsMs = Date.parse(String(input['startsAt'] ?? ''));
  if (Number.isNaN(startsMs) || startsMs < now.getTime() + MIN_LEAD_MS || startsMs > now.getTime() + MAX_LEAD_MS) {
    return { ok: false, reason: 'bad_time' };
  }
  const seats = Number(input['seatsMax']);
  // «اللايف 6 بالكتير»: never more than six learners.
  if (!Number.isInteger(seats) || seats < 1 || seats > MAX_LEARNERS) return { ok: false, reason: 'bad_seats' };
  const price = Number(input['priceGems']);
  if (!CLASS_PRICES.includes(price)) return { ok: false, reason: 'bad_price' };
  const kind = input['kind'] === 'talk' || input['kind'] === 'course' ? input['kind'] : 'group';
  // One class at a time: no two of the teacher's classes within 45 minutes of each other.
  const mine = (await live.classes()).filter((c) => c.teacherUserId === userId && c.endedAt === undefined);
  if (mine.some((c) => Math.abs(Date.parse(c.startsAt) - startsMs) < 45 * 60_000)) return { ok: false, reason: 'overlap' };
  const record: LiveClassRecord = {
    id: newId(),
    titleAr,
    titleDe: clean(input['titleDe'], 80),
    level,
    teacherName: a.name,
    teacherUserId: userId,
    teacherRating: 0,
    startsAt: new Date(startsMs).toISOString(),
    priceGems: price,
    learners: [],
    seatsMax: seats,
    kind,
  };
  await live.create(record);
  return { ok: true, class: publicClass(record, userId) };
}

export type EndResult = { ok: true } | { ok: false; reason: 'not_found' | 'not_teacher' | 'already_ended' };

/** Only the class's own teacher ends it; after that nobody gets a room ticket. */
export async function endClass(live: ClassRepo, userId: string, classId: string, now: Date): Promise<EndResult> {
  const c = await live.get(classId);
  if (c === null) return { ok: false, reason: 'not_found' };
  if (c.teacherUserId !== userId) return { ok: false, reason: 'not_teacher' };
  if (c.endedAt !== undefined) return { ok: false, reason: 'already_ended' };
  return (await live.end(classId, now.toISOString())) ? { ok: true } : { ok: false, reason: 'already_ended' };
}

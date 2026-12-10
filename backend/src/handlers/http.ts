/**
 * Thin Lambda adapters. The only files that know about API Gateway; all
 * rules live in src/domain («باك إند قابل للنقل»).
 */
import type { APIGatewayProxyEventV2WithJWTAuthorizer, APIGatewayProxyResultV2 } from 'aws-lambda';
import { sync, type SyncRequest } from '../domain/sync.js';
import { DynamoAiStore, DynamoLearnerRepo, DynamoLiveRepo, DynamoTeacherRepo } from '../repo/dynamo.js';
import { DEFAULT_LIMITS, handleAi, type AiProvider } from '../domain/ai.js';
import { BedrockProvider, OpenAiCompatibleProvider } from '../adapters/ai_providers.js';
import { secret } from '../adapters/secrets.js';
import { gemStatus, giveParentConsent, verifyAndCredit, type Platform } from '../domain/purchases.js';
import { AppStoreVerifier, PlayVerifier, StoreVerifier } from '../adapters/store_verifiers.js';
import { book, cancel, joinTicket, publicClass, sendGift } from '../domain/live.js';
import { LIVE_GIFTS } from '../domain/wallet.js';
import { grantPlusMonth, LearnerAiWallet } from '../domain/feature_access.js';
import { apply, createClass, decide, endClass, isAdmin, listApplications, teacherStatus } from '../domain/teaching.js';

const env = (k: string, d = '') => process.env[k] ?? d;
const TABLE = env('TABLE_NAME');
const ENV_NAME = env('PAPO_ENV', 'dev');
const MIN_BUILD = Number(env('MIN_SUPPORTED_BUILD', '1'));
const AI_ENABLED = env('AI_ENABLED') === 'true';

const repo = new DynamoLearnerRepo(TABLE);
const aiStore = new DynamoAiStore(TABLE);
const liveRepo = new DynamoLiveRepo(TABLE);
const teacherRepo = new DynamoTeacherRepo(TABLE);
/** ADR-0035: admins by Firebase custom claim `admin`, or this comma-separated allow-list. */
const ADMIN_UIDS = env('ADMIN_UIDS').split(',').map((s) => s.trim()).filter(Boolean);
const aiWallet = new LearnerAiWallet(repo);
const ssm = (name: string) => () => secret(`/papo/${ENV_NAME}/${name}`);

type Event = APIGatewayProxyEventV2WithJWTAuthorizer;

function json(status: number, body: unknown): APIGatewayProxyResultV2 {
  return { statusCode: status, headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) };
}

/** «user ID من التوكن»: the user id comes from the verified Firebase token only. */
function userId(e: Event): string | null {
  const sub = e.requestContext.authorizer?.jwt?.claims?.['sub'];
  return typeof sub === 'string' && sub.length > 0 ? sub : null;
}

function body<T>(e: Event): T | null {
  try {
    const raw = e.isBase64Encoded ? Buffer.from(e.body ?? '', 'base64').toString() : (e.body ?? '');
    return JSON.parse(raw === '' ? '{}' : raw) as T;
  } catch {
    return null;
  }
}

const lastSegment = (e: Event) => e.rawPath.split('/').filter(Boolean).pop() ?? '';
const ID = /^[A-Za-z0-9_-]{1,64}$/;

/** POST /v1/sync */
export async function syncHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  const req = body<SyncRequest>(e);
  if (req === null || !Array.isArray(req.events)) return json(400, { error: 'bad_request' });
  return json(200, await sync(repo, uid, req, new Date(), MIN_BUILD));
}

/** DELETE /v1/me — «مسح الحساب». Processors (AI, speech) keep nothing («الصوت من غير بصمة»). */
export async function deleteMeHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  await repo.deleteAll(uid);
  await teacherRepo.deleteApplication(uid);
  return { statusCode: 204 };
}

let provider: AiProvider | null = null;
function aiProvider(): AiProvider {
  if (provider !== null) return provider;
  provider =
    env('AI_PROVIDER', 'bedrock') === 'groq'
      ? new OpenAiCompatibleProvider(
          { id: 'groq', displayName: 'Groq, Inc.', baseUrl: 'https://api.groq.com/openai/v1', chatModel: env('AI_MODEL', 'llama-3.1-8b-instant'), sttModel: 'whisper-large-v3-turbo' },
          ssm('ai/groq-key'),
        )
      : new BedrockProvider(env('AI_MODEL', 'eu.amazon.nova-micro-v1:0'));
  return provider;
}

/** /v1/ai/* — a «يوم كلام» with gems, the first day free, Plus every day (ADR-0020), inside the daily budget (ADR-0010). */
export async function aiHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  const req = body<Record<string, unknown>>(e);
  if (req === null) return json(400, { error: 'bad_request' });
  try {
    const r = await handleAi(lastSegment(e), uid, req, {
      provider: aiProvider(),
      store: aiStore,
      wallet: aiWallet,
      enabled: AI_ENABLED,
      now: new Date(),
      limits: {
        dailyTurns: Number(env('AI_DAILY_TURNS', String(DEFAULT_LIMITS.dailyTurns))),
        dailyVoiceTurns: Number(env('AI_DAILY_VOICE', String(DEFAULT_LIMITS.dailyVoiceTurns))),
        globalDailyTurns: Number(env('AI_GLOBAL_DAILY_TURNS', String(DEFAULT_LIMITS.globalDailyTurns))),
      },
    });
    return json(r.status, r.body);
  } catch (err) {
    // The message text never reaches the log: it is the learner's («الصوت من غير بصمة»).
    console.warn(JSON.stringify({ msg: 'ai provider failed', failure: (err as Error).name }));
    return json(502, { error: 'provider_failed' });
  }
}

/** GET /v1/packs — where the content manifest lives («باقات المحتوى بـ hash», ADR-0012). */
export async function packsHandler(): Promise<APIGatewayProxyResultV2> {
  const cdn = env('CDN_URL');
  return json(200, { cdn, manifest: `${cdn}/content/manifest.json` });
}

const verifier = new StoreVerifier(
  new PlayVerifier(env('ANDROID_PACKAGE', 'app.papo'), ssm('play/service-account')),
  new AppStoreVerifier(ssm('appstore/key'), ENV_NAME !== 'prod'),
);

/** /v1/purchases/{status|verify|parent-consent} — ADR-0009. */
export async function purchasesHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  const req = body<Record<string, unknown>>(e);
  if (req === null) return json(400, { error: 'bad_request' });
  const adult = req['adult'] === true;
  const now = new Date();
  switch (lastSegment(e)) {
    case 'status':
      return json(200, await gemStatus(repo, uid, adult, now));
    case 'parent-consent':
      await giveParentConsent(repo, uid, now);
      return json(200, await gemStatus(repo, uid, adult, now));
    case 'verify': {
      const platform = req['platform'] === 'ios' ? 'ios' : ('android' as Platform);
      const productId = String(req['productId'] ?? '');
      const token = String(req['token'] ?? '');
      if (token.length === 0 || token.length > 4096) return json(400, { error: 'bad_token' });
      try {
        return json(200, await verifyAndCredit(repo, verifier, uid, { platform, productId, token }, adult, now));
      } catch (err) {
        console.warn(JSON.stringify({ msg: 'receipt check failed', failure: (err as Error).name }));
        return json(502, { error: 'store_unreachable' });
      }
    }
    case 'plus': {
      // A month of Plus, confirmed by the store: gems and Papo AI every day (ADR-0020).
      const platform = req['platform'] === 'ios' ? 'ios' : ('android' as Platform);
      const productId = String(req['productId'] ?? '');
      const token = String(req['token'] ?? '');
      if (token.length === 0 || token.length > 4096) return json(400, { error: 'bad_token' });
      try {
        return json(200, await grantPlusMonth(repo, { verify: (p) => verifier.verifySub(p) }, uid, { platform, productId, token }, now));
      } catch (err) {
        console.warn(JSON.stringify({ msg: 'subscription check failed', failure: (err as Error).name }));
        return json(502, { error: 'store_unreachable' });
      }
    }
    default:
      return json(404, { error: 'not_found' });
  }
}

/** /v1/live/* — classes, booking, gifts and the ZEGO join token (ADR-0011). */
export async function liveHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  const req = body<Record<string, unknown>>(e);
  if (req === null) return json(400, { error: 'bad_request' });
  const now = new Date();
  const classId = String(req['classId'] ?? '');
  const route = lastSegment(e);
  if (['book', 'cancel', 'token', 'gift', 'report', 'end-class'].includes(route) && !ID.test(classId)) return json(400, { error: 'bad_class' });
  switch (route) {
    case 'classes': {
      const all = await liveRepo.classes();
      const upcoming = all.filter((c) => Date.parse(c.startsAt) + 60 * 60_000 > now.getTime());
      upcoming.sort((a, b) => a.startsAt.localeCompare(b.startsAt));
      return json(200, { classes: upcoming.map((c) => publicClass(c, uid)), gifts: LIVE_GIFTS });
    }
    case 'book': {
      const r = await book(repo, liveRepo, uid, classId, now);
      return json(r.ok ? 200 : 409, r);
    }
    case 'cancel':
      return json(200, { ok: await cancel(repo, liveRepo, uid, classId, now) });
    case 'token': {
      const c = await liveRepo.get(classId);
      if (c === null) return json(404, { error: 'not_found' });
      const appId = Number(await ssm('zego/app-id')());
      const t = joinTicket(c, uid, appId, await ssm('zego/server-secret')(), now);
      return t === null ? json(403, { error: 'not_booked_or_closed' }) : json(200, t);
    }
    case 'gift': {
      const requestId = String(req['requestId'] ?? '');
      if (!ID.test(requestId)) return json(400, { error: 'bad_request_id' });
      const r = await sendGift(repo, liveRepo, uid, classId, String(req['giftId'] ?? ''), requestId, now);
      return json(r.ok ? 200 : 409, r);
    }
    case 'report':
      await liveRepo.report(uid, classId, String(req['reason'] ?? ''), now);
      return json(200, { ok: true });
    case 'apply': {
      const r = await apply(teacherRepo, uid, req, now);
      return json(r.ok ? 200 : 409, r);
    }
    case 'teacher-status':
      return json(200, await teacherStatus(teacherRepo, liveRepo, uid, now));
    case 'create-class': {
      const r = await createClass(teacherRepo, liveRepo, uid, req, now);
      return json(r.ok ? 200 : r.reason === 'not_teacher' ? 403 : 409, r);
    }
    case 'end-class': {
      const r = await endClass(liveRepo, uid, classId, now);
      return json(r.ok ? 200 : r.reason === 'not_teacher' ? 403 : 409, r);
    }
    case 'notes':
      return json(200, { notes: [] });
    default:
      return json(404, { error: 'not_found' });
  }
}

/** /v1/admin/* — teacher applications, for the Papo team only (ADR-0035). */
export async function adminHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const uid = userId(e);
  if (uid === null) return json(401, { error: 'unauthenticated' });
  if (!isAdmin(e.requestContext.authorizer?.jwt?.claims, uid, ADMIN_UIDS)) return json(403, { error: 'not_admin' });
  const req = body<Record<string, unknown>>(e);
  if (req === null) return json(400, { error: 'bad_request' });
  switch (lastSegment(e)) {
    case 'me':
      // The app asks once to decide whether to show the admin door.
      return json(200, { admin: true });
    case 'applications':
      return json(200, { applications: await listApplications(teacherRepo) });
    case 'decide': {
      const applicant = String(req['userId'] ?? '');
      if (applicant.length === 0 || applicant.length > 128) return json(400, { error: 'bad_user' });
      const r = await decide(teacherRepo, uid, applicant, req['approve'] === true, req['note'], new Date());
      console.info(JSON.stringify({ msg: 'teacher decision', admin: uid.slice(0, 8), ok: r.ok, status: r.ok ? r.status : r.reason }));
      return json(r.ok ? 200 : 409, r);
    }
    default:
      return json(404, { error: 'not_found' });
  }
}

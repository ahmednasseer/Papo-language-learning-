/**
 * The admin dashboard's own API (ADR-0038, ADR-0040), apart from the app's
 * API: its login is the dashboard's Cognito pool, never the app's Firebase
 * sign-in. API Gateway checks the Cognito token before any /admin route runs.
 */
import type { APIGatewayProxyEventV2, APIGatewayProxyEventV2WithJWTAuthorizer, APIGatewayProxyResultV2 } from 'aws-lambda';
import { DynamoAdminReader, DynamoLearnerRepo, DynamoLiveRepo, DynamoTeacherRepo } from '../repo/dynamo.js';
import { decide, listApplications } from '../domain/teaching.js';
import { deductGems, grantGems, USER_ID } from '../domain/admin.js';
import { isoDay, learnerRow, learnerRows, overview, type RawItem } from '../domain/admin_stats.js';
import { listContent, readPack, savePack } from '../domain/content.js';
import { S3ContentStore } from '../adapters/s3_content.js';
import { ADMIN_ASSETS } from './admin_web.gen.js';

const env = (k: string, d = '') => process.env[k] ?? d;
const TABLE = env('TABLE_NAME');
const repo = new DynamoLearnerRepo(TABLE);
const teacherRepo = new DynamoTeacherRepo(TABLE);
const liveRepo = new DynamoLiveRepo(TABLE);
const reader = new DynamoAdminReader(TABLE);
const content = new S3ContentStore(env('PACKS_BUCKET'));

type Event = APIGatewayProxyEventV2WithJWTAuthorizer;

function json(status: number, body: unknown): APIGatewayProxyResultV2 {
  return { statusCode: status, headers: { 'content-type': 'application/json', 'cache-control': 'no-store' }, body: JSON.stringify(body) };
}

function body(e: Event): Record<string, unknown> | null {
  try {
    const raw = e.isBase64Encoded ? Buffer.from(e.body ?? '', 'base64').toString() : (e.body ?? '');
    const v: unknown = JSON.parse(raw === '' ? '{}' : raw);
    return typeof v === 'object' && v !== null ? (v as Record<string, unknown>) : null;
  } catch {
    return null;
  }
}

/** Who did it, for the log: the Cognito username, never a password or token. */
function adminOf(e: Event): string | null {
  const c = e.requestContext.authorizer?.jwt?.claims;
  const name = c?.['cognito:username'] ?? c?.['sub'];
  return typeof name === 'string' && name.length > 0 ? name : null;
}

const audit = (admin: string, action: string, detail: Record<string, unknown>) =>
  console.info(JSON.stringify({ msg: 'admin action', admin, action, ...detail }));

const scan = async () => (await reader.scanAll()) as RawItem[];

/** POST /admin/* */
export async function adminApiHandler(e: Event): Promise<APIGatewayProxyResultV2> {
  const admin = adminOf(e);
  if (admin === null) return json(401, { error: 'unauthenticated' });
  const req = body(e);
  if (req === null) return json(400, { error: 'bad_request' });
  const now = new Date();
  switch (e.rawPath.split('/').filter(Boolean).pop()) {
    case 'me':
      return json(200, { admin });
    case 'overview': {
      const items = await scan();
      const apps = await listApplications(teacherRepo);
      return json(200, { ...overview(items, now), pendingTeachers: apps.filter((a) => a.status === 'pending').slice(0, 5) });
    }
    case 'learners':
      return json(200, { learners: learnerRows(await scan(), isoDay(now)) });
    case 'learner': {
      const id = String(req['userId'] ?? '');
      if (!USER_ID.test(id)) return json(400, { error: 'bad_user' });
      const stored = await repo.state(id);
      if (stored === null) return json(404, { error: 'not_found' });
      return json(200, { learner: learnerRow(id, stored.state, isoDay(now)), events: await reader.events(id) });
    }
    case 'grant-gems':
    case 'deduct-gems': {
      const route = e.rawPath.endsWith('grant-gems') ? 'grant' : 'deduct';
      const input = { userId: req['userId'], amount: req['amount'], reason: req['reason'], requestId: req['requestId'] };
      const r = route === 'grant' ? await grantGems(repo, admin, input, now) : await deductGems(repo, admin, input, now);
      audit(admin, `${route}_gems`, { user: String(req['userId'] ?? '').slice(0, 8), amount: req['amount'], ok: r.ok });
      return json(r.ok ? 200 : 409, r);
    }
    case 'applications':
      return json(200, { applications: await listApplications(teacherRepo) });
    case 'decide': {
      const applicant = String(req['userId'] ?? '');
      if (!USER_ID.test(applicant)) return json(400, { error: 'bad_user' });
      const r = await decide(teacherRepo, `admin:${admin}`, applicant, req['approve'] === true, req['note'], now);
      audit(admin, 'teacher_decision', { user: applicant.slice(0, 8), ok: r.ok, status: r.ok ? r.status : r.reason });
      return json(r.ok ? 200 : 409, r);
    }
    case 'classes': {
      const all = await liveRepo.classes();
      return json(200, { classes: all.sort((a, b) => b.startsAt.localeCompare(a.startsAt)) });
    }
    case 'reports':
      return json(200, { reports: await reader.reports() });
    case 'content-list':
      return json(200, await listContent(content));
    case 'content-read': {
      const r = await readPack(content, String(req['path'] ?? ''));
      return json(r.ok ? 200 : 404, r);
    }
    case 'content-save': {
      const r = await savePack(content, String(req['path'] ?? ''), String(req['text'] ?? ''), Number(req['baseVersion']), now);
      audit(admin, 'content_save', { path: String(req['path'] ?? '').slice(0, 60), ok: r.ok, reason: r.ok ? undefined : r.reason });
      return json(r.ok ? 200 : 409, r);
    }
    default:
      return json(404, { error: 'not_found' });
  }
}

const CSP = (region: string) =>
  [
    "default-src 'none'",
    "script-src 'self'",
    "style-src 'self'",
    "font-src 'self'",
    "img-src 'self' data:",
    `connect-src 'self' https://cognito-idp.${region}.amazonaws.com`,
    "frame-ancestors 'none'",
    "base-uri 'none'",
    "form-action 'none'",
  ].join('; ');

/** GET / and the page's own files. Nothing here is secret: the login client id is public by design. */
export async function adminPageHandler(e: APIGatewayProxyEventV2): Promise<APIGatewayProxyResultV2> {
  const path = e.rawPath === '/' || e.rawPath === '' ? '/index.html' : e.rawPath;
  const asset = ADMIN_ASSETS[path];
  if (asset === undefined) return { statusCode: 404, headers: { 'content-type': 'text/plain' }, body: 'not found' };
  const region = env('COGNITO_REGION');
  const headers: Record<string, string> = {
    'content-type': asset.type,
    'x-content-type-options': 'nosniff',
    'referrer-policy': 'no-referrer',
    'cache-control': path === '/index.html' || path === '/config.js' ? 'no-store' : 'public, max-age=300',
  };
  if (path === '/index.html') headers['content-security-policy'] = CSP(region);
  if (path === '/config.js') {
    // The page reads its login settings from here, so no inline script is needed.
    return { statusCode: 200, headers, body: `window.PAPO_ADMIN_CONFIG=${JSON.stringify({ region, clientId: env('COGNITO_CLIENT_ID') })};` };
  }
  return asset.binary ? { statusCode: 200, headers, body: asset.body, isBase64Encoded: true } : { statusCode: 200, headers, body: asset.body };
}

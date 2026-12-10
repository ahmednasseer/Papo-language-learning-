/**
 * The curriculum as the admin dashboard edits it (ADR-0038, «التعديل من السيرفر مش بنسخة»).
 * Same layout as tools/content/publish_content.py: each file once under
 * content/files/<sha256><ext>, then content/manifest.json last
 * («باقات المحتوى بـ hash»), so the app never sees a version whose files are missing.
 */
import { createHash } from 'node:crypto';

export interface ContentStore {
  getText(key: string): Promise<string | null>;
  put(key: string, body: string, contentType: string, cacheControl: string): Promise<void>;
}

export interface ManifestFile {
  path: string;
  sha256: string;
  bytes: number;
  kind: string;
}

export interface Manifest {
  schema: number;
  version: number;
  files: ManifestFile[];
}

export const MANIFEST_KEY = 'content/manifest.json';
const PACK_PATH = /^packs\/[a-z0-9_]{1,40}\.json$/;
export const MAX_PACK_BYTES = 2_000_000;
const IMMUTABLE = 'public, max-age=31536000, immutable';

export const fileKey = (f: Pick<ManifestFile, 'sha256' | 'path'>) => `content/files/${f.sha256}${f.path.slice(f.path.lastIndexOf('.'))}`;

export function packKind(path: string): string {
  const stem = path.slice('packs/'.length, -'.json'.length);
  if (stem.startsWith('stories')) return 'stories';
  if (stem.startsWith('assessment')) return 'assessment';
  return 'pack';
}

export async function manifest(store: ContentStore): Promise<Manifest> {
  const raw = await store.getText(MANIFEST_KEY);
  return raw === null ? { schema: 1, version: 0, files: [] } : (JSON.parse(raw) as Manifest);
}

export async function listContent(store: ContentStore) {
  const m = await manifest(store);
  return { version: m.version, files: m.files.map(({ path, kind, bytes }) => ({ path, kind, bytes })) };
}

export type ReadResult = { ok: true; version: number; text: string } | { ok: false; reason: 'bad_path' | 'not_found' };

export async function readPack(store: ContentStore, path: string): Promise<ReadResult> {
  if (!PACK_PATH.test(path)) return { ok: false, reason: 'bad_path' };
  const m = await manifest(store);
  const f = m.files.find((x) => x.path === path);
  if (f === undefined) return { ok: false, reason: 'not_found' };
  const text = await store.getText(fileKey(f));
  return text === null ? { ok: false, reason: 'not_found' } : { ok: true, version: m.version, text };
}

export type SaveResult =
  | { ok: true; version: number }
  | { ok: false; reason: 'bad_path' | 'bad_json' | 'too_big' | 'stale_version'; missingImages?: string[] }
  | { ok: false; reason: 'missing_images'; missingImages: string[] };

/** Saves one pack and publishes a new manifest version. `baseVersion` stops two editors overwriting each other. */
export async function savePack(store: ContentStore, path: string, text: string, baseVersion: number, now: Date): Promise<SaveResult> {
  if (!PACK_PATH.test(path)) return { ok: false, reason: 'bad_path' };
  if (Buffer.byteLength(text, 'utf8') > MAX_PACK_BYTES) return { ok: false, reason: 'too_big' };
  try {
    JSON.parse(text);
  } catch {
    return { ok: false, reason: 'bad_json' };
  }
  const m = await manifest(store);
  if (m.version !== baseVersion) return { ok: false, reason: 'stale_version' };
  // Same check as publish_content.py: every image a lesson names must be published.
  const have = new Set(m.files.map((f) => f.path));
  const missing = [...new Set(text.split('"images/').slice(1).map((p) => 'images/' + p.split('"', 1)[0]))].filter((p) => !have.has(p));
  if (missing.length > 0) return { ok: false, reason: 'missing_images', missingImages: missing };

  const entry: ManifestFile = {
    path,
    sha256: createHash('sha256').update(text, 'utf8').digest('hex'),
    bytes: Buffer.byteLength(text, 'utf8'),
    kind: packKind(path),
  };
  await store.put(fileKey(entry), text, 'application/json', IMMUTABLE);
  const version = Math.max(Math.floor(now.getTime() / 1000), m.version + 1);
  const files = m.files.some((f) => f.path === path) ? m.files.map((f) => (f.path === path ? entry : f)) : [...m.files, entry];
  const next: Manifest = { schema: 1, version, files };
  // The manifest goes last («باقات المحتوى بـ hash»).
  await store.put(MANIFEST_KEY, JSON.stringify(next, null, 1), 'application/json', 'public, max-age=60');
  return { ok: true, version };
}

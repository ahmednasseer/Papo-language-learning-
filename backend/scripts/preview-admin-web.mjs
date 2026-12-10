// Local preview of the admin dashboard with sample data (admin-web/preview/demo.js), same CSP as
// AWS, for screenshots before «مراجعة سينيور قبل أي صفحة». Never deployed.
import { createServer } from 'node:http';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';

const here = dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT ?? 4173);
const CSP = "default-src 'none'; script-src 'self'; style-src 'self'; font-src 'self'; img-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'";

createServer(async (req, res) => {
  execFileSync(process.execPath, [join(here, 'embed-admin-web.mjs')]);
  const { ADMIN_ASSETS } = JSON.parse(
    '{"ADMIN_ASSETS":' + readFileSync(join(here, '..', 'src', 'handlers', 'admin_web.gen.ts'), 'utf8').split('ADMIN_ASSETS: Readonly<Record<string, AdminAsset>> = ')[1].replace(/;\s*$/, '') + '}',
  );
  const path = new URL(req.url, 'http://x').pathname;
  if (path === '/demo.js') {
    res.writeHead(200, { 'content-type': 'text/javascript' });
    return res.end(readFileSync(join(here, '..', 'admin-web', 'preview', 'demo.js')));
  }
  const a = ADMIN_ASSETS[path === '/' ? '/index.html' : path];
  if (!a) {
    res.writeHead(404);
    return res.end();
  }
  let body = a.binary ? Buffer.from(a.body, 'base64') : a.body;
  if (path === '/' || path === '/index.html') body = body.replace('<script src="/app.js" defer>', '<script src="/demo.js" defer></script><script src="/app.js" defer>');
  if (path === '/config.js') body = 'window.PAPO_ADMIN_CONFIG={"region":"local","clientId":"local"};';
  res.writeHead(200, { 'content-type': a.type, 'cache-control': 'no-store', ...(path === '/' ? { 'content-security-policy': CSP } : {}) });
  res.end(body);
}).listen(port, () => console.log(`admin preview on http://localhost:${port}`));

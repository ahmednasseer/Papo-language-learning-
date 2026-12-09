"""Serve the curriculum locally, shaped exactly like CloudFront (ADR-0012).

For trying the app before the backend is deployed: builds
build/local-cdn/content/manifest.json and content/files/<sha256>.<ext> from
content/ (same layout and hashes as publish_content.py), then serves it.

    python -I tools/content/serve_local.py            # http://0.0.0.0:8787/

The Android emulator reaches it as http://10.0.2.2:8787/ (app/config/local.json).
Dev flavor only: cleartext is allowed for 10.0.2.2 and localhost, nothing else.
"""
import argparse
import functools
import http.server
import json
import pathlib
import shutil
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from publish_content import CONTENT, ROOT, check_images, collect  # noqa: E402

OUT = ROOT / 'build' / 'local-cdn'


def build() -> dict:
    files = collect()
    check_images(files)
    if OUT.exists():
        shutil.rmtree(OUT)
    dest = OUT / 'content' / 'files'
    dest.mkdir(parents=True)
    for f in files:
        shutil.copyfile(f['local'], dest / f"{f['sha256']}{f['local'].suffix}")
    manifest = {
        'schema': 1,
        'version': int(time.time()),
        'files': [{k: f[k] for k in ('path', 'sha256', 'bytes', 'kind')} for f in files],
    }
    (OUT / 'content' / 'manifest.json').write_text(json.dumps(manifest, ensure_ascii=False), encoding='utf-8')
    return manifest


def main() -> None:
    sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--port', type=int, default=8787)
    ap.add_argument('--build-only', action='store_true')
    args = ap.parse_args()
    m = build()
    print(f"{len(m['files'])} files from {CONTENT}, version {m['version']}")
    if args.build_only:
        return
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(OUT))
    with http.server.ThreadingHTTPServer(('0.0.0.0', args.port), handler) as httpd:
        print(f'serving on http://0.0.0.0:{args.port}/ (emulator: http://10.0.2.2:{args.port}/)')
        httpd.serve_forever()


if __name__ == '__main__':
    main()

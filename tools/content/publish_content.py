"""Publish Papo's curriculum to S3 + CloudFront (ADR-0012, «الصوت من CDN», «باقات المحتوى بـ hash»).

Reads content/packs/*.json, content/audio/*.m4a and content/images/*, and:
  1. checks every pack is valid JSON and every image a lesson names exists;
  2. uploads each file once as content/files/<sha256>.<ext> (immutable,
     cached for a year: a changed file gets a new name);
  3. writes content/manifest.json last, with a version and a sha256 per
     file, cached for one minute. The app swaps to a new version only after
     it downloaded and checked every file.

Uses the AWS CLI you signed in to yourself (`aws configure`); no keys here.

    python -I tools/content/publish_content.py --bucket <PacksBucket> --dry-run
    python -I tools/content/publish_content.py --bucket <PacksBucket>

The bucket name is the PacksBucket output of `npm run deploy:dev`.
"""
import argparse
import hashlib
import json
import pathlib
import shutil
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
CONTENT = ROOT / 'content'
KINDS = {'.json': 'pack', '.m4a': 'audio', '.svg': 'image', '.png': 'image', '.webp': 'image'}
TYPES = {'.json': 'application/json', '.m4a': 'audio/mp4', '.svg': 'image/svg+xml', '.png': 'image/png', '.webp': 'image/webp'}


def sha256(path: pathlib.Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def collect() -> list[dict]:
    files = []
    for sub in ('packs', 'audio', 'images'):
        for f in sorted((CONTENT / sub).glob('*')):
            if f.suffix not in KINDS or f.name == 'manifest.json':
                continue
            kind = KINDS[f.suffix]
            if kind == 'pack':
                json.loads(f.read_text(encoding='utf-8'))  # fails loudly on bad JSON
                if f.stem.startswith('stories'):
                    kind = 'stories'
                elif f.stem.startswith('assessment'):
                    kind = 'assessment'
            files.append({
                'path': f'{sub}/{f.name}',
                'sha256': sha256(f),
                'bytes': f.stat().st_size,
                'kind': kind,
                'local': f,
            })
    return files


def check_images(files: list[dict]) -> None:
    have = {f['path'] for f in files}
    missing = set()
    for f in files:
        if f['kind'] != 'pack':
            continue
        text = f['local'].read_text(encoding='utf-8')
        for part in text.split('"images/')[1:]:
            name = 'images/' + part.split('"', 1)[0]
            if name not in have:
                missing.add(name)
    if missing:
        sys.exit(f'images named in packs but not in content/images: {sorted(missing)}')


def s3_cp(src: pathlib.Path, bucket: str, key: str, content_type: str, cache: str) -> None:
    subprocess.run(
        ['aws', 's3', 'cp', str(src), f's3://{bucket}/{key}', '--content-type', content_type,
         '--cache-control', cache, '--only-show-errors'],
        check=True,
    )


def existing_keys(bucket: str) -> set[str]:
    out = subprocess.run(
        ['aws', 's3api', 'list-objects-v2', '--bucket', bucket, '--prefix', 'content/files/',
         '--query', 'Contents[].Key', '--output', 'json'],
        check=True, capture_output=True, text=True,
    ).stdout
    return set(json.loads(out) or [])


def main() -> None:
    sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--bucket', required=True)
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    files = collect()
    if not any(f['kind'] == 'pack' for f in files):
        sys.exit('no packs in content/packs')
    check_images(files)
    audio = sum(1 for f in files if f['kind'] == 'audio')
    if audio == 0:
        print('warning: no audio in content/audio yet; run tools/tts/generate_audio.py first')
    manifest = {
        'schema': 1,
        'version': int(time.time()),
        'files': [{k: f[k] for k in ('path', 'sha256', 'bytes', 'kind')} for f in files],
    }
    total = sum(f['bytes'] for f in files)
    print(f"{len(files)} files ({audio} audio), {total / 1e6:.1f} MB, version {manifest['version']}")
    if args.dry_run:
        for f in files:
            print(f"  {f['kind']:10} {f['path']}  {f['sha256'][:12]}")
        return
    if shutil.which('aws') is None:
        sys.exit('AWS CLI not found (winget install Amazon.AWSCLI, then aws configure)')

    have = existing_keys(args.bucket)
    sent = 0
    for f in files:
        key = f"content/files/{f['sha256']}{f['local'].suffix}"
        if key in have:
            continue
        s3_cp(f['local'], args.bucket, key, TYPES[f['local'].suffix], 'public, max-age=31536000, immutable')
        sent += 1
        print(f"[{sent}] {f['path']}")
    # The manifest goes last, so the app never sees a version whose files
    # are not there yet («باقات المحتوى بـ hash»).
    with tempfile.TemporaryDirectory() as tmp:
        m = pathlib.Path(tmp) / 'manifest.json'
        m.write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding='utf-8')
        s3_cp(m, args.bucket, 'content/manifest.json', 'application/json', 'public, max-age=60')
    print(f"done: {sent} new files, manifest version {manifest['version']}")


if __name__ == '__main__':
    main()

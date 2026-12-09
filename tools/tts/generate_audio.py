"""Generate every German clip the app needs with Azure TTS (ADR-0007).

Reads the content packs (the same JSON the app uses, «المحتوى المعتمد بس يوصل»), collects each
German line with the app's exact audio-id rule (lib/domain/models/audio_id.dart),
synthesises it with an Azure neural German voice, converts it to AAC-LC
.m4a mono («صيغة AAC mono») with ffmpeg, and writes content/audio/<id>.m4a (ADR-0012).
Also makes a slow version for listening exercises. The UI sounds bundled
in the app (fx_*) come from app/tool/sounds/build_fx.py.

The key stays on the owner's machine (.env next to this script, never in
the repo):
    AZURE_SPEECH_KEY=...
    AZURE_SPEECH_REGION=westeurope

Usage (from the project root):
    python -I tools/tts/generate_audio.py            # only missing clips
    python -I tools/tts/generate_audio.py --force    # regenerate all
    python -I tools/tts/generate_audio.py --dry-run  # list what it would do

Needs ffmpeg (PATH, C:fmpegfmpeg.exe, or FFMPEG=<path>).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from xml.sax.saxutils import escape

ROOT = pathlib.Path(__file__).resolve().parents[2]
# ADR-0012: lesson audio goes with the content to S3.
OUT = ROOT / 'content' / 'audio'
CONTENT = ROOT / 'content' / 'packs'
ENV = pathlib.Path(__file__).with_name('.env')
FFMPEG = next(
    (c for c in (os.environ.get('FFMPEG'), shutil.which('ffmpeg'), r'C:fmpegfmpeg.exe') if c and pathlib.Path(c).exists()),
    None,
)

# Azure neural voices. German for content; Egyptian Arabic for instructions
# («صوت للتعليمات»), matching Papo's voice layer («طبقتين لغة»).
VOICE_DE = 'de-DE-KatjaNeural'
VOICE_DE_ALT = 'de-DE-ConradNeural'
VOICE_AR = 'ar-EG-SalmaNeural'
SLOW_RATE = '-30%'

# Instruction lines read aloud for learners who read slowly («صوت للتعليمات»).
INSTRUCTIONS = {
    'ex_pick_image': 'اختار الصورة الصح',
    'ex_word_bank': 'ترجم الجملة دي',
    'ex_listen': 'اكتب اللي سمعته',
    'ex_speak': 'رد بصوتك',
    'ex_match': 'وصّل كل كلمة بمعناها',
}


def audio_id(text: str, slow: bool = False) -> str:
    """Same rule as AudioId.forGerman in the app. Change both together."""
    s = text.lower()
    for a, b in (('ä', 'ae'), ('ö', 'oe'), ('ü', 'ue'), ('ß', 'ss')):
        s = s.replace(a, b)
    s = re.sub('[^a-z0-9]+', '_', s).strip('_')
    return f'de_{s}' + ('__slow' if slow else '')


def german_lines() -> dict[str, tuple[str, str]]:
    """audio id → (text, voice). Lina = female voice, Karim = male."""
    out: dict[str, tuple[str, str]] = {}

    def add(text: str, voice: str = VOICE_DE) -> None:
        if text and text.strip():
            out.setdefault(audio_id(text), (text, voice))

    for path in sorted(CONTENT.glob('a*_u*.json')):
        pack = json.loads(path.read_text(encoding='utf-8'))
        for w in pack['words']:
            display = f"{w['article']} {w['de']}" if w.get('article') else w['de']
            add(display)
            add(w['example'])
        for lesson in pack['lessons']:
            for item in lesson['items']:
                for key in ('promptDe', 'questionDe', 'expected', 'targetDe'):
                    add(item.get(key, ''))
                for line in item.get('lines', []) + item.get('rows', []):
                    add(line['de'])
                for pair in item.get('pairs', []):
                    add(pair['de'])
    stories = json.loads((CONTENT / 'stories_a1.json').read_text(encoding='utf-8'))
    for story in stories['stories']:
        for step in story['steps']:
            if 'de' in step:
                add(step['de'], VOICE_DE_ALT if step.get('who') == 'karim' else VOICE_DE)
    assessment = json.loads((CONTENT / 'assessment_a1.json').read_text(encoding='utf-8'))
    for part in assessment['mock']['parts']:
        for item in part['items']:
            add(item.get('audioDe', ''))
    return out


def load_env() -> tuple[str, str]:
    values = dict(os.environ)
    if ENV.exists():
        for line in ENV.read_text(encoding='utf-8').splitlines():
            if '=' in line and not line.lstrip().startswith('#'):
                k, v = line.split('=', 1)
                values.setdefault(k.strip(), v.strip())
    key, region = values.get('AZURE_SPEECH_KEY'), values.get('AZURE_SPEECH_REGION')
    if not key or not region:
        sys.exit('Put AZURE_SPEECH_KEY and AZURE_SPEECH_REGION in tools/tts/.env')
    return key, region


def synthesise(text: str, voice: str, lang: str, rate: str | None, key: str, region: str) -> bytes:
    prosody = f'<prosody rate="{rate}">{escape(text)}</prosody>' if rate else escape(text)
    ssml = (
        f'<speak version="1.0" xml:lang="{lang}" xmlns="http://www.w3.org/2001/10/synthesis">'
        f'<voice name="{voice}">{prosody}</voice></speak>'
    )
    req = urllib.request.Request(
        f'https://{region}.tts.speech.microsoft.com/cognitiveservices/v1',
        data=ssml.encode('utf-8'),
        headers={
            'Ocp-Apim-Subscription-Key': key,
            'Content-Type': 'application/ssml+xml',
            # 24 kHz mono PCM; ffmpeg turns it into AAC.
            'X-Microsoft-OutputFormat': 'riff-24khz-16bit-mono-pcm',
            'User-Agent': 'papo-tts-generator',
        },
    )
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read()


def to_m4a(wav: bytes, dest: pathlib.Path) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        src = pathlib.Path(tmp) / 'in.wav'
        src.write_bytes(wav)
        # «صيغة AAC mono»: AAC-LC, mono, small. 48 kbps is plenty for speech.
        subprocess.run(
            [FFMPEG, '-loglevel', 'error', '-y', '-i', str(src), '-ac', '1', '-c:a', 'aac', '-b:a', '48k', str(dest)],
            check=True,
        )


def main() -> None:
    sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    lines = german_lines()
    jobs: list[tuple[str, str, str, str, str | None]] = []
    for aid, (text, voice) in sorted(lines.items()):
        jobs.append((aid, text, voice, 'de-DE', None))
        jobs.append((aid + '__slow', text, voice, 'de-DE', SLOW_RATE))
    for key, text in INSTRUCTIONS.items():
        jobs.append((f'ar_{key}', text, VOICE_AR, 'ar-EG', None))

    todo = [j for j in jobs if args.force or not (OUT / f'{j[0]}.m4a').exists()]
    chars = sum(len(j[1]) for j in todo)
    print(f'{len(jobs)} clips in content, {len(todo)} to make, ~{chars} characters')
    if args.dry_run:
        for j in todo:
            print(f'  {j[0]}  ←  {j[1]}')
        return
    if FFMPEG is None:
        sys.exit('ffmpeg not found (PATH, C:\ffmpeg\ffmpeg.exe, or FFMPEG=<path>)')
    key, region = load_env()
    OUT.mkdir(parents=True, exist_ok=True)
    manifest: dict[str, str] = {}
    for i, (aid, text, voice, lang, rate) in enumerate(todo, 1):
        dest = OUT / f'{aid}.m4a'
        to_m4a(synthesise(text, voice, lang, rate, key, region), dest)
        print(f'[{i}/{len(todo)}] {aid}')
    for f in sorted(OUT.glob('*.m4a')):
        manifest[f.stem] = hashlib.sha256(f.read_bytes()).hexdigest()
    # «باقات المحتوى بـ hash» / «checksum للصوت»: every clip has a checksum.
    (OUT / 'manifest.json').write_text(json.dumps(manifest, indent=1), encoding='utf-8')
    print('done; checksums in content/audio/manifest.json. Next: python -I tools/content/publish_content.py')


if __name__ == '__main__':
    main()

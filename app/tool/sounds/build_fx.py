"""Builds the three UI sounds bundled in the app (assets/audio/fx_*.m4a).

Run from app/:   python tool/sounds/build_fx.py
Needs ffmpeg (on PATH, or at C:\\ffmpeg\\ffmpeg.exe, or FFMPEG=<path>).

The sounds are synthesised here, so there is nothing to license:
- fx_correct     two bright rising marimba notes, 0.35 s («شكل الرد على الإجابة»)
- fx_wrong_soft  two low, round falling notes, quiet, never a buzzer
                 («Papo عمره ما يحسّس بالذنب»، «شكل الرد على الإجابة»)
- fx_celebrate   a short bell arpeggio under 1 s («احتفال قصير»)
Speaking exercises never play fx_wrong_soft («الكلام من غير صوت غلط»); that is
enforced in the app, not here.
Output: AAC-LC, mono («صيغة AAC mono»).
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

APP = Path(__file__).resolve().parents[2]
OUT = APP / "assets" / "audio"
SR = 44100


def ffmpeg() -> str:
    for c in (os.environ.get("FFMPEG"), shutil.which("ffmpeg"), r"C:\ffmpeg\ffmpeg.exe"):
        if c and Path(c).exists():
            return c
    sys.exit("ffmpeg not found (set FFMPEG=<path>)")


def note(freq: float, dur: float, partials: list[tuple[float, float, float]], attack: float = 0.004) -> np.ndarray:
    """A tone made of (ratio, gain, decay-per-second) partials."""
    t = np.arange(int(SR * dur)) / SR
    out = np.zeros_like(t)
    for ratio, gain, decay in partials:
        out += gain * np.sin(2 * np.pi * freq * ratio * t) * np.exp(-decay * t)
    env = np.minimum(1.0, t / attack)
    # tiny fade-out so nothing clicks
    tail = int(SR * 0.01)
    env[-tail:] *= np.linspace(1, 0, tail)
    return out * env


MARIMBA = [(1.0, 1.0, 9.0), (3.93, 0.28, 30.0), (9.2, 0.06, 60.0)]
SOFT = [(1.0, 1.0, 7.0), (2.0, 0.12, 14.0)]
BELL = [(1.0, 1.0, 4.5), (2.01, 0.35, 7.0), (3.0, 0.12, 11.0), (4.2, 0.05, 16.0)]


def place(total: float, parts: list[tuple[float, np.ndarray]]) -> np.ndarray:
    buf = np.zeros(int(SR * total))
    for start, sig in parts:
        i = int(SR * start)
        n = min(len(sig), len(buf) - i)
        buf[i : i + n] += sig[:n]
    return buf


def normalise(sig: np.ndarray, peak_db: float) -> np.ndarray:
    return sig / np.max(np.abs(sig)) * 10 ** (peak_db / 20)


def lowpass(sig: np.ndarray, cutoff: float) -> np.ndarray:
    a = np.exp(-2 * np.pi * cutoff / SR)
    out = np.empty_like(sig)
    y = 0.0
    for i, x in enumerate(sig):
        y = (1 - a) * x + a * y
        out[i] = y
    return out


def sounds() -> dict[str, np.ndarray]:
    correct = place(0.36, [(0.0, note(1046.5, 0.18, MARIMBA)), (0.085, note(1568.0, 0.27, MARIMBA))])
    wrong = lowpass(place(0.42, [(0.0, note(392.0, 0.22, SOFT)), (0.12, note(329.6, 0.30, SOFT))]), 1800)
    arp = [(0.0, 523.3), (0.08, 659.3), (0.16, 784.0), (0.26, 1046.5)]
    celebrate = place(0.95, [(s, note(f, 0.95 - s, BELL)) for s, f in arp])
    return {
        "fx_correct": normalise(correct, -4.0),
        "fx_wrong_soft": normalise(wrong, -12.0),  # quieter than correct on purpose
        "fx_celebrate": normalise(celebrate, -5.0),
    }


def main() -> None:
    exe = ffmpeg()
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for name, sig in sounds().items():
            wav = Path(tmp) / f"{name}.wav"
            with wave.open(str(wav), "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(SR)
                w.writeframes((np.clip(sig, -1, 1) * 32767).astype("<i2").tobytes())
            dest = OUT / f"{name}.m4a"
            subprocess.run(
                [exe, "-loglevel", "error", "-y", "-i", str(wav), "-ac", "1", "-c:a", "aac", "-b:a", "64k", str(dest)],
                check=True,
            )
            print(f"{dest.relative_to(APP)}  {dest.stat().st_size} B  {len(sig) / SR:.2f}s")


if __name__ == "__main__":
    main()

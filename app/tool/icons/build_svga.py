"""Builds Papo's animated icons as SVGA 2.x files («Rive للشخصية وSVGA للأيقونات»).

Run from app/:  python tool/icons/build_svga.py   (add --check in CI)

Every file is vector only (no bitmaps, no audio), on the same 24-unit grid
as the still icons in tool/icons/build_icons.py, and loops calmly in 1–2 s
(«مدد الحركة»، «حركة Papo قصيرة»). The app falls back to the still icon when
"reduce motion" is on.
"""

from __future__ import annotations

import json
import math
import struct
import sys
import zlib
from pathlib import Path

APP = Path(__file__).resolve().parents[2]
OUT = APP / "assets" / "svga"
P = json.loads((APP / "tool" / "tokens" / "papo_tokens.json").read_text(encoding="utf-8"))["color"]["light"]

# --- protobuf writing -------------------------------------------------------


def varint(n: int) -> bytes:
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        out.append(b | (0x80 if n else 0))
        if not n:
            return bytes(out)


def key(field: int, wire: int) -> bytes:
    return varint(field << 3 | wire)


def f_float(field: int, v: float) -> bytes:
    return key(field, 5) + struct.pack("<f", v)


def f_int(field: int, v: int) -> bytes:
    return key(field, 0) + varint(v)


def f_bytes(field: int, b: bytes) -> bytes:
    return key(field, 2) + varint(len(b)) + b


def f_str(field: int, s: str) -> bytes:
    return f_bytes(field, s.encode("utf-8"))


def rgba(hex_: str, a: float = 1.0) -> bytes:
    h = hex_.lstrip("#")
    r, g, b = (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))
    return f_float(1, r) + f_float(2, g) + f_float(3, b) + f_float(4, a)


def transform(a=1.0, b=0.0, c=0.0, d=1.0, tx=0.0, ty=0.0) -> bytes:
    return b"".join(f_float(i + 1, v) for i, v in enumerate((a, b, c, d, tx, ty)))


def scale_about(s: float, sy: float, cx: float, cy: float) -> bytes:
    return transform(s, 0, 0, sy, cx - s * cx, cy - sy * cy)


def shape_path(d: str, fill: str | None = None, stroke: str | None = None, width: float = 0, fill_a: float = 1.0) -> bytes:
    style = b""
    if fill:
        style += f_bytes(1, rgba(fill, fill_a))
    if stroke:
        style += f_bytes(2, rgba(stroke)) + f_float(3, width)
    return f_int(1, 0) + f_bytes(2, f_str(1, d)) + f_bytes(10, style)


def shape_ellipse(cx: float, cy: float, r: float, fill: str | None = None, stroke: str | None = None, width: float = 0) -> bytes:
    style = b""
    if fill:
        style += f_bytes(1, rgba(fill))
    if stroke:
        style += f_bytes(2, rgba(stroke)) + f_float(3, width)
    args = f_float(1, cx) + f_float(2, cy) + f_float(3, r) + f_float(4, r)
    return f_int(1, 2) + f_bytes(4, args) + f_bytes(10, style)


def frame(alpha: float, tf: bytes, shapes: list[bytes]) -> bytes:
    layout = f_float(1, 0) + f_float(2, 0) + f_float(3, 24) + f_float(4, 24)
    return f_float(1, alpha) + f_bytes(2, layout) + f_bytes(3, tf) + b"".join(f_bytes(5, s) for s in shapes)


def sprite(name: str, frames: list[bytes]) -> bytes:
    return f_str(1, name) + b"".join(f_bytes(2, fr) for fr in frames)


def movie(fps: int, n: int, sprites: list[bytes]) -> bytes:
    params = f_float(1, 24) + f_float(2, 24) + f_int(3, fps) + f_int(4, n)
    body = f_str(1, "2.0") + f_bytes(2, params) + b"".join(f_bytes(4, s) for s in sprites)
    return zlib.compress(body, 9)


def wave(i: int, n: int, phase: float = 0.0) -> float:
    """0..1..0 over one loop, smooth."""
    return 0.5 - 0.5 * math.cos(2 * math.pi * (i / n + phase))


# --- the animations ---------------------------------------------------------

FLAME_OUT = "M12 2.5c1.2 4.2 6.5 6 6.5 12a6.5 6.5 0 0 1-13 0c0-3.2 2.1-5.3 3.2-6.3 0 2.1 1.1 3.2 2.1 3.2 0-4.2-.1-6.3 1.2-8.9z"
FLAME_IN = "M12 13c.6 1.9 2.8 2.7 2.8 5a2.8 2.8 0 0 1-5.6 0c0-1.3.8-2.2 1.4-2.7.2.9.6 1.3 1 1.3-.1-1.6-.1-2.4.4-3.6z"
GEM_TOP = "M6.5 3.5h11l4 5.5L12 20.5 2.5 9z"
GEM_LOW = "M2.5 9h19L12 20.5z"
SPARK = "M18 1.5l.7 1.8 1.8.7-1.8.7-.7 1.8-.7-1.8-1.8-.7 1.8-.7z"
MIC = "M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3z"
MIC_STAND = "M5 11a7 7 0 0 0 14 0M12 18v3"


def flame() -> bytes:
    n = 30
    outer, inner = [], []
    for i in range(n):
        s = 1 + 0.06 * wave(i, n)
        outer.append(frame(1, scale_about(1 + 0.02 * wave(i, n, 0.25), s, 12, 21), [shape_path(FLAME_OUT, P["reward"], P["rewardEdge"], 1.2)]))
        k = 0.85 + 0.25 * wave(i, n, 0.5)
        inner.append(frame(0.75 + 0.25 * wave(i, n, 0.5), scale_about(k, k, 12, 20), [shape_path(FLAME_IN, "#FFD27A")]))
    return movie(20, n, [sprite("outer", outer), sprite("inner", inner)])


def live_dot() -> bytes:
    n = 30
    ring, core = [], []
    for i in range(n):
        t = i / n
        ring.append(frame(0.55 * (1 - t), scale_about(0.55 + 0.6 * t, 0.55 + 0.6 * t, 12, 12), [shape_ellipse(12, 12, 9, P["live"])]))
        core.append(frame(1, transform(), [shape_ellipse(12, 12, 5, P["live"])]))
    return movie(20, n, [sprite("ring", ring), sprite("core", core)])


def gem() -> bytes:
    n = 40
    body, spark = [], []
    for i in range(n):
        body.append(frame(1, transform(), [shape_path(GEM_TOP, P["gem"]), shape_path(GEM_LOW, P["gemDeep"])]))
        v = max(0.0, math.sin(math.pi * min(1.0, i / (n * 0.45))))  # sparkle in the first half only
        spark.append(frame(v, scale_about(0.6 + 0.5 * v, 0.6 + 0.5 * v, 18, 4.5), [shape_path(SPARK, "#FFFFFF")]))
    return movie(20, n, [sprite("body", body), sprite("spark", spark)])


def mic_rec() -> bytes:
    n = 24
    ring, body = [], []
    for i in range(n):
        t = i / n
        ring.append(frame(0.45 * (1 - t), scale_about(0.7 + 0.45 * t, 0.7 + 0.45 * t, 12, 10), [shape_ellipse(12, 10, 10, P["wrongAccent"])]))
        body.append(frame(1, transform(), [shape_path(MIC, P["wrongAccent"]), shape_path(MIC_STAND, None, P["wrongAccent"], 2)]))
    return movie(20, n, [sprite("ring", ring), sprite("mic", body)])


CHEST_BODY = "M3.5 10.5h17v8.5a1.5 1.5 0 0 1-1.5 1.5H5A1.5 1.5 0 0 1 3.5 19z"
CHEST_LID = "M3.5 10.5l2-5.5h13l2 5.5z"
CHEST_LOCK = "M10 9h4v5h-4z"


def rotate_about(deg: float, cx: float, cy: float, dy: float = 0.0) -> bytes:
    r = math.radians(deg)
    a, b, c, d = math.cos(r), math.sin(r), -math.sin(r), math.cos(r)
    return transform(a, b, c, d, cx - a * cx - c * cy, cy - b * cx - d * cy + dy)


SPARK_LEFT = "M5.5 3l.6 1.5 1.5.6-1.5.6-.6 1.5-.6-1.5-1.5-.6 1.5-.6z"


def chest_ready() -> bytes:
    """The unit chest when it can be opened: the lid lifts and wiggles once,
    then rests, and two sparkles show it is ready. Calm, 2 s («مدد الحركة»)."""
    n = 40
    body, lid, s1, s2 = [], [], [], []
    for i in range(n):
        t = i / n
        k = max(0.0, math.sin(math.pi * min(1.0, t / 0.3)))  # moves in the first 30% only
        wiggle = 6 * k * math.sin(2 * math.pi * t / 0.15)
        body.append(frame(1, scale_about(1, 1 - 0.03 * k, 12, 20.5), [shape_path(CHEST_BODY, P["reward"], P["rewardEdge"], 1.2)]))
        lid.append(frame(1, rotate_about(wiggle, 12, 10.5, -1.2 * k), [shape_path(CHEST_LID, "#F5B83D", P["rewardEdge"], 1.2), shape_path(CHEST_LOCK, P["rewardDeep"])]))
        v1 = max(0.0, math.sin(math.pi * min(1.0, max(0.0, (t - 0.25) / 0.35))))
        v2 = max(0.0, math.sin(math.pi * min(1.0, max(0.0, (t - 0.45) / 0.35))))
        s1.append(frame(v1, scale_about(0.6 + 0.5 * v1, 0.6 + 0.5 * v1, 18, 4.5), [shape_path(SPARK, "#FFFFFF", P["rewardEdge"], 0.4)]))
        s2.append(frame(v2, scale_about(0.6 + 0.5 * v2, 0.6 + 0.5 * v2, 5.5, 4.5), [shape_path(SPARK_LEFT, "#FFFFFF", P["rewardEdge"], 0.4)]))
    return movie(20, n, [sprite("body", body), sprite("lid", lid), sprite("spark1", s1), sprite("spark2", s2)])


HEART = "M12 20l-6.5-6C2 10.5 4 5.5 8 6.2c1.7.3 3 1.6 4 3 1-1.4 2.3-2.7 4-3 4-.7 6 4.3 2.5 7.8z"
DROP = "M12 3c2.2 3 3.5 5 3.5 6.8a3.5 3.5 0 0 1-7 0C8.5 8 9.8 6 12 3z"
ZED = "M9 7h6l-6 7h6"
PUFF = "M8 13a3 3 0 0 1 1-5.8A3.5 3.5 0 0 1 15.6 7 2.8 2.8 0 0 1 16 12.6z"


def _rise(t: float, start: float, dur: float) -> float:
    """0..1 progress of one particle that lives from [start] for [dur] of the loop."""
    u = (t - start) % 1.0
    return u / dur if u < dur else -1.0


def mood_hearts() -> bytes:
    """Papo in love: two hearts float up and fade (2 s loop)."""
    n, sprites = 40, []
    for k, (x0, y0, st, sc) in enumerate([(5, 9, 0.0, 0.28), (19, 7, 0.45, 0.22)]):
        frames = []
        for i in range(n):
            u = _rise(i / n, st, 0.7)
            a = 0.0 if u < 0 else math.sin(math.pi * u)
            y = y0 - 5 * max(u, 0)
            frames.append(frame(a, transform(sc, 0, 0, sc, x0 - 12 * sc, y - 12 * sc), [shape_path(HEART, "#E8457A")]))
        sprites.append(sprite(f"heart{k}", frames))
    return movie(20, n, sprites)


def mood_confetti() -> bytes:
    """Papo dancing: confetti falls around him (2 s loop)."""
    n, sprites = 40, []
    colours = [P["reward"], P["brand"], P["correctAccent"], "#E8457A", "#F5B83D", P["gem"]]
    for k, c in enumerate(colours):
        x = 3 + k * 3.6
        st = (k * 0.17) % 1.0
        frames = []
        for i in range(n):
            u = _rise(i / n, st, 0.8)
            a = 0.0 if u < 0 else (1.0 if u < 0.7 else (1 - u) / 0.3)
            y = 1 + 18 * max(u, 0)
            r = math.radians(360 * max(u, 0) * (1 if k % 2 else -1))
            cs, sn = math.cos(r), math.sin(r)
            frames.append(frame(a, transform(cs, sn, -sn, cs, x, y), [shape_path("M-0.8 -0.5h1.6v1h-1.6z", c)]))
        sprites.append(sprite(f"bit{k}", frames))
    return movie(20, n, sprites)


def mood_zzz() -> bytes:
    """Papo sleepy: two Z float up from his head (2 s loop)."""
    n, sprites = 40, []
    for k, (st, sc, x0) in enumerate([(0.0, 0.35, 17), (0.5, 0.5, 19)]):
        frames = []
        for i in range(n):
            u = _rise(i / n, st, 0.8)
            a = 0.0 if u < 0 else math.sin(math.pi * u)
            y = 6 - 4 * max(u, 0)
            frames.append(frame(a, transform(sc, 0, 0, sc, x0 - 12 * sc, y - 10 * sc), [shape_path(ZED, None, P["brand"], 2.4)]))
        sprites.append(sprite(f"z{k}", frames))
    return movie(20, n, sprites)


def mood_tears() -> bytes:
    """Papo crying with the learner: a tear falls from each eye (1.6 s loop)."""
    n, sprites = 32, []
    for k, (x0, st) in enumerate([(9.6, 0.0), (14.4, 0.5)]):
        frames = []
        for i in range(n):
            u = _rise(i / n, st, 0.6)
            a = 0.0 if u < 0 else (1.0 if u < 0.7 else (1 - u) / 0.3)
            y = 7.5 + 6 * max(u, 0)
            frames.append(frame(a, transform(0.16, 0, 0, 0.16, x0 - 12 * 0.16, y - 3 * 0.16), [shape_path(DROP, P["gem"])]))
        sprites.append(sprite(f"tear{k}", frames))
    return movie(20, n, sprites)


def mood_steam() -> bytes:
    """Papo's playful temper: two puffs pop over his head (1.6 s loop)."""
    n, sprites = 32, []
    for k, (x0, st) in enumerate([(5, 0.0), (19, 0.35)]):
        frames = []
        for i in range(n):
            u = _rise(i / n, st, 0.55)
            a = 0.0 if u < 0 else math.sin(math.pi * u) * 0.9
            sc = 0.2 + 0.15 * max(u, 0)
            y = 3 - 2 * max(u, 0)
            frames.append(frame(a, transform(sc, 0, 0, sc, x0 - 12 * sc, y - 10 * sc), [shape_path(PUFF, "#FFFFFF", P["inkMuted"], 1.2)]))
        sprites.append(sprite(f"puff{k}", frames))
    return movie(20, n, sprites)


FILES = {"flame": flame, "live_dot": live_dot, "gem": gem, "mic_rec": mic_rec, "chest_ready": chest_ready, "mood_hearts": mood_hearts, "mood_confetti": mood_confetti, "mood_zzz": mood_zzz, "mood_tears": mood_tears, "mood_steam": mood_steam}


def main() -> int:
    data = {name: fn() for name, fn in FILES.items()}
    if "--check" in sys.argv:
        stale = [n for n, b in data.items() if not (OUT / f"{n}.svga").exists() or (OUT / f"{n}.svga").read_bytes() != b]
        extra = [p.name for p in OUT.glob("*.svga") if p.stem not in data]
        if stale or extra:
            print("svga stale:", stale, "unknown:", extra)
            return 1
        print(f"{len(data)} svga files up to date")
        return 0
    OUT.mkdir(parents=True, exist_ok=True)
    for n, b in data.items():
        (OUT / f"{n}.svga").write_bytes(b)
    print("wrote", ", ".join(f"{n}.svga ({len(b)} B)" for n, b in data.items()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

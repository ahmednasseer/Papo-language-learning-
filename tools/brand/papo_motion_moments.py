"""Papo v5 moments for the map journeys: the unit chest and the streak flame, plus the map's side friend.

Run from the project root:  python tools/brand/papo_motion_moments.py
Writes rive/papo-wolf/src/papo_chest.scene.json, papo_flame.scene.json (Papo on the v5 rig, through
tools/brand/papo_motion_v5.py) and papo_bird.scene.json (a small vector friend beside the path), and the
props fragment rive/papo-wolf/src/props_<name>.fragment.json.
Then: python tools/brand/print_scene.py <scene> -> riv_create -> rive/papo-wolf/scenes/papo_<name>.riv.

Beats are written in v3 notation (easing on the key it LEAVES; papo_motion_v5 moves it to the key it
arrives at, «الـ easing على الكي الصح»). Rules: papo-brain/rules/36 تحريك الشخصيات/.

Every file has artboard `Papo` 512x512 and state machine `Main` with one bool input `go`:
- papo_chest: wait (loop: the closed chest bobs, Papo leans in) -go-> open (2.5 s, one shot) -> opened (loop).
  The contents are known before opening («الصندوق محتواه باين»); only the light and motion surprise.
- papo_flame: wait (loop: a dark flame with a glowing ember) -go-> light (2.6 s) -> lit (loop: Papo hugs it).
- papo_bird: hop (loop, 4.4 s): a sparrow pecks, hops, looks at the learner. No input.
"""
from __future__ import annotations

import json
import math
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "rive" / "papo-wolf" / "src"
sys.path.insert(0, str(Path(__file__).parent))
import papo_motion as v3  # noqa: E402
import papo_motion_v5 as v5  # noqa: E402

lag, lids, tail, ears, pair = v3.lag, v3.lids, v3.tail, v3.ears, v3.pair

INK = "#6B2E12"
GOLD = "#F5C542"
WOOD = "#B9652A"
FLAME = "#F28C28"
FLAME_IN = "#FFC93C"


# ---------------------------------------------------------------- vector props
def blob(id_, parent, pts, fill, z, stroke=None, x=0, y=0, opacity=None):
    d = {"id": id_, "type": "polygon", "x": x, "y": y, "parent": parent,
         "subpaths": [{"closed": True, "points": [{"x": round(px, 2), "y": round(py, 2)} for px, py in pts]}],
         "fill": {"color": fill}, "z": z}
    if stroke:
        d["stroke"] = {"color": stroke, "thickness": 5, "join": "round"}
    if opacity is not None:
        d["opacity"] = opacity
    return d


def rect(id_, parent, x, y, w, h, fill, z, r=10, stroke=INK, thick=5):
    d = {"id": id_, "type": "rect", "x": x, "y": y, "width": w, "height": h, "cornerRadius": r, "parent": parent,
         "fill": {"color": fill}, "z": z}
    if stroke:
        d["stroke"] = {"color": stroke, "thickness": thick}
    return d


def ellipse(id_, parent, x, y, w, h, fill, z, opacity=None, gradient=None):
    d = {"id": id_, "type": "ellipse", "x": x, "y": y, "width": w, "height": h, "parent": parent, "z": z,
         "fill": {"gradient": gradient} if gradient else {"color": fill}}
    if opacity is not None:
        d["opacity"] = opacity
    return d


def flame_pts(w, h, n=28, lean=.18):
    """A soft teardrop standing on its base (origin at the bottom centre), tip leaning a little."""
    pts = []
    for i in range(n):
        t = 2 * math.pi * i / n
        # bottom half round, top half pulled into a tip
        x = math.sin(t) * w / 2
        y = -h * .32 + math.cos(t) * h * .32
        if math.cos(t) > 0:   # lower half: a round belly
            pass
        else:                 # upper half: narrow toward the tip
            k = -math.cos(t)
            x *= (1 - k) ** .8
            y = -h * .32 - k * h * .68
            x += lean * w * k * k
        pts.append((x, y))
    return pts


def diamond(s):
    return [(0, -s), (s * .8, -s * .25), (0, s), (-s * .8, -s * .25)]


def star4(s):
    return [(0, -s), (s * .23, -s * .23), (s, 0), (s * .23, s * .23), (0, s), (-s * .23, s * .23), (-s, 0), (-s * .23, -s * .23)]


def dome(w, h, n=16):
    pts = [(-w / 2, 0)]
    for i in range(1, n):
        t = math.pi * i / n
        pts.append((-math.cos(t) * w / 2, -math.sin(t) * h))
    return pts + [(w / 2, 0)]


CHEST_PARTS = ("Glow", "Rays", "Crate", "Lid", "Gem", "Ice", "Twinkle")
FLAME_PARTS = ("FlameDark", "Ember", "Flame", "FlameIn", "Shard")


def owned(parent, parts):
    return parent.startswith(parts) and not (parts is CHEST_PARTS and parent.startswith("Flame"))


def props_fragment():
    s = []
    # Behind Papo: the light from the chest (a halo, never over his face, «وضع واحد واضح»)
    for i, (d, o) in enumerate([(340, .18), (250, .28), (170, .45), (100, .7)]):
        s.append(ellipse(f"GlowDisc{i}", "Glow", 0, 0, d, d, "#FFF6CF", 800 + i, opacity=o))
    for i in range(10):
        a = math.radians(i * 36)
        a2 = math.radians(i * 36 + 14)
        r = 260
        s.append(blob(f"Ray{i}", "Rays", [(0, 0), (math.cos(a) * r, math.sin(a) * r), (math.cos(a2) * r, math.sin(a2) * r)],
                      "#FFFFFF", 790, opacity=.32))
    # The chest (in front of Papo; its contents are written on screen before it opens)
    s += [rect("CrateBox", "Crate", 0, -62, 220, 124, WOOD, 7000, r=18),
          rect("CrateLine", "Crate", 0, -40, 210, 6, "#8E3B1C", 7001, r=3, stroke=None),
          rect("CrateBandL", "Crate", -92, -62, 34, 124, GOLD, 7002, r=10),
          rect("CrateBandR", "Crate", 92, -62, 34, 124, GOLD, 7002, r=10),
          rect("CrateLock", "Crate", 0, -88, 52, 56, GOLD, 7003, r=12),
          blob("CrateLockGem", "Crate", diamond(13), "#4B3FD8", 7004, stroke="#2E2690", y=-88)]
    # lid: the hinge is at the back-left corner (pivot of the Lid group)
    s += [blob("LidDome", "Lid", [(x + 112, y) for x, y in dome(224, 78)], "#C8763A", 7010, stroke=INK),
          rect("LidCapL", "Lid", 20, -26, 30, 52, GOLD, 7011, r=10),
          rect("LidCapR", "Lid", 204, -26, 30, 52, GOLD, 7011, r=10),
          rect("LidRim", "Lid", 112, -2, 236, 20, GOLD, 7012, r=10)]
    # what was promised flies out: gems and a freeze (fixed, «ممنوع العشوائية»)
    for i, c in enumerate(["#60A5FA", "#93C5FD", "#3B82F6"]):
        s.append(blob(f"Gem{i}Art", f"Gem{i}", diamond(22 - 3 * i), c, 7100 + i, stroke="#1D4ED8"))
    s += [rect("IceArt", "Ice", 0, 0, 40, 40, "#DBF1FF", 7104, r=10, stroke="#38BDF8"),
          rect("IceShine", "Ice", -6, -7, 10, 14, "#FFFFFF", 7105, r=4, stroke=None)]
    for i in range(3):
        s.append(blob(f"Twinkle{i}Art", f"Twinkle{i}", star4(16 - 3 * i), "#FFFFFF", 7110 + i))
    # The flame: dark socket (before), ember, the real flame between the hoodie and the sleeves, so the
    # sleeves wrap in front of it in the hug («الجسم والدراعين قطعة واحدة»)
    s += [blob("FlameDarkArt", "FlameDark", flame_pts(170, 200), "#3A3550", 900),
          ellipse("EmberGlow", "Ember", 0, 0, 120, 120, None, 901, gradient={
              "type": "radial", "stops": [{"color": "#FFE68A", "position": 0}, {"color": "#00FFC93C", "position": 1}]}),
          ellipse("EmberCore", "Ember", 0, 0, 40, 40, "#FFF7D6", 902),
          blob("FlameOuter", "Flame", flame_pts(170, 200), FLAME, 1001.5, stroke="#D96B12"),
          blob("FlameInner", "FlameIn", flame_pts(96, 112, lean=.1), FLAME_IN, 1001.6),
          ellipse("FlameCheek", "FlameIn", 0, -40, 34, 24, "#FFF2C2", 1001.7)]
    for i, c in enumerate([FLAME, FLAME_IN, "#FF7A1A", FLAME_IN, FLAME]):
        s.append(blob(f"Shard{i}Art", f"Shard{i}", diamond(12 - i % 3 * 2), c, 7200 + i))
    return {"sourceWidth": 512, "sourceHeight": 512, "shapes": s}


def prop_groups():
    g = lambda **k: k  # noqa: E731
    out = [g(id="Glow", x=180, y=360, opacity=0), g(id="Rays", x=180, y=360, opacity=0),
           g(id="Crate", x=180, y=486, scaleX=.84, scaleY=.84), g(id="Lid", parent="Crate", x=-112, y=-124),
           g(id="Gem0", x=160, y=390, opacity=0), g(id="Gem1", x=190, y=390, opacity=0),
           g(id="Gem2", x=210, y=390, opacity=0), g(id="Ice", x=180, y=390, opacity=0)]
    for i, (x, y) in enumerate([(84, 150), (430, 110), (446, 300)]):
        out.append(g(id=f"Twinkle{i}", x=x, y=y, opacity=0))
    out += [g(id="FlameDark", x=256, y=470), g(id="Ember", x=256, y=400), g(id="Flame", x=256, y=470, scaleX=0, scaleY=0),
            g(id="FlameIn", parent="Flame", x=4, y=-8)]
    for i in range(5):
        out.append(g(id=f"Shard{i}", x=256, y=380, opacity=0))
    return out


PROP_REST = {
    "Glow.opacity": 0, "Glow.scaleX": 1, "Glow.scaleY": 1, "Rays.opacity": 0, "Rays.rotation": 0,
    "Crate.x": 180, "Crate.y": 486, "Crate.rotation": 0, "Crate.scaleX": .84, "Crate.scaleY": .84,
    "Lid.x": -112, "Lid.y": -124, "Lid.rotation": 0,
    **{f"{n}.opacity": 0 for n in ["Gem0", "Gem1", "Gem2", "Ice", "Twinkle0", "Twinkle1", "Twinkle2"]},
    **{f"{n}.{p}": 1 for n in ["Gem0", "Gem1", "Gem2", "Ice", "Twinkle0", "Twinkle1", "Twinkle2"] for p in ("scaleX", "scaleY")},
    "Gem0.x": 160, "Gem1.x": 190, "Gem2.x": 210, "Ice.x": 180, **{f"{n}.y": 390 for n in ["Gem0", "Gem1", "Gem2", "Ice"]},
    "Gem0.rotation": 0, "Gem1.rotation": 0, "Gem2.rotation": 0, "Ice.rotation": 0,
    "FlameDark.opacity": 1, "Ember.opacity": 1, "Ember.scaleX": 1, "Ember.scaleY": 1,
    "Flame.scaleX": 0, "Flame.scaleY": 0, "Flame.rotation": 0, "FlameIn.scaleX": 1, "FlameIn.scaleY": 1, "FlameIn.x": 4,
    **{f"Shard{i}.{p}": v for i in range(5) for p, v in (("opacity", 0), ("x", 256), ("y", 380), ("rotation", 0))},
}


# ---------------------------------------------------------------- helpers
def root(d, frames):
    """Root position and uniform scale from (frame, x, y, s, easing); squash goes in separately."""
    d["Root.x"] = [(f, x, e) for f, x, _, _, e in frames]
    d["Root.y"] = [(f, y, e) for f, _, y, _, e in frames]


def squash(d, keys):
    """(frame, base scale, squash factor k, easing): scaleY = base*k, scaleX = base/k («الحجم ثابت في العصرة»)."""
    d["Root.scaleX"] = [(f, round(s / k, 4), e) for f, s, k, e in keys]
    d["Root.scaleY"] = [(f, round(s * k, 4), e) for f, s, k, e in keys]


def happy(d, on, off=None, sides=("L", "R")):
    for side in sides:
        if on == 0:   # happy from the first frame (a single key; sorting two frame-0 keys would keep the wrong one)
            d[f"Eye{side}Open.opacity"], d[f"Happy{side}.opacity"] = [(0, 0, "h")], [(0, 1, "h")]
            continue
        d[f"Eye{side}Open.opacity"] = [(0, 1, "h"), (on, 0, "h")] + ([(off, 1, "h")] if off else [])
        d[f"Happy{side}.opacity"] = [(0, 0, "h"), (on, 1, "h")] + ([(off, 0, "h")] if off else [])


def breathe(d, period, dur, amp=.014):
    """Moving hold («مفيش وقفة ميتة»): a chest-mesh breath 1-3%."""
    n = max(1, round(dur / period))
    p = dur / n
    kf = []
    for i in range(n):
        kf += [(round(i * p), 1, "io"), (round(i * p + p / 2), 1 + amp, "io")]
    d["Body.scaleY"] = kf + [(dur, 1, "h")]
    d["Body.scaleX"] = [(f, round(1 - (v - 1) * .5, 4), e) for f, v, e in d["Body.scaleY"]]


# ---------------------------------------------------------------- chest
CS = .5          # Papo stands behind the chest, a little smaller
CX, CY = 352, 452       # Papo stands beside the chest, so the lid and the gems never cross his face


def chest_wait():
    L = 120
    a = {}
    squash(a, [(0, CS, 1, "h"), (L, CS, 1, "h")])
    root(a, [(0, CX, CY, CS, "h")])
    breathe(a, 160, L)  # will be cut by L; a calm 1.3 s breath
    a["Head.rotation"] = [(0, -3, "io"), (60, -1, "io"), (120, -3, "h")]
    a["IrisL.y"] = [(0, 8, "h")]
    a["IrisR.y"] = [(0, 8, "h")]
    a["IrisL.x"] = [(0, -2, "h")]
    a["IrisR.x"] = [(0, -2, "h")]
    a["BrowL.y"] = [(0, -172, "io"), (60, -176, "io"), (120, -172, "h")]
    a["BrowR.y"] = lag(a["BrowL.y"], 4, 1, loop=L)
    tail(a, [(0, -4, "io"), (30, 18, "io"), (60, -4, "io"), (90, 18, "io"), (120, -4, "h")], loop=L)  # excited 0.5 s wag
    ears(a, [(0, 6, "io"), (40, 10, "io"), (80, 4, "io"), (120, 6, "h")], loop=L)
    lids(a, 70)
    # the chest bobs: anticipation squash, small hop on an arc, landing squash («تحضير عكس الحركة»)
    a["Crate.scaleY"] = [(0, 1, "io"), (40, 1, "io"), (52, .9, "o"), (60, 1.06, "io"), (74, 1, "i"), (80, .93, "o"), (88, 1.02, "io"), (96, 1, "h"), (120, 1, "h")]
    a["Crate.scaleX"] = [(f, round(1 / v, 4), e) for f, v, e in a["Crate.scaleY"]]
    a["Crate.y"] = [(0, 486, "h"), (52, 486, "o"), (66, 462, "i"), (80, 486, "h"), (120, 486, "h")]
    a["Crate.rotation"] = [(0, 0, "h"), (52, 0, "o"), (62, -4, "io"), (72, 3, "i"), (80, 0, "h"), (120, 0, "h")]
    a["Lid.rotation"] = [(0, 0, "h"), (56, 0, "o"), (64, -6, "io"), (80, 0, "o"), (86, -2, "io"), (92, 0, "h")]
    return a, L


def chest_open():
    D = 150
    a = {}
    # Papo: lean in (anticipation) -> surprise when the lid pops -> jump «تا-دا» -> land -> proud
    squash(a, [(0, CS, 1, "io"), (12, CS, .9, "o"), (40, CS, .92, "o"), (46, CS, 1.08, "io"), (58, CS, 1, "h"),
               (72, CS, 1, "i"), (84, CS, .86, "o"), (92, CS, 1.05, "io"), (100, CS, .98, "io"), (108, CS, 1, "h"), (D, CS, 1, "h")])
    root(a, [(0, CX, CY, CS, "io"), (12, CX, CY + 4, CS, "h"), (46, CX, CY + 4, CS, "o"), (62, CX - 6, CY - 46, CS, "io"),
             (72, CX - 4, CY - 50, CS, "i"), (84, CX, CY, CS, "h"), (D, CX, CY, CS, "h")])
    a["Root.rotation"] = [(0, 0, "h"), (46, 0, "io"), (60, -3, "io"), (74, 2, "io"), (86, 0, "h")]
    a["Head.rotation"] = [(0, -3, "io"), (12, -6, "h"), (40, -6, "o"), (50, 3, "io"), (66, -2, "io"), (90, 2, "io"), (104, 0, "h"), (D, 0, "h")]
    a["IrisL.y"] = [(0, 8, "h"), (36, 8, "io"), (44, -6, "h"), (70, -6, "io"), (78, 0, "h")]   # eyes lead the head
    a["IrisR.y"] = lag(a["IrisL.y"], 1, 1)
    a["BrowL.y"] = [(0, -172, "h"), (38, -172, "o"), (44, -192, "h"), (60, -192, "io"), (70, -176, "h")]
    a["BrowR.y"] = lag(a["BrowL.y"], 2, .99)
    a["Mouth.scaleY"] = [(0, 1, "h"), (40, .6, "o"), (46, 1.25, "h"), (64, 1.25, "io"), (72, 1, "h")]
    a["MouthO.opacity"] = [(0, 0, "h"), (42, 1, "h"), (68, 0, "h")]
    a["MouthSmile.opacity"] = [(0, 1, "h"), (42, 0, "h"), (68, 1, "h")]
    happy(a, 66)
    for side in ("L", "R"):
        a[f"Blush{side}.opacity"] = [(0, 0, "h"), (90, 0, "o"), (100, 1, "h")]
    lids(a, 30)
    ears(a, [(0, 6, "io"), (12, -4, "o"), (42, 14, "io"), (48, 6, "io"), (56, 10, "h"), (64, 10, "i"), (84, -14, "o"),
             (92, 8, "io"), (100, -4, "io"), (110, 2, "io"), (120, 0, "h")], df=4)
    a["EarL.scaleY"] = [(0, 1, "h"), (40, 1, "o"), (46, 1.12, "io"), (56, 1, "h")]
    a["EarR.scaleY"] = lag(a["EarL.scaleY"], 3, 1)
    tail(a, [(0, -4, "io"), (12, -16, "io"), (46, 28, "io"), (56, -14, "io"), (66, 24, "io"), (76, -12, "io"),
             (86, 20, "io"), (96, -8, "io"), (106, 12, "io"), (120, -4, "h")])
    pair(a, "ArmL.rotation", "ArmR.rotation",
         [(0, 0, "io"), (44, 0, "io"), (50, -12, "o"), (64, 146, "io"), (76, 152, "io"), (84, 130, "i"), (96, 96, "o"),
          (108, 118, "io"), (120, 112, "h")], df=5, k=.88)
    # the chest: squash -> three shakes that shrink -> lid pops on an arc -> settles («الوصول بـ overshoot»)
    a["Crate.scaleY"] = [(0, 1, "io"), (12, .88, "io"), (38, .9, "o"), (44, 1.08, "io"), (52, .97, "io"), (60, 1, "h"), (D, 1, "h")]
    a["Crate.scaleX"] = [(f, round(1 / v, 4), e) for f, v, e in a["Crate.scaleY"]]
    a["Crate.rotation"] = [(0, 0, "h"), (12, 0, "io"), (18, -8, "io"), (24, 7, "io"), (30, -5, "io"), (35, 3, "io"), (40, 0, "h")]
    a["Lid.y"] = [(0, -124, "h"), (40, -124, "o"), (50, -226, "i"), (62, -146, "o"), (70, -160, "io"), (78, -154, "h"), (D, -154, "h")]
    a["Lid.x"] = [(0, -112, "h"), (40, -112, "o"), (62, -152, "io"), (72, -148, "h")]          # up, then down to the left: an arc
    a["Lid.rotation"] = [(0, 0, "h"), (40, 0, "o"), (56, -30, "io"), (64, -46, "io"), (72, -38, "io"), (80, -41, "h")]
    # light behind Papo: halo + slow constant spin (linear is fine for a steady spin, «مفيش حركة linear»)
    a["Glow.opacity"] = [(0, 0, "h"), (42, 0, "o"), (54, 1, "h")]
    for p in ("scaleX", "scaleY"):
        a[f"Glow.{p}"] = [(0, .3, "h"), (42, .3, "o"), (56, 1.1, "io"), (68, 1, "h")]
    a["Rays.opacity"] = [(0, 0, "h"), (44, 0, "o"), (60, 1, "h")]
    a["Rays.rotation"] = [(0, 0, "l"), (D, 30, "h")]
    # the promised contents fly out on arcs to the sides, never over the face
    paths = {"Gem0": ((160, 380), (70, 200), (56, 252)), "Gem1": ((190, 380), (250, 96), (262, 128)),
             "Ice": ((180, 380), (150, 70), (146, 104)), "Gem2": ((210, 380), (60, 110), (74, 152))}
    for j, (n, ((x0, y0), (x1, y1), (x2, y2))) in enumerate(paths.items()):
        t0 = 48 + 5 * j
        a[f"{n}.opacity"] = [(0, 0, "h"), (t0, 0, "o"), (t0 + 4, 1, "h")]
        a[f"{n}.x"] = [(0, x0, "h"), (t0, x0, "o"), (t0 + 26, x2, "io"), (D, x2, "h")]
        a[f"{n}.y"] = [(0, y0, "h"), (t0, y0, "o"), (t0 + 16, y1, "io"), (t0 + 30, y2, "io"), (D, y2, "h")]   # rise, then fall a bit: an arc
        for p in ("scaleX", "scaleY"):
            a[f"{n}.{p}"] = [(0, .3, "h"), (t0, .3, "b"), (t0 + 14, 1.15, "io"), (t0 + 24, 1, "h")]
        a[f"{n}.rotation"] = [(0, 0, "h"), (t0, 0, "o"), (t0 + 30, (-1) ** j * 200, "o"), (t0 + 40, (-1) ** j * 180, "h")]
    for i in range(3):
        d = 70 + 9 * i
        a[f"Twinkle{i}.opacity"] = [(0, 0, "h"), (d, 0, "o"), (d + 6, 1, "h")]
        for p in ("scaleX", "scaleY"):
            a[f"Twinkle{i}.{p}"] = [(0, .2, "h"), (d, .2, "b"), (d + 12, 1, "h")]
    return a, D


def chest_opened():
    """Moving hold after the open: Papo proud and breathing, light spinning, gems floating."""
    L = 240
    a = {}
    squash(a, [(0, CS, 1, "h"), (L, CS, 1, "h")])
    root(a, [(0, CX, CY, CS, "h")])
    breathe(a, 120, L)
    happy(a, 0)
    for side in ("L", "R"):
        a[f"Blush{side}.opacity"] = [(0, 1, "h")]
    a["Head.rotation"] = [(0, 0, "io"), (110, 2, "io"), (180, -1, "io"), (240, 0, "h")]
    tail(a, [(0, -4, "io"), (40, 14, "io"), (80, -4, "io"), (120, 14, "io"), (160, -4, "io"), (200, 12, "io"), (240, -4, "h")], loop=L)
    ears(a, [(0, 0, "io"), (90, -3, "io"), (170, 2, "io"), (240, 0, "h")], loop=L)
    pair(a, "ArmL.rotation", "ArmR.rotation", [(0, 112, "io"), (120, 106, "io"), (240, 112, "h")], df=6, k=.88, mir=True)
    a["ArmR.rotation"] = lag(a["ArmL.rotation"], 6, -.88, loop=L)
    a["Glow.opacity"] = [(0, 1, "h")]
    for p in ("scaleX", "scaleY"):
        a[f"Glow.{p}"] = [(0, 1, "io"), (120, 1.05, "io"), (240, 1, "h")]
    a["Rays.opacity"] = [(0, 1, "h")]
    a["Rays.rotation"] = [(0, 30, "l"), (L, 78, "h")]
    a["Lid.y"] = [(0, -154, "h")]
    a["Lid.x"] = [(0, -148, "h")]
    a["Lid.rotation"] = [(0, -41, "h")]
    ends = {"Gem0": (56, 252), "Gem1": (262, 128), "Ice": (146, 104), "Gem2": (74, 152)}
    for j, (n, (x, y)) in enumerate(ends.items()):
        off = 30 * j
        a[f"{n}.opacity"] = [(0, 1, "h")]
        a[f"{n}.x"] = [(0, x, "h")]
        a[f"{n}.y"] = lag([(0, y, "io"), (120, y - 8, "io"), (240, y, "h")], off, 1, loop=L)
        a[f"{n}.rotation"] = [(0, (-1) ** j * 180, "h")]
    for i in range(3):
        a[f"Twinkle{i}.opacity"] = lag([(0, .3, "io"), (60, 1, "io"), (120, .3, "h"), (240, .3, "h")], 50 * i, 1, loop=L)
    lids(a, 60, 200, 214)
    return a, L


# ---------------------------------------------------------------- flame
FS = .56
FX, FY = 286, 500


def flame_wait():
    """Only the ember moves: the one thing that draws the eye («وضع واحد واضح»). Papo is not on screen yet."""
    L = 100
    a = {}
    squash(a, [(0, FS, 1, "h")])
    root(a, [(0, FX, 980, FS, "h")])
    a["ShadowG.opacity"] = [(0, 0, "h")]
    for p in ("scaleX", "scaleY"):
        a[f"Ember.{p}"] = [(0, 1, "io"), (50, 1.12, "io"), (100, 1, "h")]
    a["Ember.opacity"] = [(0, .85, "io"), (50, 1, "io"), (100, .85, "h")]
    a["FlameDark.opacity"] = [(0, 1, "h")]
    return a, L


def flame_light():
    D = 156
    a = {}
    # the ember winds up, the flame bursts with an overshoot, shards fly on arcs
    for p, (lo, hi) in (("scaleX", (1.2, .7)), ("scaleY", (.8, 1.3))):
        a[f"Ember.{p}"] = [(0, 1, "io"), (12, lo, "i"), (20, hi, "h")]
    a["Ember.opacity"] = [(0, 1, "h"), (18, 1, "i"), (24, 0, "h")]
    a["FlameDark.opacity"] = [(0, 1, "h"), (18, 1, "o"), (26, 0, "h")]
    a["Flame.scaleY"] = [(0, 0, "h"), (18, 0, "o"), (28, 1.18, "io"), (36, .92, "io"), (44, 1.04, "io"), (52, 1, "h"),
                         (70, 1, "io"), (84, 1.04, "io"), (100, .98, "io"), (116, 1.03, "io"), (D, 1, "h")]
    a["Flame.scaleX"] = [(0, 0, "h"), (18, 0, "o"), (28, .86, "io"), (36, 1.09, "io"), (44, .97, "io"), (52, 1, "h"),
                         (70, 1, "io"), (84, .97, "io"), (100, 1.02, "io"), (116, .98, "io"), (D, 1, "h")]
    a["Flame.rotation"] = [(0, 0, "h"), (28, 0, "io"), (40, -4, "io"), (56, 3, "io"), (76, -2, "io"), (96, 2, "io"), (D, 0, "h")]
    a["FlameIn.scaleY"] = lag([(0, 1, "io"), (40, 1.1, "io"), (70, .94, "io"), (100, 1.06, "io"), (130, 1, "h"), (D, 1, "h")], 8, 1)
    a["FlameIn.x"] = [(0, 4, "h"), (36, 4, "io"), (56, -4, "io"), (86, 6, "io"), (D, 4, "h")]
    for i, (dx, top, rot) in enumerate([(-150, 190, -160), (140, 210, 180), (-70, 120, -90), (90, 130, 120), (-10, 90, 60)]):
        t0 = 20 + 2 * i
        a[f"Shard{i}.opacity"] = [(0, 0, "h"), (t0, 0, "o"), (t0 + 3, 1, "h"), (t0 + 26, 1, "i"), (t0 + 38, 0, "h")]
        a[f"Shard{i}.x"] = [(0, 256, "h"), (t0, 256, "o"), (t0 + 38, 256 + dx, "h")]
        a[f"Shard{i}.y"] = [(0, 380, "h"), (t0, 380, "o"), (t0 + 18, top, "i"), (t0 + 38, top + 70, "h")]   # up then falling: an arc
        a[f"Shard{i}.rotation"] = [(0, 0, "h"), (t0, 0, "o"), (t0 + 38, rot, "h")]
    # Papo rises from below on an arc, sees the flame, then hugs it (sleeves wrap in front of it)
    squash(a, [(0, FS, 1, "h"), (52, FS, 1, "o"), (66, FS, 1.07, "io"), (78, FS, .9, "o"), (86, FS, 1.04, "io"), (96, FS, 1, "h"),
               (110, FS, 1, "io"), (118, FS, .95, "io"), (128, FS, 1, "h"), (D, FS, 1, "h")])
    root(a, [(0, FX + 40, 980, FS, "h"), (52, FX + 40, 980, FS, "o"), (68, FX + 6, 470, FS, "io"), (78, FX, FY, FS, "h"), (D, FX, FY, FS, "h")])
    a["Root.rotation"] = [(0, 0, "h"), (52, 6, "o"), (70, -3, "io"), (82, 0, "h"), (104, 0, "io"), (116, -5, "io"), (130, -4, "h")]
    a["ShadowG.opacity"] = [(0, 0, "h"), (68, 0, "o"), (78, 1, "h")]
    a["ShadowG.x"] = [(0, FX, "h")]
    a["Head.rotation"] = [(0, 0, "h"), (78, 0, "io"), (88, -4, "h"), (106, -4, "io"), (118, -9, "io"), (126, -7, "h"), (D, -7, "h")]
    a["IrisL.x"] = [(0, 0, "h"), (80, 0, "io"), (86, -8, "h")]   # eyes to the flame before the head
    a["IrisR.x"] = a["IrisL.x"]
    a["IrisL.y"] = [(0, 0, "h"), (80, 0, "io"), (86, 8, "h")]
    a["IrisR.y"] = a["IrisL.y"]
    a["BrowL.y"] = [(0, -166, "h"), (80, -166, "o"), (86, -184, "h"), (100, -184, "io"), (108, -170, "h")]
    a["BrowR.y"] = lag(a["BrowL.y"], 2, .99)
    a["MouthO.opacity"] = [(0, 0, "h"), (84, 1, "h"), (104, 0, "h")]
    a["MouthSmile.opacity"] = [(0, 1, "h"), (84, 0, "h"), (104, 1, "h")]
    a["Mouth.scaleY"] = [(0, 1, "h"), (84, .7, "o"), (88, 1.15, "h"), (100, 1.15, "io"), (106, 1, "h")]
    happy(a, 110)
    for side in ("L", "R"):
        a[f"Blush{side}.opacity"] = [(0, 0, "h"), (112, 0, "o"), (122, 1, "h")]
    lids(a, 86)                       # blink on the head turn
    ears(a, [(0, -14, "h"), (56, -14, "o"), (68, 10, "io"), (76, -6, "io"), (84, 14, "io"), (92, 8, "h"), (108, 8, "io"),
             (120, -8, "io"), (130, -4, "io"), (140, -6, "h")], df=5)
    tail(a, [(0, -4, "h"), (70, -4, "io"), (80, 20, "io"), (90, -10, "io"), (100, 18, "io"), (110, -8, "io"), (122, 14, "io"),
             (134, -6, "io"), (146, 8, "io"), (D, -4, "h")])
    # sleeves: down -> open a little (anticipation) -> wrap in front of the flame, the far one 5 frames later
    pair(a, "ArmL.rotation", "ArmR.rotation",
         [(0, 0, "h"), (96, 0, "io"), (106, 22, "io"), (120, -62, "io"), (128, -54, "io"), (136, -58, "h"), (D, -58, "h")], df=5, k=.86)
    for i, (x, d) in enumerate([(64, 0), (448, 10), (120, 20)]):
        y0 = (170, 150, 90)[i]
        a[f"Heart{i}.opacity"] = [(0, 0, "h"), (118 + d, 0, "o"), (124 + d, 1, "h")]
        a[f"Heart{i}.y"] = [(0, y0, "h"), (118 + d, y0, "o"), (D, y0 - 40 + d, "h")]
        for p in ("scaleX", "scaleY"):
            a[f"Heart{i}.{p}"] = [(0, .2, "h"), (118 + d, .2, "b"), (130 + d, 1, "h")]
    return a, D


def flame_lit():
    L = 240
    a = {}
    squash(a, [(0, FS, 1, "h")])
    root(a, [(0, FX, FY, FS, "h")])
    a["Root.rotation"] = [(0, -4, "io"), (120, -5, "io"), (240, -4, "h")]
    a["ShadowG.x"] = [(0, FX, "h")]
    breathe(a, 120, L)
    happy(a, 0)
    for side in ("L", "R"):
        a[f"Blush{side}.opacity"] = [(0, 1, "h")]
    a["Head.rotation"] = [(0, -7, "io"), (100, -9, "io"), (180, -6, "io"), (240, -7, "h")]
    tail(a, [(0, -4, "io"), (60, 12, "io"), (120, -4, "io"), (180, 10, "io"), (240, -4, "h")], loop=L)
    ears(a, [(0, -6, "io"), (80, -9, "io"), (170, -4, "io"), (240, -6, "h")], loop=L)
    a["ArmL.rotation"] = [(0, -58, "io"), (120, -61, "io"), (240, -58, "h")]
    a["ArmR.rotation"] = lag(a["ArmL.rotation"], 7, -.86, loop=L)
    # the flame keeps breathing in uneven layers («طبقات اللوب بفترات مختلفة»)
    a["Flame.scaleY"] = [(0, 1, "io"), (48, 1.04, "io"), (80, .98, "io"), (130, 1.05, "io"), (190, .99, "io"), (240, 1, "h")]
    a["Flame.scaleX"] = [(f, round(1 / v, 4), e) for f, v, e in a["Flame.scaleY"]]
    a["Flame.rotation"] = [(0, 0, "io"), (60, -2, "io"), (150, 2, "io"), (240, 0, "h")]
    a["FlameIn.scaleY"] = [(0, 1, "io"), (34, 1.08, "io"), (70, .95, "io"), (110, 1.06, "io"), (160, .96, "io"), (200, 1.05, "io"), (240, 1, "h")]
    a["FlameIn.x"] = [(0, 4, "io"), (80, -3, "io"), (160, 6, "io"), (240, 4, "h")]
    a["FlameDark.opacity"] = [(0, 0, "h")]
    a["Ember.opacity"] = [(0, 0, "h")]
    lids(a, 90, 196, 210)
    return a, L


# ---------------------------------------------------------------- bird (a small friend beside the path)
def bird_scene():
    """A sparrow in Papo's palette: pecks twice, hops in place, tilts its head at the learner, blinks. 4.4 s loop."""
    g = lambda **k: k  # noqa: E731
    groups = [g(id="BirdShadow", x=284, y=452, scaleX=1.5, scaleY=1.5), g(id="Bird", x=284, y=440, scaleX=1.6, scaleY=1.6), g(id="BirdBody", parent="Bird", x=0, y=0),
              g(id="BirdHead", parent="BirdBody", x=36, y=-118), g(id="BirdWing", parent="BirdBody", x=-14, y=-70),
              g(id="BirdTail", parent="BirdBody", x=-88, y=-60), g(id="BirdEye", parent="BirdHead", x=18, y=-8)]
    s = [ellipse("BShadow", "BirdShadow", 0, 0, 170, 22, "#2A1F5C", 1, opacity=.14),
         blob("BTail", "BirdTail", [(0, 0), (-70, -40), (-62, 6)], "#5B4BD6", 2, stroke="#2E2690"),
         ellipse("BBody", "BirdBody", 0, -64, 190, 140, "#7C6CF0", 3),
         ellipse("BBelly", "BirdBody", 22, -46, 120, 90, "#E8E3FF", 4),
         blob("BWing", "BirdWing", [(-50, -16), (30, -26), (40, 6), (-24, 30)], "#5B4BD6", 5, stroke="#2E2690"),
         ellipse("BLegL", "Bird", -14, 4, 10, 30, "#F28C28", 0), ellipse("BLegR", "Bird", 20, 4, 10, 30, "#F28C28", 0),
         ellipse("BHead", "BirdHead", 0, 0, 104, 96, "#7C6CF0", 6),
         blob("BBeak", "BirdHead", [(44, -6), (82, 6), (44, 18)], "#F5C542", 7, stroke="#D96B12"),
         ellipse("BCheek", "BirdHead", 26, 18, 22, 14, "#FFB4C8", 7, opacity=.8),
         ellipse("BEyeW", "BirdEye", 0, 0, 30, 34, "#FFFFFF", 8), ellipse("BEyeP", "BirdEye", 4, 2, 16, 20, "#1E1B2E", 9),
         ellipse("BEyeS", "BirdEye", 8, -4, 6, 6, "#FFFFFF", 10)]
    for sh in s:
        sh.pop("z", None)
    L = 264
    t = {}
    # peck, peck: the head dips on an arc with a small wind-up; body tilts with it
    t["BirdHead.rotation"] = [(0, 0, "io"), (20, -6, "i"), (30, 28, "o"), (40, 0, "io"), (52, -4, "i"), (62, 30, "o"), (74, 0, "io"),
                              (170, 0, "io"), (180, -14, "io"), (226, -14, "io"), (236, 0, "h"), (L, 0, "h")]
    t["BirdBody.rotation"] = lag([(0, 0, "io"), (20, -2, "i"), (30, 10, "o"), (40, 0, "io"), (52, -2, "i"), (62, 11, "o"), (74, 0, "h"), (L, 0, "h")], 3, 1)
    # hop on an arc: squash -> up -> land -> squash
    t["Bird.y"] = [(0, 440, "h"), (104, 440, "o"), (120, 370, "i"), (136, 440, "h"), (L, 440, "h")]   # a hop in place: no backwards walking
    t["BirdBody.scaleY"] = [(0, 1, "io"), (92, 1, "io"), (104, .86, "o"), (112, 1.08, "io"), (128, 1, "i"), (136, .9, "o"), (144, 1.03, "io"), (152, 1, "h"),
                            (200, 1, "io"), (210, .96, "io"), (226, 1, "h"), (L, 1, "h")]
    t["BirdBody.scaleX"] = [(f, round(1 / v, 4), e) for f, v, e in t["BirdBody.scaleY"]]
    t["BirdWing.rotation"] = lag([(0, 0, "io"), (104, 0, "o"), (110, -26, "io"), (118, 10, "io"), (126, -14, "io"), (136, 0, "h"), (L, 0, "h")], 3, 1)
    t["BirdTail.rotation"] = lag([(0, 0, "io"), (40, 8, "io"), (74, -4, "io"), (104, 0, "o"), (112, 14, "io"), (124, -10, "io"), (140, 4, "io"),
                                  (156, 0, "h"), (L, 0, "h")], 6, 1)
    t["BirdShadow.scaleX"] = [(0, 1.5, "h"), (104, 1.5, "o"), (120, 1.05, "i"), (136, 1.5, "h"), (L, 1.5, "h")]
    t["BirdEye.scaleY"] = [(0, 1, "h"), (156, 1, "i"), (161, .1, "h"), (163, .1, "o"), (170, 1, "h"), (240, 1, "i"), (245, .1, "h"),
                           (247, .1, "o"), (254, 1, "h"), (L, 1, "h")]
    anim = {"name": "hop", "fps": 60, "duration": L, "loop": "loop", "tracks": []}
    for k, kf in t.items():
        tg, p = k.split(".")
        kf = v5.no_pop(sorted(kf)) if p != "opacity" else sorted(kf)
        anim["tracks"].append({"target": tg, "property": p, "keyframes": v5.arriving(kf)})
    return {"artboard": {"name": "Papo", "width": 512, "height": 512}, "groups": groups, "shapes": s,
            "animations": [anim], "stateMachine": {"name": "Main", "inputs": [], "states": [{"name": "hop", "animation": "hop"}],
                                                  "transitions": [{"from": "entry", "to": "hop"}]}}


# ---------------------------------------------------------------- build
def build(name, parts, first_loop, oneshot, last_loop, own):
    rig = json.loads(subprocess.check_output([sys.executable, str(ROOT / "tools/brand/build_papo_v5_rig.py")], text=True))
    rig["groups"] = rig["groups"] + [g for g in prop_groups() if owned(g["id"], own)]
    frag = props_fragment()
    frag["shapes"] = [sh for sh in frag["shapes"] if owned(sh["parent"], own)]
    (SRC / f"props_{name}.fragment.json").write_text(json.dumps(frag, separators=(",", ":")), encoding="utf8")
    rest = {**v5.REST, **{k: v for k, v in PROP_REST.items() if owned(k.split(".")[0], own)}}
    anims = []
    for aname, (a, dur, lp) in parts.items():
        a = dict(a)
        flat = a.get("Root.scaleX") == a.get("Root.scaleY")   # no squash: keep the uniform scale out of the chest mesh
        keep = {k: a.pop(k) for k in ("Root.scaleX", "Root.scaleY")} if flat else {}
        conv = v5.convert(a, dur, lp == "loop")
        conv.update(keep)
        anims.append({"name": aname, "fps": 60, "duration": dur, "loop": lp, "tracks": v5.tracks(conv, dur, False)})
    used = {(t["target"], t["property"]) for an in anims for t in an["tracks"]}
    for an in anims:   # every state starts from the same rest values for anything another state moves
        have = {(t["target"], t["property"]) for t in an["tracks"]}
        for k, v in rest.items():
            tp = tuple(k.split("."))
            if tp in used and tp not in have:
                if tp[1] == "rotation" and tp[0] in v5.LINK_ROT:
                    v = round(v - v5.LINK_ROT[tp[0]], 3)
                an["tracks"].append({"target": tp[0], "property": tp[1], "keyframes": [{"frame": 0, "value": v}]})
    dur_ms = round(parts[oneshot][1] / 60 * 1000)
    sm = {"name": "Main", "inputs": [{"name": "go", "type": "bool"}],
          "states": [{"name": n, "animation": n} for n in parts],
          "transitions": [{"from": "entry", "to": first_loop},
                          {"from": first_loop, "to": oneshot, "condition": {"input": "go", "value": True}, "duration": 120},
                          {"from": oneshot, "to": last_loop, "exitTimeMs": dur_ms, "duration": 0}]}
    scene = {"artboard": {"name": "Papo", "width": 512, "height": 512}, **rig,
             "imports": [{"spec": str(SRC / "v5_face.fragment.json").replace("\\", "/"), "x": 0, "y": 0, "scale": 1},
                         {"spec": str(SRC / f"props_{name}.fragment.json").replace("\\", "/"), "x": 0, "y": 0, "scale": 1}],
             "animations": anims, "stateMachine": sm}
    p = SRC / f"papo_{name}.scene.json"
    p.write_text(json.dumps(scene, separators=(",", ":")), encoding="utf8")
    print(p.name, p.stat().st_size)


def main():
    cw, cwl = chest_wait()
    co, col = chest_open()
    cd, cdl = chest_opened()
    build("chest", {"wait": (cw, cwl, "loop"), "open": (co, col, "oneShot"), "opened": (cd, cdl, "loop")}, "wait", "open", "opened", CHEST_PARTS)
    fw, fwl = flame_wait()
    fl, fll = flame_light()
    ft, ftl = flame_lit()
    build("flame", {"wait": (fw, fwl, "loop"), "light": (fl, fll, "oneShot"), "lit": (ft, ftl, "loop")}, "wait", "light", "lit", FLAME_PARTS)
    b = SRC / "papo_bird.scene.json"
    b.write_text(json.dumps(bird_scene(), separators=(",", ":")), encoding="utf8")
    print(b.name, b.stat().st_size)


if __name__ == "__main__":
    main()

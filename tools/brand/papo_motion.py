"""Beat data (timings and poses) for every Papo scene, written for the old v3 rig (papo_v3.riv, removed).
tools/brand/papo_motion_v5.py maps it onto the v5 rig; edit beats here, rig mapping there.

Original notes: motion data for rive/papo-wolf/papo_v3.riv, in a compact form.

Run from the project root:  python tools/brand/papo_v2_motion.py
Writes rive/papo-wolf/src/papo_v3.scene.json: the full riv_create scene
(groups from build_papo_rig_art.py + art fragment import + animations + state
machine). Each track is "target.property": [(frame, value, easing), ...].
Easing codes: io ease-in-out, i ease-in, o ease-out, h hold, l linear, b ease-out-back.
Timings per beat are explained in rive/papo-wolf/README.md.

After riv_create, these fixes were applied with riv_edit (fold them in here on the next rebuild):
- hug: hearts moved to the corners (Heart0 x64 y170->70, Heart1 x448 y150->50, Heart2 x120 y90->20).
- hug/celebrate: ears get scaleX 0.88-0.89 while their scaleY stretches (volume kept); idle pins EarL/EarR scaleX = 1.
- celebrate: jump apex lowered to Root.y 446/442 (ears stayed inside the artboard); sound rings rise y190->70,
  opacity 0.55/0.45/0.35, and end by frames 52/56/60.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "rive" / "papo-wolf" / "src"
EASE = {"io": "ease-in-out", "i": "ease-in", "o": "ease-out", "h": "hold", "l": "linear", "b": "ease-out-back"}

REST = {
    "Root.x": 256, "Root.y": 492, "Root.scaleX": .64, "Root.scaleY": .64, "Root.rotation": 0,
    "Body.y": -110, "Body.rotation": 0, "Body.scaleX": 1, "Body.scaleY": 1,
    "Head.y": -182, "Head.rotation": 0, "Face.x": 0, "Face.y": 0,
    "EarL.rotation": 0, "EarR.rotation": 0, "EarL.scaleY": 1, "EarR.scaleY": 1,
    "TailPivot.rotation": -4, "TailTip.rotation": 0, "TailPivot.x": 112, "TailPivot.y": 66,
    "LidL.y": -110, "LidR.y": -110, "IrisL.x": 0, "IrisR.x": 0, "IrisL.y": 0, "IrisR.y": 0,
    "EyeLOpen.opacity": 1, "EyeROpen.opacity": 1, "HappyL.opacity": 0, "HappyR.opacity": 0,
    "BrowL.y": -166, "BrowR.y": -166, "BrowL.rotation": 0, "BrowR.rotation": 0,
    "Mouth.scaleY": 1, "MouthSmile.opacity": 1, "MouthSmile.scaleY": 1, "MouthO.opacity": 0, "MouthClosed.opacity": 0,
    "BlushL.opacity": 0, "BlushR.opacity": 0,
    "ArmL.rotation": 0, "ArmR.rotation": 0, "ArmL.scaleX": 1, "ArmL.scaleY": 1, "ArmR.scaleX": 1, "ArmR.scaleY": 1,
    "LegL.y": -90, "LegR.y": -90, "LegL.scaleX": 1, "LegL.scaleY": 1, "LegR.scaleX": 1, "LegR.scaleY": 1,
    "ShadowG.x": 256, "ShadowG.y": 494, "ShadowG.scaleX": 1, "ShadowG.scaleY": 1, "ShadowG.opacity": 1,
    **{f"{g}.opacity": 0 for g in ["Heart0", "Heart1", "Heart2", "Spark0", "Spark1", "Spark2", "Spark3", "Ring0", "Ring1", "Ring2"]},
}


def mirror(track, k=-1):
    return [(f, v * k, e) for f, v, e in track]


def both(d, a, b, track, mir=False):
    d[a] = track
    d[b] = mirror(track) if mir else list(track)


def shift(track, df):
    return [(f + df, v, e) for f, v, e in track]


# ---------------------------------------------------------------- helpers (rules «الديل موجة», «مفيش توأمة», «الرمشة مظبوطة»)
def value_at(track, t):
    for (f0, v0, _), (f1, v1, _) in zip(track, track[1:]):
        if f0 <= t <= f1:
            return v0 + (v1 - v0) * (t - f0) / max(f1 - f0, 1)
    return track[-1][1]


def lag(track, df, k=1.0, loop=None):
    """Same motion df frames later and k times bigger. In a loop the keys wrap around seamlessly."""
    if loop:
        body = [(f, v, e) for f, v, e in track if f < loop]
        keys = sorted(((f + df) % loop, v * k, e) for f, v, e in body)
        edge = value_at(track, loop - df) * k
        keys = [x for x in keys if 0 < x[0] < loop]
        return [(0, edge, "io")] + keys + [(loop, edge, "io")]
    out = [(f + df, v * k, e) for f, v, e in track]
    return [(0, out[0][1], "h")] + out


def tail(d, base, loop=None, df=8, k=1.5):
    d["TailPivot.rotation"] = base
    rest = -4
    d["TailTip.rotation"] = lag([(f, (v - rest), e) for f, v, e in base], df, k, loop)


def ears(d, left, df=6, k=-0.8, loop=None):
    d["EarL.rotation"] = left
    d["EarR.rotation"] = lag(left, df, k, loop)


def blink(at, closed=50):
    """5 frames closing, 2 closed, 7 opening (60 fps)."""
    return [(at, -110, "i"), (at + 5, closed, "h"), (at + 7, closed, "o"), (at + 14, -110, "h")]


def blinks(*ats):
    kf = [(0, -110, "h")]
    for a in ats:
        kf += blink(a)
    return kf


def lids(d, *ats, df=1):
    d["LidL.y"] = blinks(*ats)
    d["LidR.y"] = blinks(*[a + df for a in ats])


def pair(d, a, b, track, mir=True, df=5, k=0.85):
    d[a] = track
    d[b] = lag(track, df, -k if mir else k)


# ---------------------------------------------------------------- idle (6 s loop; layers with different periods)
L = 360
idle = {
    "Body.scaleY": [(0, 1, "io"), (100, 1.018, "io"), (200, 1, "io"), (290, 1.014, "io"), (360, 1, "h")],
    "Body.scaleX": [(0, 1, "io"), (100, .992, "io"), (200, 1, "io"), (290, .994, "io"), (360, 1, "h")],
    "Head.y": [(0, -182, "io"), (108, -186, "io"), (208, -182, "io"), (298, -185, "io"), (360, -182, "h")],
    "Head.rotation": [(0, 0, "io"), (150, 2, "io"), (270, -1, "io"), (360, 0, "h")],
    "ArmL.rotation": [(0, 0, "io"), (110, -2, "io"), (220, 0, "io"), (300, -1.5, "io"), (360, 0, "h")],
    "ArmR.rotation": [(0, 0, "io"), (120, 1.5, "io"), (230, 0, "io"), (310, 2, "io"), (360, 0, "h")],
    "ShadowG.scaleX": [(0, 1, "io"), (100, .985, "io"), (200, 1, "io"), (290, .988, "io"), (360, 1, "h")],
    "IrisL.x": [(0, 0, "h"), (60, 0, "io"), (69, 6, "h"), (230, 6, "io"), (239, -3, "h"), (300, -3, "io"), (309, 0, "h")],
}
idle["IrisR.x"] = idle["IrisL.x"]
tail(idle, [(0, -4, "io"), (72, 10, "io"), (144, -4, "io"), (216, 10, "io"), (288, -4, "io"), (324, 4, "io"), (360, -4, "h")], loop=L)
ears(idle, [(0, 0, "io"), (90, -4, "io"), (150, 2, "io"), (235, -3, "io"), (300, 3, "io"), (360, 0, "h")], loop=L)
lids(idle, 52, 222, 240)   # one single blink + one double blink, irregular

# ---------------------------------------------------------------- hug «رجعت!» (4.2 s)
# beats: 0-24 small, looks around | 22-40 surprise | 40-66 joy howl | 66-80 anticipation |
# 80-140 run to camera (3 strides x 20f) | 140-196 presses on the glass | 196-226 hops back | 226-252 paws on cheeks
hug = {}
C0, STEP = 80, 20
SCALE_AT_CONTACT = [.30, .44, .72, 1.18]          # grows faster as he gets closer (perspective)
Y_AT_CONTACT = [330, 380, 470, 640]
sx, sy, ry, rx, rr, by, hr = [], [], [], [], [], [], []
legL, legR, legLs, legRs, armL, armR, armLs, armRs = [], [], [], [], [], [], [], []
for i in range(3):
    c = C0 + i * STEP
    s0, s1 = SCALE_AT_CONTACT[i], SCALE_AT_CONTACT[i + 1]
    y0, y1 = Y_AT_CONTACT[i], Y_AT_CONTACT[i + 1]
    m = lambda t: s0 + (s1 - s0) * t
    side = 1 if i % 2 == 0 else -1          # stance leg: right on even strides
    # contact, down (squash, volume kept), passing, up (stretch, in the air)
    sx += [(c, m(0), "o"), (c + 4, m(.2) * 1.05, "io"), (c + 10, m(.5), "io"), (c + 14, m(.7) * .97, "i")]
    sy += [(c, m(0), "o"), (c + 4, m(.2) / 1.05, "io"), (c + 10, m(.5), "io"), (c + 14, m(.7) / .97, "i")]
    ry += [(c, y0, "o"), (c + 4, y0 + (y1 - y0) * .2 + 6 * m(.2), "io"), (c + 10, y0 + (y1 - y0) * .5, "io"),
           (c + 14, y0 + (y1 - y0) * .7 - 14 * m(.7), "i")]
    rx += [(c, 256 + 8 * side, "io"), (c + 10, 256, "io")]
    rr += [(c, 4 * side, "io"), (c + 10, 0, "io")]
    by += [(c, -110, "o"), (c + 4, -100, "io"), (c + 10, -112, "io"), (c + 14, -122, "i")]
    hr += [(c + 6, -3 * side, "io"), (c + 16, 0, "io")]          # head counters the body, 6 frames late
    lift, plant = (legL, legR) if side > 0 else (legR, legL)
    lifts, plants = (legLs, legRs) if side > 0 else (legRs, legLs)
    lift += [(c, -90, "o"), (c + 8, -116, "io"), (c + 16, -98, "i")]
    lifts += [(c, 1, "o"), (c + 8, .84, "io"), (c + 16, 1.06, "i")]     # foreshortened while lifted, near foot larger
    plant += [(c, -90, "h"), (c + 16, -90, "h")]
    plants += [(c, 1, "h"), (c + 16, 1, "h")]
    # arms opposite the legs: forward arm grows and swings in, back arm shrinks
    fwd, back = (armR, armL) if side > 0 else (armL, armR)
    fwds, backs = (armRs, armLs) if side > 0 else (armLs, armRs)
    sgn = 1 if fwd is armR else -1
    fwd += [(c + 2, 22 * sgn, "io"), (c + 12, 6 * sgn, "io")]
    back += [(c + 3, -16 * sgn, "io"), (c + 13, -4 * sgn, "io")]
    fwds += [(c + 2, 1.12, "io"), (c + 12, 1, "io")]
    backs += [(c + 3, .9, "io"), (c + 13, 1, "io")]
E = C0 + 3 * STEP                                                 # 140: impact on the glass
hug["Root.scaleX"] = [(0, .30, "h"), (22, .30, "io"), (27, .285, "io"), (40, .30, "h"), (66, .30, "io"),
                      (76, .34, "o")] + sx + [(E, 1.80, "o"), (E + 10, 1.62, "io"), (E + 22, 1.67, "io"),
                      (E + 40, 1.62, "io"), (196, 1.64, "i"), (212, .72, "i"), (222, .76, "o"), (230, .60, "io"),
                      (238, .655, "io"), (246, .64, "h"), (252, .64, "h")]
hug["Root.scaleY"] = [(0, .30, "h"), (22, .30, "io"), (27, .316, "io"), (40, .30, "h"), (66, .30, "io"),
                      (76, .265, "o")] + sy + [(E, 1.34, "o"), (E + 10, 1.62, "io"), (E + 22, 1.57, "io"),
                      (E + 40, 1.62, "io"), (196, 1.60, "i"), (212, .72, "i"), (222, .54, "o"), (230, .68, "io"),
                      (238, .625, "io"), (246, .64, "h"), (252, .64, "h")]
hug["Root.y"] = [(0, 330, "h"), (22, 330, "o"), (27, 318, "i"), (33, 330, "h"), (66, 330, "io"), (76, 334, "o")] + ry + \
                [(E, 800, "o"), (E + 10, 790, "io"), (196, 790, "i"), (212, 430, "i"), (222, 492, "h"), (252, 492, "h")]
hug["Root.x"] = [(0, 256, "h"), (66, 256, "io")] + rx + [(E, 256, "h")]
hug["Root.rotation"] = [(0, 0, "h"), (66, 0, "io")] + rr + [(E, 0, "h")]
hug["Body.y"] = [(0, -110, "h"), (66, -110, "io"), (76, -100, "o")] + by + [(E, -110, "h")]
hug["LegL.y"], hug["LegR.y"] = [(0, -90, "h")] + sorted(legL) + [(E, -90, "h")], [(0, -90, "h")] + sorted(legR) + [(E, -90, "h")]
for leg, t in (("LegL", legLs), ("LegR", legRs)):
    for p in ("scaleX", "scaleY"):
        hug[f"{leg}.{p}"] = [(0, 1, "h")] + sorted(t) + [(E, 1, "h")]
hug["Head.rotation"] = [(0, 0, "io"), (8, -6, "h"), (24, -6, "io"), (32, 6, "h"), (46, 6, "io"), (54, 0, "h"),
                        (60, 0, "io"), (68, -4, "h")] + hr + [(E + 14, 0, "io"), (E + 26, -5, "io"), (E + 38, 4, "io"),
                        (E + 50, -3, "io"), (196, 0, "h"), (228, 0, "io"), (240, 5, "h"), (252, 5, "h")]
hug["Face.x"] = [(0, 0, "io"), (8, -8, "h"), (24, -8, "io"), (32, 8, "h"), (46, 8, "io"), (54, 0, "h")]
hug["Face.y"] = [(0, 0, "h"), (40, 0, "io"), (50, -12, "h"), (64, -12, "io"), (70, 0, "h")]
hug["IrisL.x"] = [(0, 0, "io"), (5, -10, "h"), (24, -10, "io"), (29, 10, "h"), (46, 10, "io"), (51, 0, "h")]   # eyes lead the head by 3 frames
hug["IrisR.x"] = hug["IrisL.x"]
lids(hug, 24, 72, 200)                       # blink on the head turn, before the run, on the hop
hug["Mouth.scaleY"] = [(0, 1, "h"), (26, .6, "o"), (32, 1, "io"), (42, 1.3, "h"), (64, 1.3, "io"), (70, 1, "h")]
hug["MouthO.opacity"] = [(0, 0, "h"), (26, 1, "h"), (68, 0, "h")]
hug["MouthSmile.opacity"] = [(0, 1, "h"), (26, 0, "h"), (68, 1, "h"), (E, 0, "h"), (172, 1, "h")]
hug["MouthClosed.opacity"] = [(0, 0, "h"), (E, 1, "h"), (172, 0, "h")]
hug["MouthSmile.scaleY"] = [(0, 1, "h"), (172, 1, "io"), (178, 1.2, "io"), (184, .9, "io"), (190, 1.15, "io"), (196, 1, "h")]
for side in ("L", "R"):
    hug[f"Eye{side}Open.opacity"] = [(0, 1, "h"), (44, 0, "h"), (66, 1, "h"), (E, 0, "h"), (216, 1, "h"), (234, 0, "h")]
    hug[f"Happy{side}.opacity"] = [(0, 0, "h"), (44, 1, "h"), (66, 0, "h"), (E, 1, "h"), (216, 0, "h"), (234, 1, "h")]
hug["BrowL.y"] = [(0, -166, "h"), (22, -166, "o"), (26, -188, "h"), (44, -188, "io"), (54, -172, "h"), (252, -172, "h")]
hug["BrowR.y"] = lag(hug["BrowL.y"], 2, 0.995)
ears(hug, [(0, 0, "h"), (22, 0, "o"), (26, 11, "io"), (31, 4, "io"), (37, 7, "h"), (46, 7, "io"), (56, -10, "h"),
           (66, -10, "io"), (76, -16, "io"), (84, -24, "io"), (100, -20, "io"), (116, -28, "io"), (132, -22, "o"),
           (E + 2, -38, "io"), (E + 12, -32, "h"), (196, -32, "io"), (208, 8, "io"), (218, -10, "io"),
           (226, 5, "io"), (236, -4, "io"), (246, -6, "h"), (252, -6, "h")], df=4)
hug["EarL.scaleY"] = [(0, 1, "h"), (22, 1, "o"), (26, 1.14, "io"), (32, 1.05, "io"), (42, 1, "h")]
hug["EarR.scaleY"] = lag(hug["EarL.scaleY"], 3, 1)
tail(hug, [(0, -4, "h"), (22, -4, "io")] + [(26 + 6 * j, 14 if j % 2 == 0 else -10, "io") for j in range(7)] +
     [(70, -4, "io"), (90, 20, "io"), (E, 26, "io"), (E + 12, -10, "io"), (E + 26, 12, "io"), (E + 40, -10, "io"),
      (196, -4, "io"), (224, 16, "io"), (234, -10, "io"), (244, 10, "io"), (252, -4, "h")])
armL = [k for k in armL if k[0] < 124]
armR = [k for k in armR if k[0] < 124]
armLs = [k for k in armLs if k[0] < 124]
armRs = [k for k in armRs if k[0] < 124]
# arms start reaching for the glass during the last stride (anticipation of the hug)
arm_hug = [(128, 40, "io"), (E, 126, "o"), (E + 6, 142, "io"), (E + 16, 130, "h"), (196, 130, "io"), (208, 40, "io"),
           (222, -60, "io"), (232, -170, "io"), (240, -160, "io"), (252, -163, "h")]
hug["ArmL.rotation"] = [(0, 0, "h"), (72, 0, "io"), (76, 10, "io")] + sorted(armL) + arm_hug
hug["ArmR.rotation"] = [(0, 0, "h"), (73, 0, "io"), (77, -8, "io")] + sorted(armR) + lag(arm_hug, 3, -1)[1:]
for arm, t in (("ArmL", armLs), ("ArmR", armRs)):
    for p in ("scaleX", "scaleY"):
        hug[f"{arm}.{p}"] = [(0, 1, "h")] + sorted(t) + [(E, 1, "h"), (222, 1, "io"), (232, .74, "h"), (252, .74, "h")]
for side in ("L", "R"):
    hug[f"Blush{side}.opacity"] = [(0, 0, "h"), (E - 2, 0, "o"), (E + 8, 1, "h"), (252, 1, "h")]
hug["ShadowG.y"] = [(0, 332, "h"), (76, 332, "i"), (E, 800, "h"), (196, 800, "i"), (212, 494, "h")]
for p in ("scaleX", "scaleY"):
    hug[f"ShadowG.{p}"] = [(0, .47, "h"), (76, .47, "i"), (E, 2.4, "h"), (196, 2.4, "i"), (212, .8, "o"),
                           (222, 1.15, "io"), (232, 1, "h")]
for i, (x, d) in enumerate([(64, 0), (448, 12), (120, 22)]):  # corners, never over the face
    hug[f"Heart{i}.x"] = [(0, x, "h")]
    hug[f"Heart{i}.opacity"] = [(0, 0, "h")] + [(f + d, v, e) for f, v, e in [(E + 8, 0, "o"), (E + 14, 1, "h"), (E + 38, 1, "i"), (E + 54, 0, "h")]]
    y0 = (170, 150, 90)[i]
    hug[f"Heart{i}.y"] = [(0, y0, "h"), (E + 8 + d, y0, "o"), (E + 54 + d, y0 - 100, "h")]
    for p in ("scaleX", "scaleY"):
        hug[f"Heart{i}.{p}"] = [(0, .2, "h"), (E + 8 + d, .2, "b"), (E + 20 + d, 1, "io"), (E + 54 + d, .8, "h")]
    hug[f"Heart{i}.rotation"] = [(0, 0, "h"), (E + 8 + d, -10 + 10 * i, "io"), (E + 54 + d, 10 - 10 * i, "h")]
for i, d in ((0, 0), (1, 5)):
    hug[f"Spark{i}.opacity"] = [(0, 0, "h"), (232 + d, 0, "o"), (236 + d, 1, "h"), (248, 1, "i"), (252, 0, "h")]
    for p in ("scaleX", "scaleY"):
        hug[f"Spark{i}.{p}"] = [(0, .2, "h"), (232 + d, .2, "b"), (242 + d, 1, "io"), (252, .8, "h")]

# ---------------------------------------------------------------- celebrate (1.5 s)
cel = {
    "Root.y": [(0, 492, "io"), (12, 497, "o"), (30, 446, "io"), (44, 442, "i"), (58, 492, "h"), (90, 492, "h")],
    "Root.scaleX": [(0, .64, "io"), (12, .72, "o"), (18, .58, "io"), (30, .64, "h"), (44, .64, "i"), (58, .73, "o"),
                    (66, .60, "io"), (74, .655, "io"), (82, .64, "h"), (90, .64, "h")],
    "Root.scaleY": [(0, .64, "io"), (12, .57, "o"), (18, .705, "io"), (30, .64, "h"), (44, .64, "i"), (58, .56, "o"),
                    (66, .68, "io"), (74, .625, "io"), (82, .64, "h"), (90, .64, "h")],
    "Root.rotation": [(0, 0, "h"), (12, 0, "io"), (26, -3, "io"), (44, 2, "io"), (58, 0, "h")],
    "Face.y": [(0, 0, "h"), (22, 0, "o"), (30, -12, "h"), (48, -12, "io"), (56, 0, "h")],
    "Head.rotation": [(0, 0, "io"), (16, 2, "io"), (30, -3, "h"), (48, -3, "io"), (62, 2, "io"), (72, -1, "io"), (80, 0, "h")],
    "BrowL.y": [(0, -166, "io"), (20, -178, "h"), (52, -178, "io"), (62, -170, "h"), (90, -170, "h")],
    "MouthO.opacity": [(0, 0, "h"), (22, 1, "h"), (54, 0, "h")],
    "MouthSmile.opacity": [(0, 1, "h"), (22, 0, "h"), (54, 1, "h")],
    "Mouth.scaleY": [(0, 1, "h"), (22, .6, "o"), (30, 1.3, "h"), (48, 1.3, "io"), (54, 1, "h")],
    "LegL.y": [(0, -90, "h"), (12, -90, "io"), (22, -80, "h"), (44, -80, "i"), (58, -90, "h")],
    "ShadowG.scaleX": [(0, 1, "io"), (12, 1.08, "o"), (30, .72, "h"), (44, .72, "i"), (58, 1.12, "o"), (66, .96, "io"), (74, 1, "h")],
}
cel["LegR.y"] = lag(cel["LegL.y"], 3, 1)
cel["BrowR.y"] = lag(cel["BrowL.y"], 2, 1)
cel["ShadowG.scaleY"] = cel["ShadowG.scaleX"]
lids(cel, 4)
for side in ("L", "R"):
    cel[f"Eye{side}Open.opacity"] = [(0, 1, "h"), (20, 0, "h"), (90, 0, "h")]
    cel[f"Happy{side}.opacity"] = [(0, 0, "h"), (20, 1, "h"), (90, 1, "h")]
tail(cel, [(0, -4, "io"), (12, -20, "io"), (26, 34, "io"), (40, -14, "io"), (52, 26, "io"), (62, -16, "io"),
           (72, 12, "io"), (82, -6, "io"), (90, -4, "h")])
ears(cel, [(0, 0, "io"), (12, -14, "o"), (18, -20, "io"), (26, 10, "io"), (34, 4, "io"), (48, 6, "i"), (60, -16, "o"),
           (68, 8, "io"), (76, -4, "io"), (84, 2, "io"), (90, 0, "h")], df=4)
cel["EarL.scaleY"] = [(0, 1, "h"), (18, 1, "io"), (26, 1.12, "io"), (34, 1, "h")]
cel["EarR.scaleY"] = lag(cel["EarL.scaleY"], 3, 1)
pair(cel, "ArmL.rotation", "ArmR.rotation",
     [(0, 0, "io"), (12, 18, "o"), (22, 140, "io"), (32, 152, "io"), (48, 140, "i"), (60, 60, "o"), (70, -58, "io"),
      (78, -50, "io"), (90, -53, "h")], df=4, k=.9)
for i in range(3):
    d = 6 * i
    end = 52 + 4 * i
    cel[f"Ring{i}.y"] = [(0, 190, "h"), (30 + d, 190, "o"), (end, 70, "h")]   # the howl rises above the head
    cel[f"Ring{i}.opacity"] = [(0, 0, "h"), (30 + d, 0, "o"), (34 + d, .55 - .1 * i, "i"), (end, 0, "h")]
    for p in ("scaleX", "scaleY"):
        cel[f"Ring{i}.{p}"] = [(0, .3, "h"), (30 + d, .3, "o"), (end, 1.9, "h")]
for i in range(4):
    d = (0, 5, 3, 8)[i]
    cel[f"Spark{i}.opacity"] = [(0, 0, "h"), (60 + d, 0, "o"), (64 + d, 1, "h"), (82, 1, "i"), (90, 0, "h")]
    for p in ("scaleX", "scaleY"):
        cel[f"Spark{i}.{p}"] = [(0, .2, "h"), (60 + d, .2, "b"), (70 + d, 1, "io"), (90, .6, "h")]
    cel[f"Spark{i}.rotation"] = [(0, 0, "h"), (60 + d, 0, "io"), (90, 70, "h")]

# ---------------------------------------------------------------- peek (1.3 s)
peek = {
    "Root.y": [(0, 940, "o"), (16, 850, "h"), (24, 850, "o"), (36, 712, "io"), (44, 722, "h"), (64, 722, "i"), (78, 960, "h")],
    "Root.scaleX": [(0, .64, "h"), (24, .64, "o"), (30, .61, "io"), (38, .665, "io"), (46, .64, "h")],
    "Root.scaleY": [(0, .64, "h"), (24, .64, "o"), (30, .67, "io"), (38, .615, "io"), (46, .64, "h")],
    "Head.rotation": [(0, 0, "h"), (40, 0, "io"), (52, 6, "h"), (60, 6, "io"), (68, 0, "h")],
    "TailPivot.x": [(0, 112, "h"), (36, 112, "o"), (44, 236, "h"), (62, 236, "i"), (70, 112, "h")],
    "TailPivot.y": [(0, 66, "h"), (36, 66, "o"), (44, -120, "h"), (62, -120, "i"), (70, 66, "h")],
    "ShadowG.opacity": [(0, 0, "h")],
    "IrisL.x": [(0, 0, "h"), (26, 0, "io"), (30, -8, "h")], "IrisL.y": [(0, 0, "h"), (26, 0, "io"), (30, 6, "h")],
    "BrowL.y": [(0, -166, "h"), (26, -166, "io"), (32, -178, "h"), (58, -178, "io"), (66, -166, "h")],
}
peek["IrisR.x"], peek["IrisR.y"] = peek["IrisL.x"], peek["IrisL.y"]
peek["BrowR.y"] = lag(peek["BrowL.y"], 2, 1)
tail(peek, [(0, -4, "h"), (36, 0, "io"), (44, -10, "io"), (50, 14, "io"), (56, -10, "io"), (62, 10, "io"), (70, -4, "h")])
peek["EarL.rotation"] = [(0, -12, "o"), (16, 10, "io"), (20, 2, "io"), (26, 6, "io"), (32, -3, "io"), (38, 0, "h"),
                         (44, 8, "io"), (48, -2, "io"), (52, 6, "io"), (56, 0, "h"), (64, 0, "io"), (74, 14, "h")]
peek["EarR.rotation"] = [(0, 12, "o"), (18, -10, "io"), (22, -2, "io"), (24, -18, "h"), (40, -18, "io"), (46, 0, "h"),
                         (48, -8, "io"), (52, 2, "io"), (56, -6, "io"), (60, 0, "h"), (66, 0, "io"), (76, -14, "h")]
for side in ("L", "R"):
    peek[f"Eye{side}Open.opacity"] = [(0, 1, "h"), (42, 0, "h"), (62, 1, "h")]
    peek[f"Happy{side}.opacity"] = [(0, 0, "h"), (42, 1, "h"), (62, 0, "h")]
    peek[f"Blush{side}.opacity"] = [(0, 0, "h"), (42, 0, "o"), (48, 1, "h"), (60, 1, "io"), (66, 0, "h")]
lids(peek, 22)

# ---------------------------------------------------------------- talk (1.6 s loop, irregular syllables)
talk = {
    "MouthSmile.scaleY": [(0, .3, "o"), (5, 1, "io"), (10, .45, "io"), (16, .9, "io"), (21, .35, "io"), (29, 1.05, "io"),
                          (35, .5, "io"), (40, .8, "io"), (46, .3, "h"), (56, .3, "o"), (61, .95, "io"), (67, .4, "io"),
                          (74, 1, "io"), (82, .35, "io"), (88, .7, "io"), (94, .3, "h"), (96, .3, "h")],
    "Head.y": [(0, -182, "io"), (6, -185, "io"), (14, -182, "io"), (30, -186, "io"), (38, -182, "h"), (74, -185, "io"), (84, -182, "h"), (96, -182, "h")],
    "Head.rotation": [(0, 0, "io"), (8, -1.5, "io"), (22, 1, "io"), (32, -2, "io"), (50, 1, "io"), (76, -1.5, "io"), (96, 0, "h")],
    "Body.scaleY": [(0, 1, "io"), (48, 1.01, "io"), (96, 1, "h")],
    "BrowL.y": [(0, -166, "io"), (6, -171, "io"), (16, -166, "io"), (30, -173, "io"), (40, -166, "h"), (74, -170, "io"), (84, -166, "h"), (96, -166, "h")],
}
talk["BrowR.y"] = lag(talk["BrowL.y"], 2, 1, loop=96)
tail(talk, [(0, -4, "io"), (48, 6, "io"), (96, -4, "h")], loop=96)
ears(talk, [(0, 0, "io"), (8, -3, "io"), (22, 2, "io"), (32, -4, "io"), (50, 1, "io"), (76, -3, "io"), (96, 0, "h")], loop=96)
lids(talk, 44)

# ---------------------------------------------------------------- listen (2.6 s loop)
listen = {
    "Head.rotation": [(0, 6, "io"), (80, 8, "io"), (156, 6, "h")],
    "Face.x": [(0, 6, "io"), (80, 8, "io"), (156, 6, "h")],
    "EarR.rotation": [(0, -16, "io"), (36, -21, "io"), (42, -12, "io"), (50, -18, "io"), (110, -15, "io"), (156, -16, "h")],
    "EarL.rotation": [(0, -4, "io"), (86, -7, "io"), (156, -4, "h")],
    "BrowR.y": [(0, -174, "h")], "BrowR.rotation": [(0, -6, "h")],
    "Body.scaleY": [(0, 1, "io"), (78, 1.015, "io"), (156, 1, "h")],
    "MouthSmile.opacity": [(0, 0, "h")], "MouthClosed.opacity": [(0, 1, "h")],
    "IrisL.x": [(0, 7, "h"), (60, 7, "io"), (69, 10, "h"), (126, 10, "io"), (135, 7, "h")],
    "IrisL.y": [(0, -3, "h")],
}
listen["IrisR.x"], listen["IrisR.y"] = listen["IrisL.x"], listen["IrisL.y"]
tail(listen, [(0, -8, "io"), (78, 6, "io"), (156, -8, "h")], loop=156)
lids(listen, 62)   # blink on the gaze change

ANIMS = [("idle", 360, "loop", idle), ("hug", 252, "oneShot", hug), ("celebrate", 90, "oneShot", cel),
         ("peek", 78, "oneShot", peek), ("talk", 96, "loop", talk), ("listen", 156, "loop", listen)]


def clip(kf, dur):
    """Drop keys past the end; the value due after the end is kept as the last key."""
    kept = [k for k in kf if k[0] <= dur]
    over = [k for k in kf if k[0] > dur]
    if over and (not kept or kept[-1][0] < dur):
        kept.append((dur, over[0][1], "h"))
    return kept


def tracks(anim, full_rest, dur):
    out = []
    keys = {k: clip(v, dur) for k, v in anim.items()}
    if full_rest:  # idle pins every rig value so every scene returns home cleanly
        for k, v in REST.items():
            keys.setdefault(k, [(0, v, "h")])
    for k, kf in keys.items():
        tgt, prop = k.split(".")
        out.append({"target": tgt, "property": prop,
                    "keyframes": [{"frame": f, "value": round(v, 4), "easing": EASE[e]} for f, v, e in kf]})
    return out


def main() -> None:
    groups = json.loads(subprocess.check_output([sys.executable, str(ROOT / "tools/brand/build_papo_rig_art.py")], text=True))
    scene = {
        "artboard": {"name": "Papo", "width": 512, "height": 512},
        "groups": groups,
        "imports": [{"spec": str(SRC / "art.fragment.json").replace("\\", "/"), "x": 0, "y": 0, "scale": 1}],
        "animations": [{"name": n, "fps": 60, "duration": d, "loop": lp, "tracks": tracks(a, n == "idle", d)}
                       for n, d, lp, a in ANIMS],
        "stateMachine": {
            "name": "Main",
            "inputs": [{"name": "hug", "type": "trigger"}, {"name": "celebrate", "type": "trigger"},
                       {"name": "peek", "type": "trigger"}, {"name": "talking", "type": "bool"},
                       {"name": "listening", "type": "bool"}],
            "states": [{"name": n, "animation": n} for n, *_ in ANIMS],
            "transitions": [
                {"from": "entry", "to": "idle"},
                *[{"from": src, "to": t, "condition": {"input": t}, "duration": 200}
                  for src in ("idle", "talk", "listen") for t in ("hug", "celebrate", "peek")],
                {"from": "idle", "to": "talk", "condition": {"input": "talking", "value": True}, "duration": 150},
                {"from": "talk", "to": "idle", "condition": {"input": "talking", "value": False}, "duration": 150},
                {"from": "idle", "to": "listen", "condition": {"input": "listening", "value": True}, "duration": 250},
                {"from": "listen", "to": "idle", "condition": {"input": "listening", "value": False}, "duration": 250},
                {"from": "hug", "to": "idle", "exitTimeMs": 4200, "duration": 250},
                {"from": "celebrate", "to": "idle", "exitTimeMs": 1500, "duration": 250},
                {"from": "peek", "to": "idle", "exitTimeMs": 1300, "duration": 0},
            ],
        },
    }
    out = SRC / "papo_v3.scene.json"
    out.write_text(json.dumps(scene, separators=(",", ":")), encoding="utf8")
    print(out, out.stat().st_size, "bytes")


if __name__ == "__main__":
    main()

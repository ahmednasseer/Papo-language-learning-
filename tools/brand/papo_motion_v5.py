"""Motion for the Papo v5 scenes (soft rig on bones, arms that are the hoodie's sleeves).

Run from the project root:  python tools/brand/papo_motion_v5.py
Takes the beat timings of tools/brand/papo_motion.py (v3) and maps them onto the v5 skeleton
(tools/brand/build_papo_v5_rig.py), then writes rive/papo-wolf/src/papo_<name>.scene.json
(core, hug, celebrate, peek) and papo_armtest.scene.json (the arm's full range, «المفصل يتجرب في أقصى زاوية»).

What changes against v3 (rules in papo-brain/rules/36 تحريك الشخصيات/):
- «الـ easing على الكي الصح»: riv_create puts easing on the key the motion ARRIVES at. v3 data is
  written with the easing on the key it LEAVES, so every easing moves one key later here.
- «العصرة في الجسم مش المجموعة»: breathing and squash stretch the chest bone, not a group.
- «الطرف متأخر وأكبر»: ears (2 bones) and tail (3 bones) follow with growing delay.
- «الجسم والدراعين قطعة واحدة»: each arm is the hoodie sleeve (mesh on 2 bones) in front of the torso;
  the forearm drags 4 frames behind. A raise is capped at ARM_MAX degrees from hanging straight down
  (a wide «تا-دا», never behind the head) and an inward swing at ARM_MIN; no rubber stretch.
- «الجفن ماشي على شكل العين»: a blink squashes the eye toward its lower lid and shows a lash curve.
- Opacity swaps (open/happy eyes, mouths) cross-fade over 4 frames instead of popping.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "rive" / "papo-wolf" / "src"
sys.path.insert(0, str(Path(__file__).parent))
import papo_motion as v3  # noqa: E402

EASE = v3.EASE
sys.path.insert(0, str(ROOT / "tools/brand"))
import build_papo_v5_rig as rigmod  # noqa: E402
_, ARM_REST, _ = rigmod.shoulder()
rigmod.rig()
LINK_ROT = rigmod.LINK_ROT   # left upper-arm rest rotation (chest-local); right = mirrored
ARM_REST_FROM_DOWN = 25.8            # the rest arm hangs this far out from straight down
ARM_MAX = 115                        # max angle from straight down (wide «تا-دا», paw stays below the ears)
ARM_MIN = -40                        # max inward swing (paw in front of the belly)
REST = {
    "Root.x": 256, "Root.y": 492, "Root.scaleX": .64, "Root.scaleY": .64, "Root.rotation": 0,
    "hip.y": -80, "chest.rotation": 0, "chest.scaleX": 1, "chest.scaleY": 1, "head.scaleX": 1, "head.scaleY": 1, "head.rotation": 0, "head.x": 140,
    "Face.x": 0, "Face.y": 0,
    "earL1.rotation": -16, "earL2.rotation": 0, "earR1.rotation": 16, "earR2.rotation": 0,
    "earL1.scaleX": 1, "earL1.scaleY": 1, "earR1.scaleX": 1, "earR1.scaleY": 1,
    "uArmL.rotation": ARM_REST, "lArmL.rotation": 0, "uArmR.rotation": -ARM_REST, "lArmR.rotation": 0,
    "uArmL.scaleX": 1, "uArmR.scaleX": 1, "legL.scaleX": 1, "legR.scaleX": 1,
    "tail1.rotation": 32, "tail2.rotation": 0, "tail3.rotation": 0,
    "EyeLOpen.scaleY": 1, "EyeROpen.scaleY": 1, "ClosedL.opacity": 0, "ClosedR.opacity": 0,
    "IrisL.x": 0, "IrisR.x": 0, "IrisL.y": -22, "IrisR.y": -22,
    "EyeLOpen.opacity": 1, "EyeROpen.opacity": 1, "HappyL.opacity": 0, "HappyR.opacity": 0,
    "BrowL.y": -166, "BrowR.y": -166, "BrowL.rotation": 0, "BrowR.rotation": 0,
    "Mouth.scaleY": 1, "MouthSmile.opacity": 1, "MouthSmile.scaleY": 1, "MouthO.opacity": 0, "MouthClosed.opacity": 0,
    "BlushL.opacity": 0, "BlushR.opacity": 0,
    "ShadowG.x": 256, "ShadowG.y": 494, "ShadowG.scaleX": 1, "ShadowG.scaleY": 1, "ShadowG.opacity": 1,
    **{f"{g}.opacity": 0 for g in ["Heart0", "Heart1", "Heart2", "Spark0", "Spark1", "Spark2", "Spark3", "Ring0", "Ring1", "Ring2"]},
}


def arm_angle(v):
    """v3 arm offset -> v5 offset from rest, softly capped («المفصل يتجرب في أقصى زاوية»)."""
    hi = ARM_MAX - ARM_REST_FROM_DOWN
    lo = ARM_MIN - ARM_REST_FROM_DOWN
    if v > 60:
        v = 60 + (v - 60) * .3           # a soft cap keeps the drift at the top of a raise alive
    if v < -50:
        v = -50 + (v + 50) * .3
    return max(min(v, hi), lo)


def sample(kf, t, loop=None):
    """Value of a (frame, value, easing-leaving) track at frame t, eased like Rive would."""
    if loop:
        t %= loop
    if t <= kf[0][0]:
        return kf[0][1]
    for (f0, v0, e), (f1, v1, _) in zip(kf, kf[1:]):
        if f0 <= t <= f1:
            x = (t - f0) / max(f1 - f0, 1e-6)
            if e == "h":
                return v0
            x = {"i": x * x, "o": 1 - (1 - x) ** 2, "l": x}.get(e, x * x * (3 - 2 * x))
            return v0 + (v1 - v0) * x
    return kf[-1][1]


def forearm(ang, sign, dur, loop, delay=6, k=.45, curl=.45, step=4):
    """«الأجزاء الطرية آخر حاجة»: the forearm drags behind the upper arm and settles after it stops
    (follow-through), and the paw curls up a little at the top of a raise (a happy «تا-دا», not a T-pose)."""
    keys = []
    for f in range(0, dur + 1, step):
        a = sample(ang, f, dur if loop else None)
        b = sample(ang, f - delay, dur if loop else None) if (loop or f >= delay) else ang[0][1]
        v = k * (b - a) + curl * max(0.0, a - 50)
        keys.append((f, round(v * sign, 3), "io"))
    if max(abs(v) for _, v, _ in keys) < .6:          # too small to see: keep the forearm straight
        return [(0, 0.0, "io")]
    out = [keys[0]]                                    # drop keys the curve already passes near
    for i in range(1, len(keys) - 1):
        (f0, v0, _), (f1, v1, _), (f2, v2, _) = out[-1], keys[i], keys[i + 1]
        if abs(v1 - (v0 + (v2 - v0) * (f1 - f0) / (f2 - f0))) > .4:
            out.append(keys[i])
    return out + [keys[-1]]


def lin(kf, a=1.0, b=0.0):
    return [(f, v * a + b, e) for f, v, e in kf]


def lag(kf, df, k, dur, loop):
    """Delayed, scaled copy (delta from the first value), seamless in loops."""
    base = kf[0][1]
    d = [(f, (v - base) * k, e) for f, v, e in kf]
    return v3.lag(d, df, 1.0, loop=dur if loop else None)


def crossfade(kf):
    """Turn instant opacity swaps (hold keys) into 4-frame fades."""
    out = []
    for i, (f, v, e) in enumerate(kf):
        if i and kf[i - 1][2] == "h" and kf[i - 1][1] != v:
            pf = kf[i - 1][0]
            if f - 4 > pf:
                out.append((f - 4, kf[i - 1][1], "io"))
            out.append((f, v, "h" if e == "h" else e))
        else:
            out.append((f, v, e))
    return out


def blinks_from_lid(kf, side):
    """v3 lids: a key at value 50 marks the moment the eye is fully shut (5 frames after the start)."""
    shut = [f for f, v, e in kf if v == 50 and e == "h"]
    sq = [(0, 1, "h")]
    cl = [(0, 0, "h")]
    iy = [(0, -22, "h")]
    for f in shut:
        s = f - 5
        sq += [(s, 1, "i"), (f, .06, "h"), (f + 2, .06, "o"), (f + 9, 1.04, "io"), (f + 13, 1, "h")]  # lid overshoot
        cl += [(f - 1, 0, "l"), (f, 1, "h"), (f + 2, 1, "l"), (f + 3, 0, "h")]
        iy += [(s, -22, "io"), (f, -16, "h"), (f + 3, -16, "io"), (f + 12, -22, "h")]  # eyes dip during the blink
    return {f"Eye{side}Open.scaleY": sq, f"Closed{side}.opacity": cl, f"Iris{side}.y": iy}


HEAD_KEEP = .7   # the head cancels 70% of the chest's squash, so the face deforms 30% as much (≤5%)


def body_squash(out):
    """«العصرة في الجسم مش المجموعة»: v3 squashed the whole Root group (face and all). Here Root keeps a
    uniform scale (the geometric mean, so «الحجم ثابت في العصرة») and the squash goes into the chest bone,
    i.e. the hoodie mesh. The head bone counter-scales so the face stays round («الشخصية تفضل حلوة»)."""
    sx, sy = out.get("Root.scaleX"), out.get("Root.scaleY")
    if sx and sy and [f for f, *_ in sx] == [f for f, *_ in sy]:
        uni, cx, cy = [], [], []
        for (f, a, e), (_, b, _) in zip(sx, sy):
            u = (a * b) ** .5
            uni.append((f, round(u, 4), e))
            cy.append((f, round(a / u, 4), e))        # chest y axis = screen x
            cx.append((f, round(b / u, 4), e))        # chest x axis (along the spine) = screen y
        out["Root.scaleX"] = out["Root.scaleY"] = uni
        if "chest.scaleX" in out or "chest.scaleY" in out:
            raise ValueError("Root squash and Body breathing in one animation")
        out["chest.scaleX"], out["chest.scaleY"] = cx, cy
    for ax in ("X", "Y"):
        ch = out.get(f"chest.scale{ax}")
        if ch:
            out[f"head.scale{ax}"] = [(f, round(v ** -HEAD_KEEP, 4), e) for f, v, e in ch]
    return out


def convert(anim, dur, loop):
    out = {}
    for k, kf in anim.items():
        t, p = k.split(".")
        if t in ("LidL", "LidR"):
            side = t[-1]
            for kk, vv in blinks_from_lid(kf, side).items():
                if kk.startswith("Iris") and kk in out:
                    continue
                out[kk] = vv
            continue
        if t == "Body":
            if p == "y":
                out["hip.y"] = lin(kf, 1, 30)
            elif p == "scaleY":
                out["chest.scaleX"] = kf
            elif p == "scaleX":
                out["chest.scaleY"] = kf
            elif p == "rotation":
                out["chest.rotation"] = kf
            continue
        if t == "Head":
            if p == "rotation":
                out["head.rotation"] = kf
            elif p == "y":
                out["head.x"] = lin(kf, -1, -42)  # -182 -> 140 along the chest
            continue
        if t in ("EarL", "EarR"):
            s = -1 if t == "EarL" else 1
            b = f"ear{t[-1]}"
            if p == "rotation":
                out[f"{b}1.rotation"] = lin(kf, .7, 16 * s)
                out[f"{b}2.rotation"] = lag(lin(kf, .7), 5, .6, dur, loop)
            elif p == "scaleY":
                out[f"{b}1.scaleX"] = kf
            elif p == "scaleX":
                out[f"{b}1.scaleY"] = kf
            continue
        if t == "TailPivot":
            if p == "rotation":
                out["tail1.rotation"] = lin(kf, 1, 36)
                out["tail2.rotation"] = lag(kf, 6, .8, dur, loop)
                out["tail3.rotation"] = lag(kf, 12, 1.1, dur, loop)
            continue
        if t in ("TailTip",):
            continue
        if t in ("ArmL", "ArmR"):
            s = -1 if t == "ArmL" else 1
            side = t[-1]
            if p == "rotation":
                # v3 offsets: + raises sideways, - swings toward the body (mirrored for the right arm)
                off = [(f, v * -s, e) for f, v, e in kf]
                ang = [(f, arm_angle(v), e) for f, v, e in off]
                out[f"uArm{side}.rotation"] = [(f, round((ARM_REST + v) * -s, 2), e) for f, v, e in ang]
                out[f"lArm{side}.rotation"] = forearm(ang, -s, dur, loop)
            continue
        if t in ("LegL", "LegR"):
            if p == "y":
                out[f"leg{t[-1]}.scaleX"] = [(f, round(1 - (-90 - v) / 100, 3), e) for f, v, e in kf]
            continue
        if t in ("IrisL", "IrisR") and p == "y":
            out[k] = lin(kf, 1, -22)  # the iris now sits 22 units up inside the squashing eye group
            continue
        if p == "opacity" and t in ("EyeLOpen", "EyeROpen", "HappyL", "HappyR", "MouthSmile", "MouthO", "MouthClosed"):
            out[k] = crossfade(kf)
            continue
        out[k] = kf
    return body_squash(out)


def arriving(kf):
    """Move each easing from the key it leaves to the key it arrives at («الـ easing على الكي الصح»)."""
    res = []
    for i, (f, v, e) in enumerate(kf):
        k = {"frame": int(f), "value": round(float(v), 3)}
        if i:
            k["easing"] = EASE[kf[i - 1][2]]
        res.append(k)
    return res


def no_pop(kf):
    """A transform never teleports: a hold that ends in a different value becomes a 3-frame snap
    (ease-out) instead of a one-frame jump (v3 data used hold+jump for twitches)."""
    out = []
    for i, (f, v, e) in enumerate(kf):
        if i and out[-1][2] == "h" and abs(out[-1][1] - v) > 1e-6:
            pf, pv, _ = out[-1]
            if f - pf > 3:
                out.append((f - 3, pv, "o"))
            else:
                out[-1] = (pf, pv, "o")
        out.append((f, v, e))
    return out


def tracks(anim, dur, full_rest):
    keys = {k: v3.clip(sorted(v), dur) for k, v in anim.items()}
    if full_rest:
        for k, v in REST.items():
            keys.setdefault(k, [(0, v, "h")])
    out = []
    for k, kf in keys.items():
        # drop duplicate frames (keep the last)
        dd = {}
        for f, v, e in kf:
            dd[f] = (f, v, e)
        kf = [dd[f] for f in sorted(dd)]
        t, p = k.split(".")
        if p != "opacity":
            kf = no_pop(kf)
        if p == "rotation" and t in LINK_ROT:     # rotations are authored in the parent bone's frame
            kf = [(f, v - LINK_ROT[t], e) for f, v, e in kf]
        out.append({"target": t, "property": p, "keyframes": arriving(kf)})
    return out


def hug_paws(conv):
    """«رجعت!» ends with the paws clasped on the tummy (the v3 paws-on-cheeks pose would pass behind the
    head now that the arms are drawn under it)."""
    for side, s in (("L", -1), ("R", 1)):
        k = f"uArm{side}.rotation"
        d = 0 if side == "L" else 3                           # «مفيش توأمة»
        tail = [(208 + d, 40, "io"), (222 + d, -34, "io"), (232 + d, -62, "io"), (240 + d, -55, "io"), (250, -58, "h"), (252, -58, "h")]
        conv[k] = [x for x in conv[k] if x[0] < 205] + [(f, round((ARM_REST + arm_angle(v)) * -s, 2), e) for f, v, e in tail]
        bend = [(f, v * -s, e) for f, v, e in [(0, 0, "h"), (205 + d, 0, "io"), (222 + d, 14, "io"), (234 + d, -46, "io"),
                                              (242 + d, -38, "io"), (252, -42, "h")]]
        # the forearm leaves its drag pose smoothly (no reset key) and folds in to clasp
        conv[f"lArm{side}.rotation"] = [x for x in conv[f"lArm{side}.rotation"] if x[0] < 205] + bend[2:]
    return conv


def peek_expression(conv):
    """«التعبير يتقري»: the happy eyes and blush stay ~32 frames (v3 had ~20), ending as he sinks."""
    for k in ("EyeLOpen.opacity", "EyeROpen.opacity", "HappyL.opacity", "HappyR.opacity", "BlushL.opacity", "BlushR.opacity"):
        if k in conv:
            conv[k] = [(min(f + 12, 78) if f >= 56 else f, v, e) for f, v, e in conv[k]]
    return conv


def rings_above_head(conv):
    """«وضع واحد واضح»: the howl's sound rings start above the ears, never over the face."""
    for i in range(3):
        k = f"Ring{i}.y"
        if k in conv:
            conv[k] = [(f, {190: 118, 70: 20}.get(v, v), e) for f, v, e in conv[k]]
    return conv


def armtest():
    """The arm's whole range, both arms out of step: rest -> highest raise -> inward -> elbow bends -> rest."""
    hi = ARM_MAX - ARM_REST_FROM_DOWN
    lo = ARM_MIN - ARM_REST_FROM_DOWN
    up = [(0, 0, "io"), (20, -8, "io"), (60, hi, "io"), (80, hi, "io"), (120, lo, "io"), (140, lo, "io"),
          (170, 45, "io"), (200, 45, "io"), (240, 0, "io")]
    el = [(0, 0, "io"), (60, 20, "io"), (80, -30, "io"), (120, -50, "io"), (140, 25, "io"), (170, -45, "io"),
          (200, 30, "io"), (240, 0, "io")]
    a = {}
    for side, s, d in (("L", -1, 0), ("R", 1, 8)):
        a[f"uArm{side}.rotation"] = [(0, round(ARM_REST * -s, 2), "io")] + [(min(f + d, 240), round((ARM_REST + v) * -s, 2), e) for f, v, e in up[1:]]
        a[f"lArm{side}.rotation"] = [(0, 0, "io")] + [(min(f + d, 240), v * -s, e) for f, v, e in el[1:]]
    return a


def main():
    rig = json.loads(subprocess.check_output([sys.executable, str(ROOT / "tools/brand/build_papo_v5_rig.py")], text=True))
    anims = []
    for name, dur, lp, a in v3.ANIMS:
        conv = convert(a, dur, lp == "loop")
        if name == "hug":
            conv = hug_paws(conv)
        if name == "celebrate":
            conv = rings_above_head(conv)
        if name == "peek":
            conv = peek_expression(conv)
        anims.append({"name": name, "fps": 60, "duration": dur, "loop": lp,
                      "tracks": tracks(conv, dur, False)})
    anims.append({"name": "armtest", "fps": 60, "duration": 240, "loop": "loop", "tracks": tracks(armtest(), 240, False)})
    scene = {"artboard": {"name": "Papo", "width": 512, "height": 512}, **rig,
             "imports": [{"spec": str(SRC / "v5_face.fragment.json").replace("\\", "/"), "x": 0, "y": 0, "scale": 1}]}
    # One file per job (README «الملفات»): core = idle/talk/listen; each big scene its own file.
    files = {"core": ["idle", "talk", "listen"], "hug": ["hug"], "celebrate": ["celebrate"], "peek": ["peek"],
             "armtest": ["armtest"]}
    for fname, names in files.items():
        an = [dict(a) for a in anims if a["name"] in names]
        # every animation in a file pins the rest value of anything another animation of that file moves,
        # so each state starts from the rest pose (single-animation files need nothing extra)
        used = {(t["target"], t["property"]) for a in an for t in a["tracks"]}
        for a in an:
            have = {(t["target"], t["property"]) for t in a["tracks"]}
            extra = []
            for k, v in REST.items():
                tp = tuple(k.split("."))
                if tp in used and tp not in have:
                    if tp[1] == "rotation" and tp[0] in LINK_ROT:
                        v = round(v - LINK_ROT[tp[0]], 3)
                    extra.append({"target": tp[0], "property": tp[1], "keyframes": [{"frame": 0, "value": v}]})
            a["tracks"] = a["tracks"] + extra
        if fname == "core":
            sm2 = {"name": "Main", "inputs": [{"name": "talking", "type": "bool"}, {"name": "listening", "type": "bool"}],
                   "states": [{"name": n, "animation": n} for n in names],
                   "transitions": [{"from": "entry", "to": "idle"},
                                   {"from": "idle", "to": "talk", "condition": {"input": "talking", "value": True}, "duration": 150},
                                   {"from": "talk", "to": "idle", "condition": {"input": "talking", "value": False}, "duration": 150},
                                   {"from": "idle", "to": "listen", "condition": {"input": "listening", "value": True}, "duration": 250},
                                   {"from": "listen", "to": "idle", "condition": {"input": "listening", "value": False}, "duration": 250}]}
        else:
            sm2 = {"name": "Main", "inputs": [], "states": [{"name": names[0], "animation": names[0]}],
                   "transitions": [{"from": "entry", "to": names[0]}]}
        sc = dict(scene, animations=an, stateMachine=sm2)
        p = SRC / f"papo_{fname}.scene.json"
        p.write_text(json.dumps(sc, separators=(",", ":")), encoding="utf8")
        print(p.name, p.stat().st_size)


if __name__ == "__main__":
    main()

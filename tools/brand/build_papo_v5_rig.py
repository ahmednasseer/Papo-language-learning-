"""Papo v5 rig: soft one-piece parts on bones (meshes), vector face on top.

Run from the project root:  python tools/brand/build_papo_v5_rig.py
Reads  rive/papo-wolf/cut/v5/*.png + placement.json + rig.json (made by tools/brand/build_papo_v5_art.py)
       rive/papo-wolf/src/art.fragment.json (v3 vector shapes; the face and effects are reused)
Writes rive/papo-wolf/src/v5_face.fragment.json  (face + effects, drawn above the meshes)
Prints the rig JSON (groups, bones, images) used by tools/brand/papo_motion_v5.py.

Rules: «الجسم والدراعين قطعة واحدة», «الديل سلسلة عضم», «الجفن ماشي على شكل العين»,
«العصرة في الجسم مش المجموعة», «نقطة الدوران في نص المفصل».
All bone/image coordinates are in Root space (front-view body units, origin between the feet).
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "rive" / "papo-wolf" / "src"
CUT = ROOT / "rive" / "papo-wolf" / "cut" / "v5"
INK = "#3E1985"
RS = 0.64          # Root scale at rest
RX, RY = 256, 492  # Root position at rest (artboard px)

sys.path.insert(0, str(Path(__file__).parent))
from build_papo_rig_art import arc, stroke_path  # noqa: E402

FACE_PARENTS = {"BlushL", "BlushR", "EyeL", "EyeR", "EyeLOpen", "EyeROpen", "IrisL", "IrisR",
                "HappyL", "HappyR", "BrowL", "BrowR", "NoseArt", "MouthOpenArt", "MouthClosed", "MouthO"}
FX_PARENTS = {"ShadowG", "Heart0", "Heart1", "Heart2", "Spark0", "Spark1", "Spark2", "Spark3",
              "Ring0", "Ring1", "Ring2"}
LINK_ROT = {}      # bone id -> rotation of its link bone; animations key rotation minus this
EYE_DROP = 22      # the eye squashes toward a point 22 units below its centre (upper lid does the work)


def face_fragment():
    art = json.loads((SRC / "art.fragment.json").read_text(encoding="utf8"))
    shapes = []
    for sh in art["shapes"]:
        p = sh["parent"]
        if "Lid" in sh["id"]:
            continue  # the sliding lid slab is gone («الجفن ماشي على شكل العين»)
        if p in FACE_PARENTS or p in FX_PARENTS:
            sh = dict(sh)
            if p in ("EyeLOpen", "EyeROpen"):
                sh["y"] = sh.get("y", 0) - EYE_DROP
            shapes.append(sh)
    # closed-eye lash line: a soft downward curve, shown only at the bottom of a blink
    for side in ("L", "R"):
        shapes.append(stroke_path(f"Closed{side}Line", f"Closed{side}", arc(0, -30, 36, 22, 30, 150), w=8))
    z = 6000
    for sh in shapes:
        if sh["parent"] == "ShadowG":
            sh["z"] = 1
        else:
            sh["z"] = z
            z += 1
    return {"sourceWidth": 512, "sourceHeight": 512, "shapes": shapes}


def shoulder():
    """Shoulder pivot (chest-local x along the chest, y to its right), rest angle and bone length."""
    r = json.loads((CUT / "rig.json").read_text(encoding="utf8"))
    px, py = r["pivotL"]
    rx, ry = (px - RX) / RS, (py - RY) / RS            # Root space
    chest_y0 = -80 - 70                                # hip.y + hip length
    local = (round(-(ry - chest_y0), 2), round(rx, 2))
    rot = round(r["restAngleFromDown"] + 90 - 360 + 90, 2)   # world angle (90+a) minus chest world (-90)
    rot = round(((rot + 180) % 360) - 180, 2)
    return local, rot, round(r["armLength"] / RS / 2, 2)


def rig():
    pl = json.loads((CUT / "placement.json").read_text(encoding="utf8"))
    (sx, sy), srot, slen = shoulder()
    g = lambda **k: k  # noqa: E731
    groups = [
        g(id="ShadowG", x=256, y=494),
        g(id="Root", x=RX, y=RY, scaleX=RS, scaleY=RS),
        # Face follows the head bone; rotation 90 turns the bone's "up" axis back to screen axes
        g(id="Face", parent="head", x=2, y=0, rotation=90),
        g(id="BlushL", parent="Face", x=-122, y=-42, opacity=0), g(id="BlushR", parent="Face", x=122, y=-42, opacity=0),
        g(id="EyeL", parent="Face", x=-76, y=-96), g(id="EyeR", parent="Face", x=76, y=-96),
        g(id="EyeLOpen", parent="EyeL", x=0, y=EYE_DROP), g(id="EyeROpen", parent="EyeR", x=0, y=EYE_DROP),
        g(id="IrisL", parent="EyeLOpen", x=0, y=-EYE_DROP), g(id="IrisR", parent="EyeROpen", x=0, y=-EYE_DROP),
        g(id="ClosedL", parent="EyeL", x=0, y=0, opacity=0), g(id="ClosedR", parent="EyeR", x=0, y=0, opacity=0),
        g(id="HappyL", parent="EyeL", x=0, y=0, opacity=0), g(id="HappyR", parent="EyeR", x=0, y=0, opacity=0),
        g(id="BrowL", parent="Face", x=-76, y=-166), g(id="BrowR", parent="Face", x=76, y=-166),
        g(id="Nose", parent="Face", x=0, y=-66),
        g(id="Mouth", parent="Face", x=0, y=-42),
        g(id="MouthSmile", parent="Mouth", x=0, y=0),
        g(id="MouthClosed", parent="Mouth", x=0, y=0, opacity=0),
        g(id="MouthO", parent="Mouth", x=0, y=0, opacity=0),
        g(id="NoseArt", parent="Nose", x=-24.16, y=-17.92, scaleX=0.16, scaleY=0.16),
        g(id="MouthOpenArt", parent="MouthSmile", x=-42.18, y=-13.3, scaleX=0.19, scaleY=0.19),
    ]
    for i, (x, y) in enumerate([(64, 170), (448, 150), (120, 90)]):
        groups.append(g(id=f"Heart{i}", x=x, y=y, opacity=0))
    for i, (x, y) in enumerate([(140, 170), (372, 160), (120, 300), (392, 290)]):
        groups.append(g(id=f"Spark{i}", x=x, y=y, opacity=0))
    for i in range(3):
        groups.append(g(id=f"Ring{i}", x=256, y=190, opacity=0))

    # bones (Root space). Child bones start at the parent's tip unless x/y are given in the
    # parent's local frame (x along the parent bone, y to its right).
    bones = [
        g(id="hip", parent="Root", x=0, y=-80, rotation=-90, length=70),
        g(id="chest", parent="hip", length=140),
        g(id="head", parent="chest", length=250),
        g(id="earL1", parent="head", x=188, y=-104, rotation=-16, length=80),
        g(id="earL2", parent="earL1", length=80),
        g(id="earR1", parent="head", x=188, y=104, rotation=16, length=80),
        g(id="earR2", parent="earR1", length=80),
        # shoulder pivot = centre of the sleeve's shoulder ball («نقطة الدوران في نص المفصل»)
        g(id="uArmL", parent="chest", x=sx, y=sy, rotation=srot, length=slen),
        g(id="lArmL", parent="uArmL", length=slen),
        g(id="uArmR", parent="chest", x=sx, y=-sy, rotation=-srot, length=slen),
        g(id="lArmR", parent="uArmR", length=slen),
        g(id="legL", parent="hip", x=-10, y=-58, rotation=180, length=80),
        g(id="legR", parent="hip", x=-10, y=58, rotation=180, length=80),
        g(id="tail1", parent="hip", x=-36, y=112, rotation=32, length=66),
        g(id="tail2", parent="tail1", length=66),
        g(id="tail3", parent="tail2", length=66),
    ]

    # Rive ignores x/y on a bone whose parent is a bone: it always starts at the parent's tip. In the old v4 rig
    # that put the shoulders, ear bases, tail base and hips all at a bone tip (the arms swung from the
    # neck, so a raised arm rose from behind the head). Every offset joint now hangs on a short "link"
    # bone that runs from the parent's tip to the real joint, so it truly turns around its own joint
    # («نقطة الدوران في نص المفصل»). Link bones are in no mesh, so they never bend the art.
    lens = {b["id"]: b["length"] for b in bones}
    out = []
    for b in bones:
        if b["parent"] != "Root" and ("x" in b or "y" in b):
            dx, dy = b.pop("x", 0) - lens[b["parent"]], b.pop("y", 0)
            lrot = math.degrees(math.atan2(dy, dx))
            out.append(g(id=f"{b['id']}Link", parent=b["parent"], rotation=round(lrot, 3), length=round(math.hypot(dx, dy), 3)))
            b["parent"] = f"{b['id']}Link"
            b["rotation"] = round((b.get("rotation", 0) - lrot + 180) % 360 - 180, 3)
            LINK_ROT[b["id"]] = round(lrot, 3)
        out.append(b)
    bones = out

    def img(name, mesh_bones, cols, rows, z, iid=None, opacity=None):
        p = pl[name]
        d = {"id": iid or f"{name}Img", "pngPath": str(CUT / f"{name}.png").replace("\\", "/"), "parent": "Root",
             "x": round((p["cx"] - RX) / RS, 2), "y": round((p["cy"] - RY) / RS, 2), "scale": round(0.5 / RS, 5),
             "z": z, "mesh": {"columns": cols, "rows": rows, "bones": mesh_bones}}
        if opacity is not None:
            d["opacity"] = opacity
        return d

    # Each arm IS the hoodie sleeve (shoulder ball + sleeve + cuff + paw) and is drawn in FRONT of the
    # sleeveless torso and BEHIND the head. The shoulders sit below the chin, so the sleeve is always seen
    # growing out of the hoodie's shoulder, at every angle («الجسم والدراعين قطعة واحدة»). No draw-order swap.
    images = [
        img("tail", ["tail1", "tail2", "tail3"], 6, 6, 1000),
        img("torso", ["hip", "chest", "legL", "legR"], 8, 10, 1001),
        img("armL", ["uArmL", "lArmL"], 4, 6, 1002),
        img("armR", ["uArmR", "lArmR"], 4, 6, 1003),
        img("head", ["head", "earL1", "earL2", "earR1", "earR2"], 10, 8, 1004),
    ]
    return {"groups": groups, "bones": bones, "images": images}


def main():
    (SRC / "v5_face.fragment.json").write_text(json.dumps(face_fragment()), encoding="utf8")
    print(json.dumps(rig(), separators=(",", ":")))


if __name__ == "__main__":
    main()

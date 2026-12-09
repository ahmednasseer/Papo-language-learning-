"""Builds the vector art of Papo v2 (the wolf pup) as one Rive scene fragment.

Run from the project root:  python tools/brand/build_papo_rig_art.py
Reads the per-part fragments in rive/papo-wolf/src/parts/ (made from
brand/papo-wolf/svg/parts/*.svg with the rive MCP tool riv_import_svg) and writes
  rive/papo-wolf/src/art.fragment.json  - every shape in draw order, parented to
                                          the rig's groups ("<Part>Art")
  rive/papo-wolf/src/art.groups.json    - the "<Part>Art" groups that place each
                                          SVG part on its pivot (pivots themselves
                                          live in the scene spec).
Coordinates: body space = front view pixels with the origin between the feet.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "rive" / "papo-wolf" / "src"

FUR = "#7B81E2"
CREAM = "#FDF3E6"
INK = "#3E1985"

# part: (pivot group, svg anchor x, y, scale, rotation deg, shape ids to drop, where the anchor lands in pivot space)
PARTS = {
    "Tail": ("TailPivot", 250, 930, 0.19, 0, [], (0, 0)),
    "LegL": ("LegL", 290, 60, 0.21, 0, [], (0, 0)),
    "LegR": ("LegR", 290, 60, 0.21, 0, [], (0, 0)),
    "ChestFluff": ("Body", 610, 300, 0.15, 0, [], (0, 10)),
    "Hoodie": ("Body", 556, 429, 0.25, 0, [], (0, -92)),
    "EarL": ("EarL", 470, 760, 0.2, -4, ["earL_p2"], (0, 0)),
    "EarR": ("EarR", 300, 760, 0.2, 4, [], (0, 0)),
    "Head": ("Head", 744, 483, 0.275, 0, [], (0, -130)),
    "Tuft": ("Tuft", 456, 560, 0.14, 0, [], (0, 0)),
    "Nose": ("Nose", 151, 112, 0.16, 0, [], (0, 0)),
    "MouthOpen": ("MouthSmile", 222, 70, 0.19, 0, [], (0, 0)),
    "ArmL": ("ArmL", 405, 170, 0.27, -18, [], (0, 0)),
    "ArmR": ("ArmR", 160, 160, 0.27, 18, [], (0, 0)),
}
# Draw order (back to front). Self-drawn shapes are added by the scene spec.
ORDER = ["Tail", "LegL", "LegR", "ChestFluff", "Hoodie", "SHOULDERS", "EarL", "EarR", "Head",
         "Tuft", "FACE", "Nose", "MouthOpen", "MOUTHS", "ArmL", "ArmR", "FX"]


def tangent_path(pts, closed=False):
    """Smooth cubic path through points (Catmull-Rom style handles)."""
    out = []
    n = len(pts)
    for i, (x, y) in enumerate(pts):
        if closed:
            px, py = pts[i - 1]
            nx, ny = pts[(i + 1) % n]
        else:
            px, py = pts[max(i - 1, 0)]
            nx, ny = pts[min(i + 1, n - 1)]
        ang = math.degrees(math.atan2(ny - py, nx - px))
        dprev = math.dist((x, y), pts[i - 1] if (closed or i > 0) else (x, y)) / 3
        dnext = math.dist((x, y), pts[(i + 1) % n] if (closed or i < n - 1) else (x, y)) / 3
        out.append({"x": round(x, 2), "y": round(y, 2),
                    "cubic": {"rotation": round(ang, 2), "inRotation": round(ang + 180, 2),
                              "inDistance": round(dprev, 2), "outDistance": round(dnext, 2)}})
    return out


def arc(cx, cy, rx, ry, a0, a1, n=7):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * k / (n - 1))),
             cy + ry * math.sin(math.radians(a0 + (a1 - a0) * k / (n - 1)))) for k in range(n)]


def stroke_path(id_, parent, pts, color=INK, w=7.0, closed=False):
    return {"id": id_, "type": "polygon", "x": 0, "y": 0, "parent": parent,
            "subpaths": [{"closed": closed, "points": tangent_path(pts, closed)}],
            "stroke": {"color": color, "thickness": w, "cap": "round", "join": "round"}}


def fill_path(id_, parent, pts, color, smooth=True):
    p = tangent_path(pts, True) if smooth else [{"x": round(x, 2), "y": round(y, 2)} for x, y in pts]
    return {"id": id_, "type": "polygon", "x": 0, "y": 0, "parent": parent,
            "subpaths": [{"closed": True, "points": p}], "fill": {"color": color}}


def ell(id_, parent, x, y, w, h, color, opacity=None):
    d = {"id": id_, "type": "ellipse", "x": x, "y": y, "width": w, "height": h,
         "parent": parent, "fill": {"color": color}}
    if opacity is not None:
        d["opacity"] = opacity
    return d


def face_shapes():
    sh = []
    for side, sx in (("L", -1), ("R", 1)):
        sh.append(ell(f"Blush{side}Dot", f"Blush{side}", 0, 0, 44, 22, "#FF8FB1"))
    for side, sx in (("L", -1), ("R", 1)):
        e = f"Eye{side}"
        # eye white, iris (look), two shines; everything clipped to the white
        sh.append(ell(f"{e}Mask", e, 0, 0, 92, 98, "#FFFFFF"))
        sh[-1]["opacity"] = 0.0
        sh.append(ell(f"{e}White", f"{e}Open", 0, 0, 92, 98, "#FCFAFD"))
        sh.append(ell(f"{e}IrisDisc", f"Iris{side}", -sx * 7, 3, 72, 80, INK))
        sh.append(ell(f"{e}Shine1", f"Iris{side}", -sx * 7 + 14, -16, 24, 26, "#FFFFFF"))
        sh.append(ell(f"{e}Shine2", f"Iris{side}", -sx * 7 - 14, 20, 10, 10, "#FFFFFF"))
        # lid: fur coloured slab that slides down, with a lash edge
        sh.append({"id": f"{e}LidSlab", "type": "rect", "x": 0, "y": -60, "width": 120, "height": 120,
                   "parent": f"Lid{side}", "fill": {"color": FUR}})
        sh.append({"id": f"{e}LidLash", "type": "rect", "x": 0, "y": -2, "width": 120, "height": 7,
                   "parent": f"Lid{side}", "fill": {"color": INK}})
        for k in (f"{e}White", f"{e}IrisDisc", f"{e}Shine1", f"{e}Shine2", f"{e}LidSlab", f"{e}LidLash"):
            next(x for x in sh if x["id"] == k)["clipBy"] = f"{e}Mask"
        # happy (closed, smiling) eye: an upward arc
        sh.append(stroke_path(f"{e}HappyArc", f"Happy{side}", arc(0, 14, 34, 30, 200, 340), w=9))
        # brow
        sh.append(stroke_path(f"Brow{side}Line", f"Brow{side}", arc(0, 16, 30, 16, 205, 335, 5), w=8))
    return sh


def mouth_shapes():
    sh = [stroke_path("MouthClosedLine", "MouthClosed", arc(0, -6, 26, 18, 20, 160), w=7)]
    # round "o" for the howl and for surprise
    sh.append(ell("MouthOHole", "MouthO", 0, 10, 34, 40, "#8E2A63"))
    sh.append(ell("MouthOTongue", "MouthO", 0, 22, 22, 14, "#FA6090"))
    return sh


def heart(cx, cy, s):
    pts = []
    for k in range(24):
        t = 2 * math.pi * k / 24
        x = 16 * math.sin(t) ** 3
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((cx + x * s, cy + y * s))
    return pts


def star(cx, cy, r):
    pts = []
    for k in range(8):
        a = math.radians(-90 + 45 * k)
        rr = r if k % 2 == 0 else r * 0.32
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return pts


TAIL_CUT = (520, 560)        # svg point where the tail bends (inside the fur)
TAIL_AXIS = (630, -870)      # base -> tip direction in svg space
TAIL_JOINT = 330             # joint cap diameter (svg units), hides the bend


def half_plane(id_, parent, c, u, side):
    ux, uy = u
    n = math.hypot(ux, uy)
    ux, uy = ux / n, uy / n
    nx, ny = -uy, ux
    big = 3000
    ox, oy = c[0] + ux * 10 * side, c[1] + uy * 10 * side  # 10 units overlap past the cut
    if side < 0:
        ox, oy = c[0] + ux * 10, c[1] + uy * 10
        pts = [(ox + nx * big, oy + ny * big), (ox - nx * big, oy - ny * big),
               (ox - nx * big - ux * big, oy - ny * big - uy * big), (ox + nx * big - ux * big, oy + ny * big - uy * big)]
    else:
        ox, oy = c[0] - ux * 10, c[1] - uy * 10
        pts = [(ox + nx * big, oy + ny * big), (ox - nx * big, oy - ny * big),
               (ox - nx * big + ux * big, oy - ny * big + uy * big), (ox + nx * big + ux * big, oy + ny * big + uy * big)]
    d = fill_path(id_, parent, pts, "#FFFFFF", smooth=False)
    d["opacity"] = 0.0
    return d


def tail_shapes(frag):
    """Tail in two segments: base (TailArt) and tip (TailTipArt), joined by a fur cap."""
    out = [half_plane("TailBaseMask", "TailArt", TAIL_CUT, TAIL_AXIS, -1)]
    for sh in frag["shapes"]:
        b = dict(sh, id=sh["id"] + "_base", parent="TailArt", clipBy="TailBaseMask")
        out.append(b)
    out.append(ell("TailJoint", "TailArt", TAIL_CUT[0], TAIL_CUT[1], TAIL_JOINT, TAIL_JOINT, FUR))
    out.append(half_plane("TailTipMask", "TailTipArt", TAIL_CUT, TAIL_AXIS, 1))
    for sh in frag["shapes"]:
        out.append(dict(sh, id=sh["id"] + "_tip", parent="TailTipArt", clipBy="TailTipMask"))
    return out


def shoulder_shapes():
    # ball joints in sleeve colour: arms rotate around them, so the sleeve never detaches
    return [ell("ShoulderLCap", "Body", -112, -150, 70, 74, "#7639F5"),
            ell("ShoulderRCap", "Body", 112, -150, 70, 74, "#7639F5")]


def fx_shapes():
    sh = [ell("ShadowDisc", "ShadowG", 0, 0, 220, 26, "#2A1F5C")]
    sh[-1]["opacity"] = 0.16
    for i in range(3):
        sh.append(fill_path(f"Heart{i}Shape", f"Heart{i}", heart(0, 0, 1.6), "#FF6FA0"))
    for i in range(4):
        sh.append(fill_path(f"Spark{i}Shape", f"Spark{i}", star(0, 0, 14), "#FFD45C", smooth=False))
    for i in range(3):
        sh.append({"id": f"Ring{i}Shape", "type": "ellipse", "x": 0, "y": 0, "width": 120, "height": 120,
                   "parent": f"Ring{i}", "stroke": {"color": "#B98AFC", "thickness": 8}})
    return sh


# Rig pivots (id, parent, x, y, extra). Body space: origin between the feet.
PIVOTS = [
    ("ShadowG", None, 256, 494, {}),
    ("Root", None, 256, 492, {"scaleX": 0.64, "scaleY": 0.64}),
    ("LegL", "Root", -58, -90, {}), ("LegR", "Root", 58, -90, {}),
    ("Body", "Root", 0, -110, {}),
    ("TailPivot", "Body", 112, 66, {}),
    ("TailTip", "TailPivot", 0, 0, {}),  # moved to the cut point in main()
    ("Head", "Body", 0, -182, {}),
    ("EarL", "Head", -104, -186, {}), ("EarR", "Head", 104, -186, {}),
    ("Tuft", "Head", 0, -246, {}),
    ("Face", "Head", 0, 0, {}),
    ("BlushL", "Face", -122, -42, {"opacity": 0}), ("BlushR", "Face", 122, -42, {"opacity": 0}),
    ("EyeL", "Face", -76, -96, {}), ("EyeR", "Face", 76, -96, {}),
    ("EyeLOpen", "EyeL", 0, 0, {}), ("EyeROpen", "EyeR", 0, 0, {}),
    ("IrisL", "EyeLOpen", 0, 0, {}), ("IrisR", "EyeROpen", 0, 0, {}),
    ("LidL", "EyeL", 0, -110, {}), ("LidR", "EyeR", 0, -110, {}),
    ("HappyL", "EyeL", 0, 0, {"opacity": 0}), ("HappyR", "EyeR", 0, 0, {"opacity": 0}),
    ("BrowL", "Face", -76, -166, {}), ("BrowR", "Face", 76, -166, {}),
    ("Nose", "Face", 0, -66, {}),
    ("Mouth", "Face", 0, -42, {}),
    ("MouthSmile", "Mouth", 0, 0, {}),
    ("MouthClosed", "Mouth", 0, 0, {"opacity": 0}),
    ("MouthO", "Mouth", 0, 0, {"opacity": 0}),
    ("ArmL", "Body", -112, -150, {}), ("ArmR", "Body", 112, -150, {}),
    ("Heart0", None, 200, 150, {"opacity": 0}), ("Heart1", None, 312, 130, {"opacity": 0}),
    ("Heart2", None, 256, 110, {"opacity": 0}),
    ("Spark0", None, 140, 170, {"opacity": 0}), ("Spark1", None, 372, 160, {"opacity": 0}),
    ("Spark2", None, 120, 300, {"opacity": 0}), ("Spark3", None, 392, 290, {"opacity": 0}),
    ("Ring0", None, 256, 200, {"opacity": 0}), ("Ring1", None, 256, 200, {"opacity": 0}),
    ("Ring2", None, 256, 200, {"opacity": 0}),
]


def main() -> None:
    groups, shapes = [], []
    for gid, parent, x, y, extra in PIVOTS:
        g = {"id": gid, "x": x, "y": y, **extra}
        if parent:
            g["parent"] = parent
        groups.append(g)
    for part in ORDER:
        if part == "FACE":
            shapes.extend(face_shapes())
            continue
        if part == "MOUTHS":
            shapes.extend(mouth_shapes())
            continue
        if part == "SHOULDERS":
            shapes.extend(shoulder_shapes())
            continue
        if part == "Tail":
            pivot, ax, ay, sc, rot, drop, (tx, ty) = PARTS[part]
            frag = json.loads((SRC / "parts" / "Tail.scene.json").read_text(encoding="utf8"))
            bx, by = tx - ax * sc, ty - ay * sc
            groups.append({"id": "TailArt", "parent": pivot, "x": round(bx, 2), "y": round(by, 2),
                           "rotation": 0, "scaleX": sc, "scaleY": sc})
            tip = next(g for g in groups if g["id"] == "TailTip")
            tip["x"], tip["y"] = round(bx + sc * TAIL_CUT[0], 2), round(by + sc * TAIL_CUT[1], 2)
            groups.append({"id": "TailTipArt", "parent": "TailTip", "x": round(-sc * TAIL_CUT[0], 2),
                           "y": round(-sc * TAIL_CUT[1], 2), "rotation": 0, "scaleX": sc, "scaleY": sc})
            shapes.extend(tail_shapes(frag))
            continue
        if part == "FX":
            shapes = fx_shapes()[:1] + shapes + fx_shapes()[1:]
            continue
        pivot, ax, ay, s, rot, drop, (tx, ty) = PARTS[part]
        frag = json.loads((SRC / "parts" / f"{part}.scene.json").read_text(encoding="utf8"))
        r = math.radians(rot)
        # art group: svg point q -> pivot space  p + R*s*q ; anchor lands on pivot origin
        px = tx - (math.cos(r) * ax - math.sin(r) * ay) * s
        py = ty - (math.sin(r) * ax + math.cos(r) * ay) * s
        art = f"{part}Art"
        groups.append({"id": art, "parent": pivot, "x": round(px, 2), "y": round(py, 2),
                       "rotation": rot, "scaleX": s, "scaleY": s})
        for sh in frag["shapes"]:
            if sh["id"] in drop:
                continue
            sh = dict(sh)
            sh["parent"] = art
            shapes.append(sh)
    (SRC / "art.fragment.json").write_text(json.dumps({"sourceWidth": 512, "sourceHeight": 512, "shapes": shapes}), encoding="utf8")
    (SRC / "art.groups.json").write_text(json.dumps(groups, indent=0), encoding="utf8")
    print(json.dumps(groups, separators=(",", ":")))


if __name__ == "__main__":
    main()

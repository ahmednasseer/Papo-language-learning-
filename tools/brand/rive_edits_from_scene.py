"""Print riv_edit setKeyframes ops for chosen tracks of a generated scene (papo_motion_v5.py output).

Usage: python tools/brand/rive_edits_from_scene.py <scene.json> <animation> <target.property> [...]
riv_create puts the easing on the key a motion ARRIVES at; riv_edit on the key it LEAVES
(«الـ easing على الكي الصح»), so every easing moves one key earlier here.
"""
import json
import sys

scene = json.load(open(sys.argv[1], encoding="utf8"))
anim = next(a for a in scene["animations"] if a["name"] == sys.argv[2])
want = set(sys.argv[3:])
ops = []
for t in anim["tracks"]:
    if f'{t["target"]}.{t["property"]}' not in want:
        continue
    kf = t["keyframes"]
    keys = []
    for i, k in enumerate(kf):
        e = kf[i + 1].get("easing", "linear") if i + 1 < len(kf) else "hold"
        keys.append({"frame": k["frame"], "value": round(k["value"], 3), "easing": e})
    ops.append({"op": "setKeyframes", "name": t["target"], "animation": anim["name"],
                "property": t["property"], "keyframes": keys})
print(json.dumps(ops, separators=(",", ":")))

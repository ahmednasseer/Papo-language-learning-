"""Print a generated scene compactly for riv_create (which takes the scene inline only).
Drops Root scale tracks that stay at the rest 0.64 (squash now lives in the chest mesh).
Usage: python tools/brand/print_scene.py rive/papo-wolf/src/papo_<name>.scene.json
"""
import json
import sys

s = json.load(open(sys.argv[1], encoding="utf8"))
for a in s["animations"]:
    a["tracks"] = [t for t in a["tracks"] if not (t["target"] == "Root" and t["property"] in ("scaleX", "scaleY")
                   and all(abs(k["value"] - .64) < .003 for k in t["keyframes"]))]
    for t in a["tracks"]:
        for k in t["keyframes"]:
            v = round(k["value"], 3)
            k["value"] = int(v) if v == int(v) else v
print(json.dumps(s, separators=(",", ":")))

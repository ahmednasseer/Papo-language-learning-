"""Finds where each Papo part sits on the front view of the turnaround.

Run from the project root:  python tools/brand/place_parts.py
Writes brand/papo-wolf/svg/placements.json: for every part, its top-left and
scale on the front view (1x pixels of 01-turnaround.webp), found by masked
template matching over a range of scales.
"""

from __future__ import annotations

import json
from pathlib import Path

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "brand" / "papo-wolf"
OUT = SRC / "svg" / "placements.json"

# Front view = first figure of the turnaround sheet.
FRONT = (0, 0, 470, 800)  # x, y, w, h in turnaround pixels (1x)


def read(path: Path) -> np.ndarray:
    from PIL import Image

    return cv2.cvtColor(np.array(Image.open(path).convert("RGB")), cv2.COLOR_RGB2BGR)


def main() -> None:
    sheet = read(SRC / "04-parts.webp")
    turn = read(SRC / "01-turnaround.webp")
    fx, fy, fw, fh = FRONT
    front = turn[fy:fy + fh, fx:fx + fw]
    # Part boxes come from the vectorizer's log order (same blobs, same order).
    import importlib.util

    spec = importlib.util.spec_from_file_location("vp", ROOT / "tools" / "brand" / "vectorize_parts.py")
    vp = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(vp)
    mask = vp.foreground(sheet)
    joined = cv2.dilate(mask, np.ones((9, 9), np.uint8))
    n, labels, stats, cents = cv2.connectedComponentsWithStats(joined)
    big = [i for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] >= vp.MIN_PART]
    for i in range(1, n):
        if i not in big and stats[i, cv2.CC_STAT_AREA] > 30:
            near = min(big, key=lambda j: np.hypot(*(cents[i] - cents[j])))
            labels[labels == i] = near
    big.sort(key=lambda i: (round(stats[i, cv2.CC_STAT_TOP] / 140), stats[i, cv2.CC_STAT_LEFT]))

    out = {}
    for name, i in zip(vp.NAMES, big):
        ys, xs = np.where(labels == i)
        pad = 6
        x0, y0 = max(0, xs.min() - pad), max(0, ys.min() - pad)
        x1, y1 = min(sheet.shape[1], xs.max() + pad), min(sheet.shape[0], ys.max() + pad)
        tpl = sheet[y0:y1, x0:x1]
        tmask = np.where(labels[y0:y1, x0:x1] == i, mask[y0:y1, x0:x1], 0).astype(np.uint8)
        best = (-1.0, 0, 0, 1.0)
        for s in np.arange(0.18, 0.95, 0.01):
            t = cv2.resize(tpl, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
            m = cv2.resize(tmask, None, fx=s, fy=s, interpolation=cv2.INTER_NEAREST)
            if t.shape[0] >= fh or t.shape[1] >= fw or m.sum() == 0:
                continue
            r = cv2.matchTemplate(front, t, cv2.TM_CCORR_NORMED, mask=m)
            r[~np.isfinite(r)] = 0
            _, v, _, loc = cv2.minMaxLoc(r)
            if v > best[0]:
                best = (float(v), int(loc[0]), int(loc[1]), float(s))
        score, bx, by, bs = best
        out[name] = {"x": bx, "y": by, "scale": round(bs, 3), "score": round(score, 3),
                     "w": round((x1 - x0) * bs, 1), "h": round((y1 - y0) * bs, 1)}
        print(f"{name:12s} score={score:.3f} at ({bx},{by}) scale={bs:.2f}")
    OUT.write_text(json.dumps(out, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()

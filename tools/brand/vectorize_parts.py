"""Turns Papo's AI reference images into clean SVGs, free and offline.

Uses vtracer (MIT, github.com/visioncortex/vtracer). Run from the project root:
    python tools/brand/vectorize_parts.py

- every image in brand/papo-wolf/ -> brand/papo-wolf/svg/<name>.svg
- 04-parts.webp is also cut into one SVG per part -> brand/papo-wolf/svg/parts/
  (parts are found as separate blobs on the white background, «كل حاجة في مكانها»).
"""

from __future__ import annotations

import sys
from pathlib import Path

import cv2
import numpy as np
import vtracer

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "brand" / "papo-wolf"
OUT = SRC / "svg"
PARTS = OUT / "parts"
TMP = OUT / "_tmp"

# Tuned for flat-colour mascot art: few colours, smooth curves, no specks.
CFG = vtracer.Config(
    clustering="color-cluster",
    hierarchical="stacked",
    mode="spline",
    filter_speckle=6,
    color_precision=6,
    layer_difference=24,
    corner_threshold=60,
    length_threshold=4.0,
    max_iterations=10,
    splice_threshold=45,
    path_precision=2,
    max_colors=14,
    optimize=2,
)

# Parts are traced at 3x and keep small inner details (pocket, toe lines).
PART_CFG = vtracer.Config(
    clustering="color-cluster",
    hierarchical="stacked",
    mode="spline",
    filter_speckle=30,
    color_precision=7,
    layer_difference=8,
    corner_threshold=60,
    length_threshold=4.0,
    max_iterations=10,
    splice_threshold=45,
    path_precision=2,
    optimize=2,
)


def read(path: Path) -> np.ndarray:
    img = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if img is None:  # OpenCV builds without webp: decode through Pillow
        from PIL import Image

        img = cv2.cvtColor(np.array(Image.open(path).convert("RGB")), cv2.COLOR_RGB2BGR)
    return img


def flatten(bgr: np.ndarray, mask: np.ndarray, k: int = 6, blur: int = 7) -> np.ndarray:
    """Snaps a part to its few real colours (k-means), so the in-between edge
    shades don't trace as ragged extra layers. Flat mascot art has 2-5 colours."""
    smooth = cv2.medianBlur(bgr, blur)
    px = smooth[mask > 0].reshape(-1, 3).astype(np.float32)
    # How many real colours: coarse colour bins holding at least 4% of the part.
    bins = (px // 32).astype(np.int32)
    _, counts = np.unique(bins, axis=0, return_counts=True)
    k = int(max(1, min(k, (counts >= 0.04 * len(px)).sum())))
    crit = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 1.0)
    _, lab, centers = cv2.kmeans(px, k, None, crit, 3, cv2.KMEANS_PP_CENTERS)
    lab = lab.ravel()
    # A colour that lives almost only on the outer rim is anti-aliasing, not
    # a real colour of the part: give its pixels to the nearest real colour.
    rim = (mask > 0) & (cv2.erode(mask, np.ones((5, 5), np.uint8)) == 0)
    on_rim = rim[mask > 0]
    real = [c for c in range(k) if (lab == c).any() and on_rim[lab == c].mean() < 0.6]
    if real and len(real) < k:
        for c in set(range(k)) - set(real):
            near = min(real, key=lambda r: float(np.linalg.norm(centers[c] - centers[r])))
            lab[lab == c] = near
    out = smooth.copy()
    out[mask > 0] = centers.astype(np.uint8)[lab]
    return out


def to_rgba(bgr: np.ndarray, mask: np.ndarray) -> np.ndarray:
    rgba = cv2.cvtColor(bgr, cv2.COLOR_BGR2BGRA)
    rgba[:, :, 3] = mask
    return rgba


def trace(png: Path, svg: Path) -> None:
    vtracer.convert_file(str(png), str(svg), CFG)


def foreground(bgr: np.ndarray) -> np.ndarray:
    """Anything that is not the near-white paper. Eye whites touch the paper,
    so holes inside each blob are filled afterwards."""
    near_white = np.all(bgr >= 244, axis=2)
    mask = np.where(near_white, 0, 255).astype(np.uint8)
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
    contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    filled = np.zeros_like(mask)
    cv2.drawContours(filled, contours, -1, 255, thickness=cv2.FILLED)
    return filled


def whole_images() -> None:
    for img in sorted(SRC.glob("*.webp")):
        bgr = read(img)
        png = TMP / (img.stem + ".png")
        cv2.imwrite(str(png), to_rgba(bgr, foreground(bgr)))
        trace(png, OUT / (img.stem + ".svg"))
        print("svg:", img.stem)


# Names in reading order of 04-parts.webp, as in the Rive spec (plan board 5).
# L/R = left/right on screen.
NAMES = [
    "Tuft", "Head", "EarL", "EarR",
    "EyeL", "EyeR", "LidL", "LidR", "BrowL", "BrowR", "Nose", "MouthOpen", "MouthClosed",
    "ChestFluff", "ArmL", "Hoodie", "ArmR", "Tail",
    "LegL", "LegR",
]
EYES = {"EyeL", "EyeR"}
UP = 3
MIN_PART = 1500  # smaller blobs are stray tips: merged into the nearest part


def parts() -> None:
    bgr = read(SRC / "04-parts.webp")
    mask = foreground(bgr)
    joined = cv2.dilate(mask, np.ones((9, 9), np.uint8))
    n, labels, stats, cents = cv2.connectedComponentsWithStats(joined)
    big = [i for i in range(1, n) if stats[i, cv2.CC_STAT_AREA] >= MIN_PART]
    for i in range(1, n):  # stray tips join the closest big part
        if i not in big and stats[i, cv2.CC_STAT_AREA] > 30:
            near = min(big, key=lambda j: np.hypot(*(cents[i] - cents[j])))
            labels[labels == i] = near
    big.sort(key=lambda i: (round(stats[i, cv2.CC_STAT_TOP] / 140), stats[i, cv2.CC_STAT_LEFT]))
    if len(big) != len(NAMES):
        sys.exit(f"found {len(big)} parts, expected {len(NAMES)}: check 04-parts.webp")
    for old in PARTS.glob("*.svg"):
        old.unlink()
    pad = 6
    for name, i in zip(NAMES, big):
        ys, xs = np.where(labels == i)
        x0, y0 = max(0, xs.min() - pad), max(0, ys.min() - pad)
        x1, y1 = min(bgr.shape[1], xs.max() + pad), min(bgr.shape[0], ys.max() + pad)
        part = np.where(labels[y0:y1, x0:x1] == i, mask[y0:y1, x0:x1], 0).astype(np.uint8)
        crop = bgr[y0:y1, x0:x1].copy()
        if name in EYES:  # the eye white touches the white paper: rebuild it
            hull = cv2.convexHull(cv2.findNonZero(part))
            cv2.fillConvexPoly(part, hull, 255)
            crop[(part == 255) & np.all(crop >= 244, axis=2)] = 255
        # Each pixel is (its flat colour) blended with white paper. Unmixing
        # gives a soft edge per colour (cream too); cutting it at half strength
        # at 3x follows the real outline instead of ragged pixel steps.
        flat = flatten(crop, part, blur=3)
        ink = (255 - crop.min(axis=2)).astype(np.float32)
        own = np.maximum(255 - flat.min(axis=2).astype(np.float32), 12)
        soft = np.clip(ink / own, 0, 1)
        soft[part == 0] = 0
        if name in EYES:
            soft[part > 0] = 1
        flat = cv2.resize(flat, None, fx=UP, fy=UP, interpolation=cv2.INTER_NEAREST)
        flat = cv2.medianBlur(flat, 7)
        soft = cv2.resize(soft, None, fx=UP, fy=UP, interpolation=cv2.INTER_CUBIC)
        soft = cv2.GaussianBlur(soft, (7, 7), 0)
        part = np.where(soft >= 0.5, 255, 0).astype(np.uint8)
        crop = flat
        png = TMP / f"{name}.png"
        cv2.imwrite(str(png), to_rgba(crop, part))
        vtracer.convert_file(str(png), str(PARTS / f"{name}.svg"), PART_CFG)
        print(f"{name}: x={x0} y={y0} w={x1 - x0} h={y1 - y0}")


if __name__ == "__main__":
    for d in (OUT, PARTS, TMP):
        d.mkdir(parents=True, exist_ok=True)
    whole_images()
    parts()
    sys.exit(0)

"""Papo v5 art: a sleeveless hoodie torso + two whole-sleeve arms that grow out of its shoulders.

Run from the project root:  python tools/brand/build_papo_v5_art.py
Reads  rive/papo-wolf/cut/layers/{torso,head,tail}.png + placement.json (layers rendered from the v3 vector art
       src/art.fragment.json by hiding groups with opacity and riv_render_frame at width 1024)
Writes rive/papo-wolf/cut/v5/{torso,armL,armR,head,tail}.png + placement.json + rig.json (shoulder pivots)

Why (owner feedback 2026-12-09): in the old v4 rig the hoodie had two flared "sleeves" with nothing coming out of
them, and each arm hid BEHIND the hoodie, so a raised arm seemed to grow from behind the head.
Fix, by design instead of a patch («الجسم والدراعين قطعة واحدة», «نقطة الدوران في نص المفصل»):
- The torso loses its flares: the hoodie body has plain rounded shoulders.
- Each arm IS the sleeve: shoulder ball + sleeve + cuff + paw, one image, drawn IN FRONT of the torso.
  The shoulder ball is a circle centred on the shoulder pivot and has the hoodie's own colour, so at any
  angle it covers the joint and the sleeve always grows out of the hoodie's shoulder.
- The head is drawn above the arms; the shoulders sit below the chin, so the joint is never hidden.
Coordinates: torso-PNG pixels (1024-wide render); artboard = torso top-left + px / 2.
"""
from __future__ import annotations

import json
import math
import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
V4 = ROOT / "rive" / "papo-wolf" / "cut" / "layers"   # layers rendered from the v3 vector art
V5 = ROOT / "rive" / "papo-wolf" / "cut" / "v5"

HOODIE = (127, 62, 250)
HOODIE_DARK = (100, 45, 230)
CUFF = (110, 50, 240)
PAW = (136, 139, 229)
PAW_DARK = (112, 115, 214)
SS = 4                       # supersampling for clean edges

MID = 173                    # the hoodie's centre line (torso px)
PIVOT = (80, 112)            # left shoulder pivot (torso px); right = mirrored
REST_DIR = (-58, 120)        # rest: the arm hangs a little outward, paw at hem height


def body_mask(a: np.ndarray) -> np.ndarray:
    """Original silhouette minus the sleeve flares (rows 90-212 get straight, softly curved sides)."""
    h, w = a.shape
    m = Image.new("L", (w * SS, h * SS), 0)
    d = ImageDraw.Draw(m)
    left, right = [], []
    for y in range(86, 216, 2):
        t = (y - 86) / 130
        bulge = 4 * math.sin(math.pi * t)          # a hint of belly, never a flare
        xl = 57 + (63 - 57) * t - bulge
        xr = 289 + (284 - 289) * t + bulge
        left.append((xl * SS, y * SS))
        right.append((xr * SS, y * SS))
    poly = [(0, 0), (w * SS, 0), (w * SS, 86 * SS)] + right + [(w * SS, 216 * SS), (w * SS, h * SS), (0, h * SS), (0, 216 * SS)] + left[::-1] + [(0, 86 * SS)]
    d.polygon(poly, fill=255)
    m = np.array(m.reduce(SS)).astype(np.float32) / 255
    return m


def torso():
    im = np.array(Image.open(V4 / "torso.png").convert("RGBA")).astype(np.float32)
    a = im[..., 3] / 255
    m = body_mask(a)
    # the old sleeve seams (dark diagonals at the sides) become plain hoodie
    h, w = a.shape
    yy, xx = np.mgrid[0:h, 0:w]
    dark = (np.abs(im[..., :3] - np.array(HOODIE_DARK)).sum(-1) < 40)
    side = ((xx < 94) | (xx > 252)) & (yy > 118) & (yy < 228)
    im[dark & side, :3] = HOODIE
    im[..., 3] = np.clip(a * m, 0, 1) * 255
    # soft light: the head casts a shadow on the hoodie's top, the hem casts one on the tummy
    # (volume like Duo's shading, still flat colours elsewhere)
    from scipy.ndimage import gaussian_filter
    sh = np.zeros((h, w), np.float32)
    sh[((xx - MID) / 78) ** 2 + ((yy - 12) / 30) ** 2 < 1] = .30          # under the chin
    hem = (yy > 238) & (yy < 252) & (xx > 70) & (xx < 278)
    sh[hem] = .22                                                           # under the hoodie hem
    sh = gaussian_filter(sh, 7)
    tint = np.array([60, 20, 150], np.float32)
    im[..., :3] = im[..., :3] * (1 - sh[..., None]) + tint * sh[..., None]
    return Image.fromarray(np.clip(im, 0, 255).astype(np.uint8))


def downsample(img: Image.Image, f: int) -> Image.Image:
    """Box-filter with premultiplied alpha: no light or dark fringe on the shoulder ball's edge."""
    a = np.array(img).astype(np.float32) / 255
    a[..., :3] *= a[..., 3:4]
    h, w = a.shape[0] // f, a.shape[1] // f
    a = a[:h * f, :w * f].reshape(h, f, w, f, 4).mean((1, 3))
    a[..., :3] /= np.maximum(a[..., 3:4], 1e-6)
    return Image.fromarray(np.clip(a * 255 + .5, 0, 255).astype(np.uint8))


def lerp(p, q, t):
    return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t)


def arm_left():
    """Draws the left arm in torso px on a padded canvas; returns (image, top-left offset in torso px)."""
    pad_x, pad_y, W, H = 80, 20, 260, 320       # canvas covers torso px x -80..180, y 20..340
    img = Image.new("RGBA", (W * SS, H * SS), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    L = math.hypot(*REST_DIR)
    u = (REST_DIR[0] / L, REST_DIR[1] / L)
    n = (u[1], -u[0])                           # across the arm, pointing toward the body

    def P(t, s):                                 # point t along the arm, s across it (s>0 = toward the body)
        x = PIVOT[0] + u[0] * t + n[0] * s
        y = PIVOT[1] + u[1] * t + n[1] * s
        return ((x + pad_x) * SS, (y - pad_y) * SS)

    def ell(t, s, rx, ry, col):
        cx, cy = P(t, s)
        ang = math.atan2(u[1], u[0])
        pts = [(cx + math.cos(k) * rx * SS * math.cos(ang) - math.sin(k) * ry * SS * math.sin(ang),
                cy + math.cos(k) * rx * SS * math.sin(ang) + math.sin(k) * ry * SS * math.cos(ang))
               for k in np.linspace(0, 2 * math.pi, 96)]
        d.polygon(pts, fill=col)

    # paw first (the cuff overlaps its top)
    ell(124, 1, 30, 27, PAW)
    ell(116, 20, 12, 11, PAW)                    # thumb bump on the inner side
    # sleeve tube: a soft taper, slightly fuller at the elbow
    ts = np.linspace(0, 104, 27)
    half = lambda t: 34 - 7 * (t / 104) + 2.5 * math.sin(math.pi * t / 104)  # noqa: E731
    outer = [P(t, -half(t)) for t in ts]
    inner = [P(t, half(t)) for t in ts]
    d.polygon(outer + inner[::-1], fill=HOODIE)
    # shoulder ball: a circle centred on the pivot, same colour as the hoodie («نقطة الدوران في نص المفصل»)
    cx, cy = P(0, 0)
    r = 36 * SS
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=HOODIE)
    # rounded sleeve end + cuff band
    ell(102, 0, 9, 29.5, HOODIE)
    ell(107, 0, 9, 30, CUFF)
    # a soft fold on the sleeve's inner side gives it volume against the same-coloured hoodie
    fold = [P(t, half(t) - 7 - 2 * math.sin(math.pi * (t - 44) / 56)) for t in np.linspace(44, 98, 20)]
    d.line(fold, fill=HOODIE_DARK, width=5 * SS, joint="curve")
    for p in (fold[0], fold[-1]):
        d.ellipse([p[0] - 2.5 * SS, p[1] - 2.5 * SS, p[0] + 2.5 * SS, p[1] + 2.5 * SS], fill=HOODIE_DARK)
    # a soft darker rim along the sleeve so the arm still reads when it crosses the same-coloured hoodie;
    # it fades out toward the shoulder, so the joint itself stays seamless
    rim = Image.new("RGBA", img.size, (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim)
    tr = np.linspace(0, 108, 28)
    rd.polygon([P(t, -half(t) - 3.5) for t in tr] + [P(t, half(t) + 3.5) for t in tr[::-1]], fill=HOODIE_DARK)
    yy, xx = np.mgrid[0:H * SS, 0:W * SS]
    tt = ((xx / SS - pad_x - PIVOT[0]) * u[0] + (yy / SS + pad_y - PIVOT[1]) * u[1])
    ramp = np.clip((tt - 30) / 26, 0, 1)
    ra = np.array(rim)
    ra[..., 3] = (ra[..., 3] * ramp).astype(np.uint8)
    rim = Image.fromarray(ra)
    rim.alpha_composite(img)
    img = downsample(rim, SS)
    bbox = img.getbbox()
    img = img.crop(bbox)
    return img, (bbox[0] - pad_x, bbox[1] + pad_y)


def main():
    V5.mkdir(parents=True, exist_ok=True)
    pl = json.loads((V4 / "placement.json").read_text(encoding="utf8"))
    t = torso()
    t.save(V5 / "torso.png")
    tp = pl["torso"]
    ox, oy = tp["cx"] - tp["w"] / 4, tp["cy"] - tp["h"] / 4          # torso top-left on the artboard
    out = {k: pl[k] for k in ("head", "tail", "torso")}
    for k in ("head", "tail"):
        shutil.copy(V4 / f"{k}.png", V5 / f"{k}.png")
    aL, (lx, ly) = arm_left()
    aL.save(V5 / "armL.png")
    aR = aL.transpose(Image.FLIP_LEFT_RIGHT)
    aR.save(V5 / "armR.png")
    rx = 2 * MID - (lx + aL.width)
    for name, im, x0 in (("armL", aL, lx), ("armR", aR, rx)):
        out[name] = {"cx": round(ox + (x0 + im.width / 2) / 2, 2), "cy": round(oy + (ly + im.height / 2) / 2, 2),
                     "w": im.width, "h": im.height}
    (V5 / "placement.json").write_text(json.dumps(out, indent=1), encoding="utf8")
    L = math.hypot(*REST_DIR)
    rig = {"pivotL": [round(ox + PIVOT[0] / 2, 2), round(oy + PIVOT[1] / 2, 2)],
           "pivotR": [round(ox + (2 * MID - PIVOT[0]) / 2, 2), round(oy + PIVOT[1] / 2, 2)],
           "restAngleFromDown": round(math.degrees(math.atan2(-REST_DIR[0], REST_DIR[1])), 2),
           "armLength": round(L / 2, 2)}                                   # artboard px
    (V5 / "rig.json").write_text(json.dumps(rig, indent=1), encoding="utf8")
    print(json.dumps(out), json.dumps(rig))


if __name__ == "__main__":
    main()

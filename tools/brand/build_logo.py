"""Builds Papo's logo («لوجو Papo») and every file made from it.

Run from the project root:   python tools/brand/build_logo.py
Needs Google Chrome or Microsoft Edge (headless) to turn SVG into PNG.

The mark: Papo's head is a speech bubble. A parrot repeats words, and the
app's promise is real speaking from day one, so the bubble (speaking) and the
face with the orange crest (Papo) are one shape. One focal element, no text,
brand indigo, readable as a silhouette at 48 px, nothing like an owl.

Writes:
  brand/papo-mark.svg              the icon artwork (1024, indigo background)
  brand/papo-mark-transparent.svg  the bubble only, for light or dark surfaces
  brand/papo-logo.svg              mark + "Papo" wordmark, horizontal
  brand/papo-logo-dark.svg         same for dark backgrounds
  brand/png/*.png                  the 1024 mark and the 512 px store icon
  app/android/.../mipmap-*         launcher icons (legacy + adaptive)
  app/android/.../drawable-nodpi/splash_papo.png
  app/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png
  app/ios/Runner/Assets.xcassets/LaunchImage.imageset/*.png
Colours come from app/tool/tokens/papo_tokens.json and the mascot palette
(replica/rive/papo-master.svg).
"""

from __future__ import annotations

import json
import shutil
import subprocess
import tempfile
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "app"
OUT = ROOT / "brand"
RES = APP / "android" / "app" / "src" / "main" / "res"
IOS = APP / "ios" / "Runner" / "Assets.xcassets"
TOK = json.loads((APP / "tool" / "tokens" / "papo_tokens.json").read_text(encoding="utf-8"))["color"]

BRAND = TOK["light"]["brand"]  # #4B3FD8
BRAND_DEEP = TOK["light"]["brandDeep"]  # #2E2690
CREAM = TOK["light"]["background"]  # #FFFBF5
INK = TOK["light"]["ink"]  # #1E1B2E
NIGHT = TOK["dark"]["background"]
# Mascot palette (replica/rive/papo-master.svg).
CREST = ("#FFA640", "#F28C28", "#D96B12", "#FFD08A", "#FFB45C")
IRIS, IRIS_RING = "#8A5A1C", "#5C3A12"
BEAK, BEAK_LIGHT = "#2B2640", "#6E6890"
CHEEK = "#F08FAA"
GLOW = "#5A4FE6"


# --- the mark ---------------------------------------------------------------

def mark_group(ring: str = CREAM) -> str:
    """Papo's head as a speech bubble on a 1024 grid, centred on (512, 548).

    Blue head and white eye patches from the mascot (replica/rive/papo-master.svg),
    the gold belly at the bottom, the orange crest on top, and a cream rim that
    turns the head into a speech bubble with a tail at the lower left.
    """
    crest = f"""
  <g transform="translate(520 292) scale(1.45) translate(-505 -262)">
    <path d="M520 262 C560 214 616 192 668 204 C684 208 684 224 670 230 C626 238 584 260 548 292 Z" fill="{CREST[2]}"/>
    <path d="M500 258 C520 192 568 146 628 138 C646 136 650 152 636 160 C592 182 556 220 534 276 Z" fill="{CREST[1]}"/>
    <path d="M628 138 C646 136 650 152 636 160 C614 172 592 190 574 212 C586 178 604 152 628 138 Z" fill="{CREST[4]}"/>
    <path d="M478 266 C468 204 486 146 530 110 C544 100 558 112 550 126 C522 168 510 214 512 270 Z" fill="{CREST[0]}"/>
    <path d="M530 110 C544 100 558 112 550 126 C540 142 532 160 526 178 C522 152 524 128 530 110 Z" fill="{CREST[3]}"/>
  </g>"""
    head = (
        "M512 262 C676 262 802 384 802 548 C802 712 676 834 512 834 "
        "C462 834 416 823 375 802 L262 852 C250 857 239 846 244 834 "
        "L284 742 C246 692 222 624 222 548 C222 384 348 262 512 262 Z"
    )
    shade = (
        "M700 330 C764 384 802 462 802 548 C802 712 676 834 512 834 "
        "C470 834 430 826 394 810 C590 806 742 690 754 524 C760 450 740 384 700 330 Z"
    )
    highlight = "M300 470 C318 386 386 316 470 298 C400 336 352 394 334 476 C322 478 306 476 300 470 Z"
    face = f"""
    <g transform="translate(512 560) scale(1.18) translate(-500 -490)">
      <ellipse cx="420" cy="462" rx="96" ry="80" fill="#F2F4FF"/>
      <ellipse cx="580" cy="462" rx="96" ry="80" fill="#F2F4FF"/>
      <ellipse cx="424" cy="452" rx="68" ry="72" fill="#FFFFFF"/>
      <ellipse cx="576" cy="452" rx="68" ry="72" fill="#FFFFFF"/>
      <circle cx="438" cy="462" r="47" fill="{IRIS}" stroke="#5E3A0E" stroke-width="5"/>
      <circle cx="562" cy="462" r="47" fill="{IRIS}" stroke="#5E3A0E" stroke-width="5"/>
      <circle cx="444" cy="458" r="30" fill="{INK}"/><circle cx="556" cy="458" r="30" fill="{INK}"/>
      <circle cx="458" cy="440" r="16" fill="#FFFFFF"/><circle cx="572" cy="440" r="16" fill="#FFFFFF"/>
      <circle cx="426" cy="486" r="6" fill="#FFFFFF" opacity=".85"/><circle cx="546" cy="486" r="6" fill="#FFFFFF" opacity=".85"/>
      <path transform="translate(0 -20)" d="M356 430 C368 394 398 378 428 380 C458 382 484 398 492 424 C470 410 446 404 424 404 C400 404 376 414 356 430 Z" fill="#3B5BDB"/>
      <path transform="translate(0 -20)" d="M644 430 C632 394 602 378 572 380 C542 382 516 398 508 424 C530 410 554 404 576 404 C600 404 624 414 644 430 Z" fill="#3B5BDB"/>
      <path transform="translate(0 -18)" d="M364 358 C390 340 428 336 458 346 C466 349 464 360 456 360 C428 356 398 360 372 372 C362 377 354 364 364 358 Z" fill="#22389E"/>
      <path transform="translate(0 -18)" d="M636 358 C610 340 572 336 542 346 C534 349 536 360 544 360 C572 356 602 360 628 372 C638 377 646 364 636 358 Z" fill="#22389E"/>
      <ellipse cx="346" cy="552" rx="36" ry="20" fill="#FF8FA3" opacity=".85"/>
      <ellipse cx="654" cy="552" rx="36" ry="20" fill="#FF8FA3" opacity=".85"/>
      <path d="M462 552 C478 570 522 572 538 556 C538 596 522 626 500 626 C478 626 462 596 462 552 Z" fill="#4A4466"/>
      <path d="M440 520 C446 474 554 474 560 520 C568 576 544 632 498 660 C508 620 502 590 470 574 C450 564 438 544 440 520 Z" fill="{BEAK}"/>
      <path d="M452 506 C466 486 532 486 548 506 C520 498 480 498 452 506 Z" fill="{BEAK_LIGHT}"/>
    </g>"""
    return f"""<g id="papo-mark">
  <defs><clipPath id="papo-head"><circle cx="512" cy="548" r="290"/></clipPath></defs>{crest}
  <path d="{head}" fill="{ring}" stroke="{ring}" stroke-width="56" stroke-linejoin="round"/>
  <g clip-path="url(#papo-head)">
    <rect x="200" y="240" width="640" height="640" fill="#3B5BDB"/>
    <path d="{shade}" fill="#2E48C2"/>
    <path d="{highlight}" fill="#5C7BF2"/>
    <ellipse cx="512" cy="905" rx="300" ry="200" fill="#F5B83D"/>
    <path d="M700 760 C690 800 650 834 600 850 L812 850 L812 700 Z" fill="#E09A1F" opacity=".45"/>
  </g>{face}
</g>"""


def mark_svg(size: int = 1024, background: bool = True, scale: float = 1.0, ring: str = CREAM) -> str:
    bg = ""
    if background:
        bg = (
            f'<rect width="1024" height="1024" fill="{BRAND}"/>'
            f'<circle cx="380" cy="330" r="470" fill="{GLOW}" opacity=".55"/>'
        )
    t = f"translate(512 560) scale({scale}) translate(-512 -560)"
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="{size}" height="{size}">'
        f'{bg}<g transform="{t}">{mark_group(ring)}</g></svg>\n'
    )


# --- the wordmark (Rubik ExtraBold outlines, no font needed) ----------------

def word_path(text: str, font_file: Path, height: float) -> tuple[str, float]:
    font = TTFont(font_file)
    gs = font.getGlyphSet()
    cmap = font.getBestCmap()
    upm = font["head"].unitsPerEm
    cap = font["OS/2"].sCapHeight or upm * 0.7
    s = height / cap
    pen = SVGPathPen(gs)
    x = 0.0
    hmtx = font["hmtx"]
    for ch in text:
        g = cmap[ord(ch)]
        tp = TransformPen(pen, (s, 0, 0, -s, x * s, height))
        gs[g].draw(tp)
        x += hmtx[g][0] - 10  # slightly tighter than default
    return pen.getCommands(), x * s


def logo_svg(dark: bool = False) -> str:
    d, w = word_path("Papo", APP / "assets" / "fonts" / "Rubik-ExtraBold.ttf", 300)
    ink = "#F4F2F8" if dark else BRAND
    mark = f'<g transform="translate(-40 -40) scale(0.56)">{mark_group(ring=CREAM if dark else BRAND)}</g>'
    total_w = 512 + 70 + w + 20
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 -10 {total_w:.0f} 532" width="{total_w:.0f}" height="532">'
        f'{mark}<path transform="translate(582 106)" d="{d}" fill="{ink}"/></svg>\n'
    )


# --- rendering ---------------------------------------------------------------

def browser() -> str:
    for c in (
        r"C:\Program Files\Google\Chrome\Application\chrome.exe",
        r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
        shutil.which("chrome") or "",
    ):
        if c and Path(c).exists():
            return c
    raise SystemExit("needs Chrome or Edge")


def render(svg: str, size: int, dest: Path, transparent: bool = False) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        page = Path(tmp) / "p.html"
        page.write_text(
            "<!doctype html><html><body style='margin:0;background:transparent'>"
            f"<div style='width:{size}px;height:{size}px'>"
            + svg.replace('width="1024" height="1024"', f'width="{size}" height="{size}"', 1)
            + "</div></body></html>",
            encoding="utf-8",
        )
        shot = Path(tmp) / "s.png"
        args = [
            browser(), "--headless=new", "--disable-gpu", "--hide-scrollbars",
            f"--window-size={size},{size}", f"--screenshot={shot}", page.as_uri(),
        ]
        if transparent:
            args.insert(2, "--default-background-color=00000000")
        subprocess.run(args, check=True, capture_output=True, timeout=120)
        Image.open(shot).convert("RGBA").crop((0, 0, size, size)).save(dest)


def main() -> None:
    OUT.mkdir(exist_ok=True)
    (OUT / "papo-mark.svg").write_text(mark_svg(), encoding="utf-8")
    (OUT / "papo-mark-transparent.svg").write_text(mark_svg(background=False), encoding="utf-8")
    (OUT / "papo-logo.svg").write_text(logo_svg(), encoding="utf-8")
    (OUT / "papo-logo-dark.svg").write_text(logo_svg(dark=True), encoding="utf-8")

    big = OUT / "png" / "papo-mark-1024.png"
    render(mark_svg(scale=0.92), 1024, big)
    Image.open(big).convert("RGB").resize((512, 512), Image.LANCZOS).save(OUT / "png" / "play-store-icon-512.png")

    # Android legacy icons: rounded square / circle cut from the full icon.
    from PIL import ImageDraw

    full = Image.open(big).convert("RGBA")
    for name, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
        d = RES / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        for round_, fname in ((False, "ic_launcher.png"), (True, "ic_launcher_round.png")):
            m = Image.new("L", (1024, 1024), 0)
            dr = ImageDraw.Draw(m)
            if round_:
                dr.ellipse((0, 0, 1023, 1023), fill=255)
            else:
                dr.rounded_rectangle((0, 0, 1023, 1023), radius=230, fill=255)
            icon = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
            icon.paste(full, (0, 0), m)
            icon.resize((px, px), Image.LANCZOS).save(d / fname)

    # Android adaptive: foreground (transparent, inside the 66/108 safe zone) + background.
    nodpi = RES / "drawable-nodpi"
    render(mark_svg(background=False, scale=0.76), 432, nodpi / "ic_launcher_foreground.png", transparent=True)
    bg = Image.new("RGBA", (432, 432), BRAND)
    glow = Image.open(big).convert("RGBA").resize((432, 432), Image.LANCZOS)
    # background = the indigo + glow without the bubble: render it plainly
    render(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">'
        f'<rect width="1024" height="1024" fill="{BRAND}"/><circle cx="380" cy="330" r="470" fill="{GLOW}" opacity=".55"/></svg>',
        432,
        nodpi / "ic_launcher_background.png",
    )
    del bg, glow
    any26 = RES / "mipmap-anydpi-v26"
    any26.mkdir(exist_ok=True)
    xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        "<!-- Generated by tools/brand/build_logo.py («لوجو Papo»). -->\n"
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@drawable/ic_launcher_background" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_foreground" />\n'
        "</adaptive-icon>\n"
    )
    for n in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (any26 / n).write_text(xml, encoding="utf-8", newline="\n")

    # Splash: the bubble on the cream/night background (Android 12 masks to a circle).
    render(mark_svg(background=False, scale=0.80, ring=BRAND), 576, nodpi / "splash_papo.png", transparent=True)
    night = RES / "drawable-night-nodpi"
    render(mark_svg(background=False, scale=0.80), 576, night / "splash_papo.png", transparent=True)

    # iOS app icons (no transparency allowed) and launch image.
    appicon = IOS / "AppIcon.appiconset"
    if appicon.exists():
        contents = json.loads((appicon / "Contents.json").read_text(encoding="utf-8"))
        for img in contents.get("images", []):
            fn = img.get("filename")
            if not fn:
                continue
            pt = float(img["size"].split("x")[0])
            sc = int(img["scale"].rstrip("x"))
            px = round(pt * sc)
            Image.open(big).convert("RGB").resize((px, px), Image.LANCZOS).save(appicon / fn)
    launch = IOS / "LaunchImage.imageset"
    if launch.exists():
        for fn, s in (("LaunchImage.png", 1), ("LaunchImage@2x.png", 2), ("LaunchImage@3x.png", 3)):
            render(mark_svg(background=False, scale=0.9, ring=BRAND), 160 * s, launch / fn, transparent=True)

    print("logo written to brand/, Android and iOS icons updated")


if __name__ == "__main__":
    main()

"""Builds Papo's own icon set («أيقونات Papo»): assets/icons/*.svg and
lib/ui/core/widgets/papo_icons.g.dart. Run from app/:

    python tool/icons/build_icons.py          # write
    python tool/icons/build_icons.py --check  # CI: fail when stale

One style for every icon: a 24×24 grid, 2px live area margin, 2px round
strokes for line icons, filled shapes only for the reward/brand icons whose
colour carries Papo's identity (flame, gem, XP bolt, chest, freeze, gifts).
Line icons use `currentColor` and take the colour of their context; brand
icons keep their palette from tool/tokens/papo_tokens.json.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

APP = Path(__file__).resolve().parents[2]
OUT_DIR = APP / "assets" / "icons"
DART = APP / "lib" / "ui" / "core" / "widgets" / "papo_icons.g.dart"
TOKENS = json.loads((APP / "tool" / "tokens" / "papo_tokens.json").read_text(encoding="utf-8"))
P = TOKENS["color"]["light"]

LINE_HEAD = (
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
    'stroke="#000" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
)
FILL_HEAD = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'

# name: (kind, body, mirror_in_rtl). kind: "line" | "solid" (mono fill) | "brand".
ICONS: dict[str, tuple[str, str, bool]] = {
    # Tab bar (A-Map).
    "home": ("line", '<path d="M3.5 10.5 12 4l8.5 6.5V19a1.5 1.5 0 0 1-1.5 1.5h-4.5v-6h-5v6H5A1.5 1.5 0 0 1 3.5 19z"/>', False),
    "practice": ("line", '<path d="M5 4.5A1.5 1.5 0 0 1 6.5 3H19v15H6.5A1.5 1.5 0 0 0 5 19.5z"/><path d="M5 19.5A1.5 1.5 0 0 0 6.5 21H19M9 8h6M9 12h4"/>', True),
    "ai": ("line", '<path d="M11 3.5l1.9 5.1L18 10.5l-5.1 1.9L11 17.5l-1.9-5.1L4 10.5l5.1-1.9z"/><path d="M18.5 15.5l.7 1.8 1.8.7-1.8.7-.7 1.8-.7-1.8-1.8-.7 1.8-.7z"/>', False),
    "live": ("line", '<rect x="3" y="6.5" width="12" height="11" rx="2"/><path d="M15 10.5l6-3v9l-6-3"/>', False),
    "me": ("line", '<circle cx="12" cy="8" r="4"/><path d="M4.5 20.5a7.5 7.5 0 0 1 15 0"/>', False),
    # Actions and navigation.
    "check": ("line", '<path d="M5 12.5l4.5 4.5L19 7"/>', False),
    "close": ("line", '<path d="M6 6l12 12M18 6L6 18"/>', False),
    "chevron": ("line", '<path d="M9 6l6 6-6 6"/>', True),
    "chevron_down": ("line", '<path d="M6 9l6 6 6-6"/>', False),
    "back": ("line", '<path d="M19 12H5M11 6l-6 6 6 6"/>', True),
    "plus": ("line", '<path d="M12 5v14M5 12h14"/>', False),
    "minus": ("line", '<path d="M5 12h14"/>', False),
    "send": ("line", '<path d="M21 3L10.5 13.5M21 3l-6.5 18-4-7.5L3 9.5z"/>', True),
    "replay": ("line", '<path d="M4 12a8 8 0 1 0 2.4-5.7"/><path d="M4 4v5h5"/>', False),
    "search": ("line", '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/>', False),
    "settings": ("line", '<circle cx="12" cy="12" r="3"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>', False),
    "bell": ("line", '<path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2H4.5z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>', False),
    "share": ("line", '<circle cx="17.5" cy="5.5" r="2.5"/><circle cx="6.5" cy="12" r="2.5"/><circle cx="17.5" cy="18.5" r="2.5"/><path d="M8.7 10.7l6.6-3.9M8.7 13.3l6.6 3.9"/>', False),
    "export": ("line", '<path d="M12 3v12M7.5 7.5L12 3l4.5 4.5"/><path d="M5 12v7.5A1.5 1.5 0 0 0 6.5 21h11a1.5 1.5 0 0 0 1.5-1.5V12"/>', False),
    "calendar": ("line", '<rect x="3.5" y="5" width="17" height="15.5" rx="2"/><path d="M3.5 10h17M8 3v4M16 3v4"/>', False),
    "trash": ("line", '<path d="M4 7h16M9.5 7V4.5h5V7M6.5 7l1 13.5h9l1-13.5M10 11v6M14 11v6"/>', False),
    "image": ("line", '<rect x="3.5" y="4.5" width="17" height="15" rx="2"/><circle cx="9" cy="10" r="1.8"/><path d="M20.5 16l-5-5-9 8.5"/>', False),
    "add_photo": ("line", '<path d="M13 4.5H5.5a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h11a2 2 0 0 0 2-2V11"/><path d="M18.5 2.5v6M15.5 5.5h6M18.5 16l-4-4-8 7.5"/>', False),
    "lock": ("line", '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>', False),
    "lock_open": ("line", '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 7.7-1.5"/>', False),
    "clock": ("line", '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>', False),
    "cloud_done": ("line", '<path d="M7 18.5a4.5 4.5 0 0 1-.6-9 6 6 0 0 1 11.4 1.6 4 4 0 0 1-.3 7.4z"/><path d="M9.5 13.5l2 2 3.5-3.5"/>', False),
    # Learning.
    "speaker": ("line", '<path d="M4 9.5v5h3.5l5 4V5.5l-5 4z"/><path d="M16 9a4 4 0 0 1 0 6M18.5 6.5a7.5 7.5 0 0 1 0 11"/>', False),
    # Papo AI call (P9-AiVoice).
    "memory": ("line", '<path d="M12 4.5a4 4 0 0 0-7.5 2A3.5 3.5 0 0 0 4 13a3.5 3.5 0 0 0 3.5 5.5H12zM12 4.5a4 4 0 0 1 7.5 2A3.5 3.5 0 0 1 20 13a3.5 3.5 0 0 1-3.5 5.5H12zM12 4.5v14"/>', False),
    "transcript": ("line", '<path d="M5.5 3.5h9l4 4v13h-13z"/><path d="M14.5 3.5v4h4M8.5 12h7M8.5 15.5h7M8.5 8.5h3"/>', True),
    "slow": ("line", '<path d="M3.5 15.5c0-4 3.5-7 7.5-7s7 3 7 6.5c0 .6-.4 1-1 1H3.5z"/><path d="M18 15l2.5-2.5a1.8 1.8 0 0 0-2.5-2.5M6 15.5L5 19M15 15.5l1 3.5"/>', True),
    "translate": ("line", '<path d="M3.5 5.5h9M8 3.5v2c0 4-2 7-4.5 8.5M5.5 9.5c1.2 2 3.2 3.5 5.5 4.5"/><path d="M12.5 20.5l4-9.5 4 9.5M14 17h5"/>', False),
    "help": ("line", '<circle cx="12" cy="12" r="8.5"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6v.6M12 17h.01"/>', False),
    "keyboard": ("line", '<rect x="2.5" y="6" width="19" height="12" rx="2"/><path d="M6.5 10h.01M10 10h.01M14 10h.01M17.5 10h.01M6.5 14h.01M17.5 14h.01M9.5 14h5"/>', False),
    "volume_off": ("line", '<path d="M4 9.5v5h3.5l5 4V5.5l-5 4z"/><path d="M16 9.5l5 5M21 9.5l-5 5"/>', False),
    "mic": ("line", '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>', False),
    "mic_off": ("line", '<path d="M15 10.5V6a3 3 0 0 0-5.7-1.3M9 9v2a3 3 0 0 0 4.6 2.5M5 11a7 7 0 0 0 11.3 5.5M19 11a7 7 0 0 1-.6 2.8M12 18v3M3.5 3.5l17 17"/>', False),
    "stop": ("solid", '<rect x="6" y="6" width="12" height="12" rx="2.5"/>', False),
    "play": ("line", '<circle cx="12" cy="12" r="8.5"/><path d="M10 8.5v7l5.5-3.5z" fill="#000"/>', False),
    "book": ("line", '<path d="M12 6.5C10 5 7 4.5 3.5 5v13.5c3.5-.5 6.5 0 8.5 1.5 2-1.5 5-2 8.5-1.5V5C17 4.5 14 5 12 6.5zM12 6.5V20"/>', False),
    "grammar": ("line", '<path d="M4 6.5h16M4 12h10M4 17.5h7"/><path d="M15.5 16.5l2 2 3.5-3.5"/>', True),
    "headphones": ("line", '<path d="M4 15v-3a8 8 0 0 1 16 0v3"/><rect x="3.5" y="14" width="4" height="6.5" rx="1.5"/><rect x="16.5" y="14" width="4" height="6.5" rx="1.5"/>', False),
    "stories": ("line", '<path d="M20.5 11.5a7.5 7.5 0 0 1-11 6.6L4 19.5l1.4-4.8A7.5 7.5 0 1 1 20.5 11.5z"/><path d="M9 11.5h.01M12.5 11.5h.01M16 11.5h.01"/>', True),
    "goethe": ("line", '<rect x="5" y="4" width="14" height="17" rx="2"/><path d="M9 4V3h6v1M8.5 13l2.5 2.5 4.5-4.5"/>', False),
    "speaking": ("line", '<circle cx="9" cy="8" r="3.5"/><path d="M3 20a6 6 0 0 1 12 0M17.5 6.5a4 4 0 0 1 0 5M20 4a7.5 7.5 0 0 1 0 10"/>', True),
    "chat": ("line", '<path d="M4 5.5A1.5 1.5 0 0 1 5.5 4h13A1.5 1.5 0 0 1 20 5.5v9a1.5 1.5 0 0 1-1.5 1.5H10l-4.5 4v-4h0A1.5 1.5 0 0 1 4 14.5z"/>', True),
    # People and progress.
    "teacher": ("line", '<path d="M2.5 9L12 4.5 21.5 9 12 13.5z"/><path d="M6.5 11v5c3 2.5 8 2.5 11 0v-5M21.5 9v5"/>', False),
    "group": ("line", '<circle cx="9" cy="8.5" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0"/><path d="M16 5a3.5 3.5 0 0 1 0 7M18 14.5a6.5 6.5 0 0 1 3.5 5.5"/>', False),
    "hand": ("line", '<path d="M8 12V5.5a1.5 1.5 0 0 1 3 0V11M11 10V4a1.5 1.5 0 0 1 3 0v6M14 10V5.5a1.5 1.5 0 0 1 3 0V14a7 7 0 0 1-7 7h-.5a6 6 0 0 1-4.7-2.3L3 15.5a1.6 1.6 0 0 1 2.4-2L8 15.5"/>', False),
    "medal": ("line", '<circle cx="12" cy="15" r="5.5"/><path d="M8.5 10.7L6 3h4l2 5 2-5h4l-2.5 7.7"/><path d="M12 12.5l.9 1.8 2 .3-1.4 1.4.3 2-1.8-.9-1.8.9.3-2-1.4-1.4 2-.3z"/>', False),
    "trophy": ("line", '<path d="M7.5 4h9v6a4.5 4.5 0 0 1-9 0z"/><path d="M7.5 6H4.5a3 3 0 0 0 3 4.5M16.5 6h3a3 3 0 0 1-3 4.5M12 14.5V18M8 21h8M9.5 18h5"/>', False),
    "party": ("line", '<path d="M4 20.5l4.5-12 7 7z"/><path d="M14 4.5c0 1.5 1 2 2 2M19.5 9c-1.5 0-2 1-2 2M13 9l2.5-2.5M18 3.5v.01M20.5 6.5v.01M20.5 13.5v.01"/>', False),
    "work": ("line", '<rect x="3.5" y="7.5" width="17" height="12" rx="2"/><path d="M9 7.5V5.5A1.5 1.5 0 0 1 10.5 4h3A1.5 1.5 0 0 1 15 5.5v2M3.5 12.5h17"/>', False),
    "family": ("line", '<circle cx="7.5" cy="6.5" r="2.5"/><circle cx="16.5" cy="6.5" r="2.5"/><circle cx="12" cy="13" r="2"/><path d="M3.5 20v-5a4 4 0 0 1 6.5-3.1M20.5 20v-5a4 4 0 0 0-6.5-3.1M9 20.5a3 3 0 0 1 6 0"/>', False),
    "sun": ("line", '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>', False),
    "shield": ("line", '<path d="M12 3l7.5 3v5.5c0 4.5-3.2 8-7.5 9.5-4.3-1.5-7.5-5-7.5-9.5V6z"/><path d="M9 12l2 2 4-4"/>', False),
    "flag": ("line", '<path d="M5 21V4M5 4.5h11.5l-2 4 2 4H5"/>', False),
    "star": ("solid", '<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/>', False),
    "check_circle": ("line", '<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.7 2.7L16.5 9.5"/>', False),
    "cross_circle": ("line", '<circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/>', False),
    # Brand / reward icons: fixed palette («أدوار الألوان»), outlines reach 3:1.
    "flame": ("brand", f'<path d="M12 2.5c1.2 4.2 6.5 6 6.5 12a6.5 6.5 0 0 1-13 0c0-3.2 2.1-5.3 3.2-6.3 0 2.1 1.1 3.2 2.1 3.2 0-4.2-.1-6.3 1.2-8.9z" fill="{P["reward"]}" stroke="{P["rewardEdge"]}" stroke-width="1.2" stroke-linejoin="round"/><path d="M12 13c.6 1.9 2.8 2.7 2.8 5a2.8 2.8 0 0 1-5.6 0c0-1.3.8-2.2 1.4-2.7.2.9.6 1.3 1 1.3-.1-1.6-.1-2.4.4-3.6z" fill="#FFD27A"/>', False),
    "gem": ("brand", f'<path d="M6.5 3.5h11l4 5.5L12 20.5 2.5 9z" fill="{P["gem"]}"/><path d="M2.5 9h19L12 20.5z" fill="{P["gemDeep"]}"/><path d="M8.5 3.5L7 9l5 11.5L17 9l-1.5-5.5" fill="none" stroke="#FFFFFF" stroke-opacity=".45" stroke-width="1"/>', False),
    "bolt": ("brand", f'<path d="M13.5 2.5L4.5 14h6.5l-1 7.5 9.5-12h-7z" fill="{P["brand"]}" stroke="{P["brandDeep"]}" stroke-width="1" stroke-linejoin="round"/>', False),
    "chest": ("brand", f'<path d="M3.5 10.5h17v8.5a1.5 1.5 0 0 1-1.5 1.5H5A1.5 1.5 0 0 1 3.5 19z" fill="{P["reward"]}" stroke="{P["rewardEdge"]}" stroke-width="1.2"/><path d="M3.5 10.5l2-5.5h13l2 5.5z" fill="#F5B83D" stroke="{P["rewardEdge"]}" stroke-width="1.2" stroke-linejoin="round"/><rect x="10" y="9" width="4" height="5" rx="1" fill="{P["rewardDeep"]}"/>', False),
    # The claimed unit chest: lid open, the inside visible and empty («الصندوق محتواه باين»).
    "chest_open": ("brand", f'<path d="M5 9.5L6.8 3.5h10.4L19 9.5z" fill="#F5B83D" stroke="{P["rewardEdge"]}" stroke-width="1.2" stroke-linejoin="round"/><path d="M3.5 10.5h17v8.5a1.5 1.5 0 0 1-1.5 1.5H5A1.5 1.5 0 0 1 3.5 19z" fill="{P["reward"]}" stroke="{P["rewardEdge"]}" stroke-width="1.2"/><path d="M5 10.5h14v2.5H5z" fill="{P["rewardDeep"]}"/>', False),
    "freeze": ("brand", f'<path d="M12 2.5v19M3.8 7.2l16.4 9.6M3.8 16.8l16.4-9.6M9.5 4l2.5 2.5L14.5 4M9.5 20l2.5-2.5 2.5 2.5M3.6 10.6l3.4.9-.9 3.4M20.4 13.4l-3.4-.9.9-3.4" fill="none" stroke="{P["gem"]}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>', False),
    "plus_badge": ("brand", f'<path d="M3.5 8l4 3.5L12 4.5l4.5 7 4-3.5-1.5 10.5H5z" fill="#F5B83D" stroke="{P["rewardEdge"]}" stroke-width="1.2" stroke-linejoin="round"/><path d="M5 20.5h14" stroke="{P["rewardEdge"]}" stroke-width="2" stroke-linecap="round"/>', False),
    "gift": ("brand", f'<rect x="3.5" y="8.5" width="17" height="4" rx="1" fill="{P["brand"]}"/><path d="M5 12.5h14v7a1.5 1.5 0 0 1-1.5 1.5h-11A1.5 1.5 0 0 1 5 19.5z" fill="#8F86FF"/><path d="M12 8.5v12.5" stroke="#FFFFFF" stroke-width="2"/><path d="M12 8.5C10 4 6.5 4.5 7 7c.3 1.5 3 1.5 5 1.5zM12 8.5c2-4.5 5.5-4 5-1.5-.3 1.5-3 1.5-5 1.5z" fill="none" stroke="{P["brandDeep"]}" stroke-width="1.6" stroke-linejoin="round"/>', False),
    "gift_tea": ("brand", '<path d="M4 9.5h12v4.5a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5z" fill="#8A5634"/><path d="M16 10.5h1.5a2.5 2.5 0 0 1 0 5H16" fill="none" stroke="#8A5634" stroke-width="1.8"/><path d="M8 3.5c-1 1.2 1 2-.1 3.5M12 3.5c-1 1.2 1 2-.1 3.5" fill="none" stroke="#9C94E8" stroke-width="1.5" stroke-linecap="round"/><path d="M3 21h14" stroke="#5A341E" stroke-width="1.8" stroke-linecap="round"/>', False),
    "gift_flower": ("brand", '<path d="M12 12.5V21" stroke="#0F7B5F" stroke-width="2" stroke-linecap="round"/><path d="M12 17c-2.5-2.5-5.5-2-6 0 2 1.5 4.5 1 6 0zM12 18.5c2.5-2.5 5.5-2 6 0-2 1.5-4.5 1-6 0z" fill="#0F7B5F"/><circle cx="12" cy="5.5" r="2.6" fill="#E8457A"/><circle cx="15.3" cy="8" r="2.6" fill="#E8457A"/><circle cx="14" cy="11.5" r="2.6" fill="#E8457A"/><circle cx="10" cy="11.5" r="2.6" fill="#E8457A"/><circle cx="8.7" cy="8" r="2.6" fill="#E8457A"/><circle cx="12" cy="8.7" r="2.2" fill="#F5C400"/>', False),
    "gift_book": ("brand", f'<path d="M12 6.5C10 5 7 4.5 3.5 5v13.5c3.5-.5 6.5 0 8.5 1.5z" fill="{P["brand"]}"/><path d="M12 6.5c2-1.5 5-2 8.5-1.5v13.5c-3.5-.5-6.5 0-8.5 1.5z" fill="#8F86FF"/><path d="M12 6.5V20" stroke="{P["brandDeep"]}" stroke-width="1.4"/><path d="M14.5 9.5c1.5-.5 3-.6 4.5-.4M14.5 12.5c1.5-.5 3-.6 4.5-.4" stroke="#FFFFFF" stroke-width="1.2" stroke-linecap="round"/>', False),
    "live_dot": ("brand", f'<circle cx="12" cy="12" r="9" fill="{P["live"]}" fill-opacity=".18"/><circle cx="12" cy="12" r="5" fill="{P["live"]}"/>', False),
    "flag_de": ("brand", '<rect x="2" y="5" width="20" height="14" rx="3" fill="#FFCE00"/><path d="M2 8a3 3 0 0 1 3-3h14a3 3 0 0 1 3 3v1.7H2z" fill="#1B1414"/><path d="M2 9.7h20v4.6H2z" fill="#DD2C2C"/>', False),
}


def svg(kind: str, body: str) -> str:
    head = LINE_HEAD if kind == "line" else FILL_HEAD
    if kind == "solid":
        body = body.replace("<path ", '<path fill="#000" ').replace("<rect ", '<rect fill="#000" ')
    return f"{head}{body}</svg>\n"


def dart() -> str:
    L = [
        "// GENERATED by tool/icons/build_icons.py. Do not edit by hand.",
        "// ignore_for_file: public_member_api_docs",
        "",
        "import 'package:papo/ui/core/widgets/papo_icon.dart';",
        "",
        "/// Papo's own icon set («أيقونات Papo»): one 24-grid, 2px round strokes.",
        "abstract final class PapoIcons {",
    ]
    for name, (kind, _, mirror) in ICONS.items():
        camel = name.split("_")[0] + "".join(w.title() for w in name.split("_")[1:])
        args = [f"'{name}'"]
        if kind == "brand":
            args.append("brand: true")
        if mirror:
            args.append("mirrorInRtl: true")
        L.append(f"  static const {camel} = PapoIconData({', '.join(args)});")
    L.append("")
    L.append("  static const List<PapoIconData> all = [")
    for name in ICONS:
        camel = name.split("_")[0] + "".join(w.title() for w in name.split("_")[1:])
        L.append(f"    {camel},")
    L.append("  ];")
    L.append("}")
    L.append("")
    return "\n".join(L)


def main() -> int:
    files = {OUT_DIR / f"{n}.svg": svg(k, b) for n, (k, b, _) in ICONS.items()}
    files[DART] = dart()
    if "--check" in sys.argv:
        stale = [p.name for p, t in files.items() if not p.exists() or p.read_text(encoding="utf-8") != t]
        extra = [p.name for p in OUT_DIR.glob("*.svg") if p not in files]
        if stale or extra:
            print("icons stale:", stale, "unknown:", extra)
            return 1
        print(f"{len(ICONS)} icons up to date")
        return 0
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for p, t in files.items():
        p.write_text(t, encoding="utf-8", newline="\n")
    print(f"wrote {len(ICONS)} icons and {DART.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

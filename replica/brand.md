# Papo — brand

## Name

The name is **Papo**, and it is already used in every design. The name checks below have not been run yet. They are screening only: a trademark lawyer should do a proper search before money goes into the name.

| check | result |
| --- | --- |
| US trademark (classes 9, 41, 42) | to run |
| EU trademark (EUIPO / TMview) | to run |
| Egypt trademark (ITDA) | to run |
| WIPO Global Brand Database | to run |
| domain (papo.app, getpapo.com) | to run |
| App Store and Google Play exact search | to run |
| handles (X, Instagram, TikTok) | to run |
| web search "Papo German app" | to run |

## Palette

The tokens are in `brand.json`, which is the file `sweep.py` reads.

- **Indigo:** primary `#4B3FD8`, dark `#2E2690`, soft `#8B80F0`.
- **Orange:** accent `#F28C28`, deep `#E8590C`. It takes the place the original's pink had.
- **Gold:** `#F5B83D` for rewards.
- **Live rooms:** dark night tones `#120F1C`, `#1F1B2E` and `#2A2640`.
- **Rest of the app:** cream background `#FFFBF5`, ink text `#1E1B2E`.
- **Font:** Rubik. The theme watermarks keep Great Vibes and Aref Ruqaa.

## Live room reskin (P11-LiveRoom)

The original export is kept untouched in `replica/originals/live-room/`. That folder holds the page and its 58 images.

What changed in the copy:

- **Branding:** every Make Star string now says Papo. That covers the welcome card, the mic permission, the bubble skin name and the inbox sender.
- **Classroom copy:** the room names, the host (م. سارة), the quick replies and the bot chat lines now read like a German class. Chat translation goes to German (DE), not English.
- **Currency:** "كوين" is now "جوهرة" everywhere. "تحدي الشحن" is now "تحدي الأسبوع".
- **Betting:** the wheel, the 777 slot and the lucky bag are switched off with the page's own `gamesKilled` flag. Their code is still there, but nothing in the room opens them. The "won ×N on the 777 machine" chat message was removed from the bot lines.
- **Colours and font:** the purple and pink brand colours became indigo and orange, the greys became night tones, and the font is Rubik. The state, flows, sheets and roles were not touched.

## Voice

Friendly, not childish. Egyptian Arabic, not formal. German shown, not lectured.

## Sweep

`python sweep.py <canvas>/project --config replica/brand.json` came back clean on 2026-11-22.

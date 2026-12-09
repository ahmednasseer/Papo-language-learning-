# Papo — the parrot (Rive spec)

> **Status (2026-11-22):** a real Rive file now exists.
> - Source: `rive/papo/scene.rml` (written by hand, compiled with the Rive CLI in `tools/rive`)
> - Output: `app/assets/rive/papo.riv` (artboard `Papo` 400×440, state machine `Main`)
> - **v2 (redesign):** source art `replica/rive/papo-master.svg` (an original blue-and-gold macaw, rig-ready layers);
>   artboard 500×550; renders in `rive/papo/build/v2/`.
> - Controlled through a ViewModel `Papo` (instead of the older inputs):
>   - `mood` (number): 0 idle · 1 happy · 2 sad · 3 think · 4 celebrate · 5 wave · 6 shy (covers eyes) · 7 sleep
>   - `talking` (boolean): the beak opens and closes on top of any mood
>   - `lookX` (number 0–100, 50 = center): eyes and face follow the user's finger (Blend State)
> - Layers: Body (float-idle + double blink + crest/tail follow-through) · Mood · Look · Talk
> - ⚠️ Exporting with `--publish` on the free Rive plan adds a "Made with Rive" splash (3 extra artboards).
>   Publishing without it needs a paid Rive plan, or a rebuild with a different tool.
> - Build: `tools/rive/versions/1.10.0/rive.exe rive/papo --publish`
> - Preview: `tools/rive/versions/1.10.0/rive.exe rive/papo`

App name: **Papo** (from *Papagei*, the German word for parrot). The parrot and the app share one name.
Final file: `app/assets/rive/papo.riv`, one Artboard `Papo` (400×440) with one State Machine called `Main`.
Starting layers: `replica/rive/papo.svg` (named groups, ready to import into the Rive Editor).

> The `.riv` file itself can only be made inside the Rive Editor (rive.app). For now the interactive prototype pages
> run a **code version** of Papo (SVG + CSS) that uses the same input names and the same moods,
> so swapping in the real file later changes nothing else.

## The look
A cobalt-blue parrot (#3B5BDB) with dark-blue wings (#2B44B8), a yellow-orange belly (#F5B83D), an orange crest and tail (#F28C28),
big white eye patches, and a dark hooked beak. Not green, so it won't look like Duolingo.

## Layers (names in the SVG = bone/group names in Rive)
| Layer | Its role in the animation |
| --- | --- |
| `all` | Whole body: breathing in idle, jumping in happy/celebrate |
| `head` | Nodding while talking, tilt in sad/think |
| `crest` | Sways in idle, droops in sad |
| `eyes_open` / `eyes_happy` / `eyes_sad` | Blink every 3–5 s; switches with mood |
| `beak_lower` | Opens and closes while talking (lip-flap) |
| `wing_l` / `wing_r` | Flapping in happy/celebrate; `wing_r` waves for wave |
| `tail`, `feet`, `confetti` | Secondary motion + confetti in celebrate |

## State Machine `Main` — Inputs
| Input | Type | Values / behaviour |
| --- | --- | --- |
| `mood` | Number | 0 idle · 1 happy · 2 sad · 3 think · 4 celebrate · 5 wave |
| `isTalking` | Boolean | Opens/closes the beak + nods the head, layered on top of any mood |
| `correct` | Trigger | Two jumps + wing flaps + happy eyes, then back to idle (≈1.2 s) |
| `wrong` | Trigger | Head shake + drooping crest, then idle (≈1 s) — encouraging, never mocking |
| `celebrate` | Trigger | Continuous jumping + confetti until the screen changes |
| `wave` | Trigger | Waves its wing (welcome, logout) |

Layers in the State Machine: (1) body (idle/jump), (2) face (mood), (3) beak (talk), (4) eyes (blink).
"Reduce motion" setting on → only `mood` changes, no jumping or flapping.

## Where it's used
Splash idle · Welcome wave · onboarding questions isTalking · during an exercise think · after Check correct/wrong ·
lesson end celebrate · streak celebrate · logout confirmation sad · goodbye screen wave.

## Lena and Karim
Secondary characters in the dialogues (the teacher from Berlin, and the Egyptian classmate). Also planned as Rive later,
same `isTalking` + `mood` pattern. In the prototype they are still static drawings.

## Flutter hookup (later)
`rive` package → `StateMachineController.fromArtboard(artboard, 'Main')` → grab the inputs by name above.
`onCheck(correct)` → `fire('correct'|'wrong')` · audio playback → `isTalking = true` · lesson end → `fire('celebrate')`.

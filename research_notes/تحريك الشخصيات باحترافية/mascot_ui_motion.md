# Mascot and UI character motion on mobile: numeric norms for a calm, premium-feeling learning app

Scope: Duolingo (Duo plus the World Characters), Headspace, Calm, Lingokids, Finch, Mailchimp Freddie, Material 3, Apple HIG, WCAG. Researched 2026-12-08.

Source caveat: Apple HIG and m3.material.io load their content with JavaScript, so the fetcher could not read them. The Material values below come from Flutter's Material source code (`motion.dart`), which implements the M3 tokens. Nothing usable turned up for Calm, Lingokids or Finch. Many "Duolingo-style Rive" results on dev.to are freelancer marketing, so they are cited only where labelled as such.

## 1. What Duolingo says publicly about animating Duo and the World Characters

### Takeaway
Duolingo builds characters as Rive state machines. The body/pose states and the mouth (viseme) states run in parallel. Expressions are built from modular layers (eyes, brows, mouth) and from small head and body motion clips that the runtime blends, so there are many combinations from few assets. Idle aliveness comes from head nods, blinks, brow moves and head bobs, and variety is combinatorial so the loop doesn't repeat visibly. They publish no frame rates or durations. The only hard number is a Rive file under 1 MB for Lily.

### Cited Findings
- 10 World Characters, 40+ languages, 100+ courses. Hand-animating lip sync was impractical, so they used Rive plus generated timings. — [Duolingo blog: World character visemes](https://blog.duolingo.com/world-character-visemes)
- Each character has 20+ viseme mouth shapes. The shapes are designed per character to fit its personality while staying faithful to the Duolingo aesthetic. Phonemes map to visemes. — [Duolingo blog](https://blog.duolingo.com/world-character-visemes)
- Architecture: general pose animation states plus separate mouth states that run at the same time as the body states. The Rive State Machine controls which states play, how they're triggered, and how they transition and blend. It ships to engineers as one runtime file. — [Duolingo blog](https://blog.duolingo.com/world-character-visemes)
- Runtime: the app fetches the audio plus word- and phoneme-level timing data (from in-house speech recognition and pronunciation models) and drives the state machine in sync. Sending timing data instead of video keeps data transfer minimal. A "factory" tool generates viseme timings and lets the team audit and correct them. — [Duolingo blog](https://blog.duolingo.com/world-character-visemes)
- Behaviors: idle includes **head nods, blinking and eyebrow movement**. The character stops speaking if the learner finishes early. A final state shows the reaction to a correct or incorrect answer. Tapping a word makes the character say it. — [Duolingo blog](https://blog.duolingo.com/world-character-visemes)
- Stated design goals: scalable (a limited asset set yields near-unlimited mouth combinations), small file size so it runs on Android, iOS and web, no loss in animation quality, mouths believable in motion. — [Duolingo blog](https://blog.duolingo.com/world-character-visemes)
- Lily (Video Call): **8 head motions × 8 body motions = 64+ neutral-movement variations**, built so idle loops don't feel repetitive. Head and body are nested artboards that move independently. Eyes, brows and mouth are modular layers combined into expressions. The **final Rive file is under 1 MB**. — [Rive blog: Duolingo's Video Call brings Lily to life](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Animator Jasmine Vahidsafa on why they used runtime blending: "if we animated every possible reaction manually, the file size would be too much." On why the character moves: "If she was too static, learners wouldn't know how she reacted." — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Lily's reaction set: listening (leans closer or furrows brows), processing/waiting (tilts head or ponders, so the latency looks intentional), confused (squints or shakes head), impressed (raised eyebrow plus approving nod), intrigued (leans in), unimpressed (exaggerated eye-roll), greeting (picks up and tilts head). — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Tuning for personality: Lily's eyes were dialed back because wide eyes read as too happy for her deadpan character. — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Art principles: exaggeration, humor and storytelling. Heads and bodies are built from 1–2 basic shapes, with shape repetition for cohesion. Mouths are the least geometric part and are deliberately asymmetric for emotion. — [Duolingo blog: Shape language](https://blog.duolingo.com/shape-language-duolingos-art-style/); [Duolingo design: characters](https://design.duolingo.com/illustration/characters)
- Characters are designed for animation from the start, not drawn and then "handed off" to an animator. Duo is very geometric, "basically just a body with wings", with detached feet. — [Duolingo blog: Building character](https://blog.duolingo.com/building-character/)
- A secondhand LinkedIn "Inside Design Studio" series lists Duolingo's 5 motion principles. Three are visible: **Emotion** (make people feel something), **Rhythm/"beat"** (an animation should have rhythm even with sound off), and **Efficiency** (get to the point, don't bury the payoff, respect the learner's time). The other two were not recoverable. — [LinkedIn: Inside Design Studio #3](https://co.linkedin.com/in/felipe-quintero-a3487b167) (secondhand, partial)
- Reported reactions: a subtle wing flap for a correct answer, a "triumphant spin" for a milestone, and Lily's slow clap as negative feedback. This comes from a promotional third-party post. — [60fps: Fun in Every Frame](https://60fpsdesign.substack.com/p/fun-in-every-frame)
- Third-party Rive tutorials, which are not Duolingo sources, describe Duo-style inputs (isSpeaking, mouthShape, isThinking) and say about 10+ visemes are enough for most apps. — [dev.to uianimation](https://dev.to/uianimation/how-duolingo-uses-rive-for-their-character-animation-and-how-you-can-build-a-similar-rive-mascot-5d19) (unverified)

### Inferences
- The premium Duolingo feeling comes from architecture, not hand polish per clip: layered parallel state machines (body ‖ face ‖ mouth), modular expression parts, and combinatorial idle variety (8×8). For Papo: build the mascot in Rive with at least separate body, eyes/brows and mouth layers. Give it a small library of idle micro-motions picked at random, not one long loop.
- "Waiting" states (thinking, listening) deserve their own animation so latency (TTS, AI) reads as intentional.
- Matching expressions to personality matters more than intensity. Tone the exaggeration down for a calm friend-like mascot.

### Gaps
- Duolingo has published no durations, frame rates, easing curves, blink intervals or celebration lengths. I could not find Config or Rive conference talk transcripts with numbers.
- Duo's own state machine (as distinct from the World Characters) is not documented publicly.

## 2. Easing curves and durations (reactions, enter/exit, celebrations) and seamless loops

### Takeaway
Use Material 3's tokens as the numeric baseline. Standard is `cubic-bezier(0.2,0,0,1)`. Emphasized-decelerate `(0.05,0.7,0.1,1)` is for entrances and emphasized-accelerate `(0.3,0,0.8,0.15)` for exits. Durations come in 50 ms steps from 50 to 1000 ms. UI transitions should sit at 100–400 ms and rarely exceed 500 ms. Ease-out is the default. Enters are slightly longer than exits. For layered idle loops, give each layer a period coprime with the others (the "cicada principle") so the combined loop rarely repeats.

### Cited Findings
- Material 3 easing (Flutter `Easing` source):
  - `standard` = Cubic(0.2, 0.0, 0.0, 1.0)
  - `standardDecelerate` = (0.0, 0.0, 0.0, 1.0)
  - `standardAccelerate` = (0.3, 0.0, 1.0, 1.0)
  - `emphasizedDecelerate` = (0.05, 0.7, 0.1, 1.0)
  - `emphasizedAccelerate` = (0.3, 0.0, 0.8, 0.15)
  - `legacy` = (0.4, 0.0, 0.2, 1.0)
  - `legacyDecelerate` = (0.0, 0.0, 0.2, 1.0)
  - `legacyAccelerate` = (0.4, 0.0, 1.0, 1.0)

  — [Flutter motion.dart](https://raw.githubusercontent.com/flutter/flutter/master/packages/flutter/lib/src/material/motion.dart)
- The full M3 "Emphasized" curve is usually given as `cubic-bezier(0.2, 0, 0, 1)` in CSS token sets. — [camoa motion tokens](https://camoa.github.io/dev-guides/css/css-craft/motion-design-tokens) (third-party)
- Material 3 durations (Flutter `Durations`): short1–4 = 50/100/150/200 ms, medium1–4 = 250/300/350/400 ms, long1–4 = 450/500/550/600 ms, extralong1–4 = 700/800/900/1000 ms. — [Flutter Durations](https://api.flutter.dev/flutter/material/Durations-class.html)
- Nielsen Norman Group: UI animation 100–500 ms. Simple feedback (toggles) about 100 ms, modal entry 200–300 ms, most cases 100–400 ms, 400 ms only for large moves across large screens. "At 500ms, animations start to feel like a real drag." Entering should be slightly longer than exiting (for example 300 ms in, 200–250 ms out). Frequent animations should be shorter and subtler than rare ones. Animations are far more often too long than too short. Avoid linear motion and default to ease-out. Ease-in suits elements leaving the screen. — [NN/g: Executing UX Animations: Duration and Motion Characteristics](https://www.nngroup.com/articles/animation-duration/)
- Cicada principle: layers that repeat at prime (strictly, mutually coprime) intervals produce a combined pattern that repeats only after the product of the periods. Devopedia recommends prime durations, scaled by a factor if needed. — [Devopedia: Cicada Principle](https://devopedia.org/cicada-principle); [Lea Verou: Cicada principle revisited](https://lea.verou.me/2020/07/the-cicada-principle-revisited-with-css-variables/); [SitePoint original (Alex Walker, 2011)](https://www.sitepoint.com/the-cicada-principle-and-why-it-matters-to-web-designers)
- Example: background tiles of 113, 67 and 167 px on a 25 s loop. Each layer loops smoothly while the whole "rarely repeats." — [sfcgeorge: Cicada CSS animation](https://sfcgeorge.pages.dev/posts/2015/06/08/cicada-css-animation)
- Randomized timing beats fixed intervals for natural idle. Adobe Character Animator's auto-blink has a randomness setting (0% means regular intervals). Its Breathe behavior scales the chest between min and max at a set breaths-per-minute rate. — [Adobe Character Animator: Body behaviors](https://helpx.adobe.com/adobe-character-animator/using/behaviors/body--auto-animating-.html)
- A developer example randomizes idle actions such as a tail swish instead of firing them at a fixed 3 s interval. — [dev.to: Programming natural idle character animations](https://dev.to/arkfuldodger/programming-natural-idle-character-animations-4l0g)

### Inferences (proposed Papo defaults, derived from the above and not from a single source)
- **Tap or answer reaction** (a nod, a small hop): 250–400 ms, ease-out or `standard`.
- **Mascot enter**: 350–500 ms with `emphasizedDecelerate`. **Exit**: 200–300 ms with `emphasizedAccelerate`. This follows NN/g's "enter longer than exit".
- **Celebration** (lesson end): the payoff peak should land within about 1 s, per Duolingo's "efficiency" principle. Keep the whole character celebration about 1.5–2.5 s and let it be skipped or tapped through. The NN/g 500 ms limit applies to UI transitions. A rare reward can run longer, but not on every exercise. Per-exercise reactions should stay under about 600 ms because they are frequent.
- **Idle layers**: give them mutually coprime periods such as breathing 3.7 s, brow or ear micro-move 5.3 s and head-sway 7.1 s. Trigger blinks randomly every 2–6 s, occasionally as a double blink, with each blink about 100–150 ms. The blink numbers are common animator practice, not a sourced standard.
- **Seamless single loops**: the first and last keyframes must be identical, with matching tangents (ease in and out at the loop seam, or a continuous sine-like curve). Otherwise there is a visible hitch.

### Gaps
- No primary-source M3 Expressive spring values (stiffness and damping) were retrieved, because the m3.material.io page is JS-rendered.
- Apple HIG motion text was not retrievable, so there is no Apple durations or spring parameters.
- No published norm for celebration length from Duolingo, Headspace or others.
- No authoritative published blink-interval norm for mascots was found. The game-forum figure of 0.5–3 s random is anecdotal ([itch.io](https://itch.io/post/12828387)).

## 3. What makes motion look cheap versus premium

### Takeaway
Sources converge on these: avoid linear motion, keep it short, and avoid repetitive exaggerated motion. Duolingo's own practice shows premium as modular variety, motion tuned to personality, and intentional "waiting" behaviors. Most specific cheap-versus-premium craft rules (twinning, offsets, arcs) are animation canon that I could not tie to a fetched primary source in this pass.

### Cited Findings
- Linear motion "looks unnatural". Too-slow animation feels intrusive and like a delay. Repetitive, exaggerated motion becomes annoying (NN/g cites a long add-to-cart animation). — [NN/g](https://www.nngroup.com/articles/animation-duration/)
- Repetition kills aliveness. Duolingo built 64+ idle variations specifically to avoid repetitive loops. — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- A static character fails communication: "If she was too static, learners wouldn't know how she reacted." — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Mismatched intensity breaks character. Wide eyes made Lily too happy and were dialed back. — [Rive blog](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Asymmetry adds emotion. Duolingo mouths are deliberately asymmetric. — [Duolingo design: characters](https://design.duolingo.com/illustration/characters)
- Rhythm, or "beat", even without sound, and efficiency (don't bury the payoff). — [LinkedIn Inside Design Studio](https://co.linkedin.com/in/felipe-quintero-a3487b167) (secondhand)
- Headspace (third-party analysis): rounded shapes with no sharp corners, circles and ellipses as base forms. The breathing animation's timing is synced to the voice guidance, "the animation timing is the design". — [Blake Crosley: Headspace, Designing for Calm](https://blakecrosley.com/guides/design/headspace) (secondary)
- Mailchimp Freddie: the high-five animation builds tension first (hand hovering and shaking nervously over the button) before the payoff. It went through "a lot of tweaking" over about two weeks. Mailchimp's later DIA motion identity aims for consistency "without decorative flourish" and echoes Freddie's personality. — [Mailchimp: Designing the Freddie high five](https://mailchimp.com/resources/designing-the-freddie-high-five-animation-for-facebook-ads/); [The Brand Identity: DIA × Mailchimp](https://the-brandidentity.com/project/dia-utilise-character-and-concept-to-kinetically-unify-mailchimps-identity-and-digital-presence)

### Inferences (craft canon; Disney's 12 principles, not separately sourced here)
- **Cheap**: linear tweens. Identical bounce or scale-pop on everything. All parts starting and stopping on the same frame. Mirrored, symmetric left/right limbs (twinning). Whole-body rigid rotation with no follow-through. Feet sliding during a hop. The same loop visibly repeating. Over-long celebrations on every answer. Squash and stretch that changes volume.
- **Premium**: overlapping action and offsets (the head leads, the body follows 2–4 frames later, then ears or feathers settle). Anticipation before big actions (Freddie's nervous hover). A short **hold** on the key pose so the emotion reads. Motion on arcs. Secondary motion such as feather settle or blink after landing. Asymmetric poses. Very low-amplitude idle (1–3% scale breathing, small head sway). Variety through randomized micro-actions. Intensity matched to personality.
- Duolingo's "beat" idea suggests structuring reactions as anticipation → action → hold → settle, with clear rhythm.

### Gaps
- Calm, Lingokids and Finch: I found no public motion or animation guidelines or designer interviews with specifics.
- I found no primary source quantifying "overlap offset in frames" or "idle amplitude %". Those numbers are craft convention.

## 4. Accessibility: reduced motion, vestibular triggers, WCAG 2.3.3

### Takeaway
Honor the OS Reduce Motion setting and also provide an in-app toggle. Remove or replace scaling/zoom, spin, parallax, multi-speed and 2.5D plane shifts, and persistent peripheral motion. Keep meaning-carrying feedback, swapped for a cross-fade or still pose instead of deleting it. WCAG 2.3.3 (AAA) requires that non-essential interaction-triggered motion can be disabled.

### Cited Findings
- WCAG 2.3.3 Animation from Interactions (AAA): motion animation triggered by interaction can be disabled unless it is essential. Motion animation means "addition of steps between conditions to create the illusion of movement". Pure color or opacity changes that don't alter size, shape or position are not motion. Triggers include parallax and non-essential scroll-linked motion. Effects include dizziness, nausea and headaches. Sufficient techniques: C39 (CSS `prefers-reduced-motion`), SCR40 (the JS media query), or a user preference to stop animation. Example: a page-flip transition disabled under reduce motion. — [W3C Understanding 2.3.3](https://www.w3.org/WAI/WCAG21/Understanding/animation-from-interactions.html)
- WebKit's vestibular trigger list: **scaling/zooming** (gives the "illusion that the viewer is moving forward or backward"), **3D zoom/blur** (dolly), **spinning/vortex**, **multi-speed or multi-directional movement** (parallax), **dimensionality/plane shifting**, **peripheral motion** (constant subtle animation next to text). — [WebKit: Responsive design for motion](https://webkit.org/blog/7551/responsive-design-for-motion/)
- Alternatives: stop spinning, remove scroll-linked offsets, keep 2.5D as a still image, keep peripheral elements stationary. Don't over-reduce. If motion carries meaning, replace it with a simpler animation or another visual cue rather than removing it. Direct-manipulation effects (pinch zoom) may stay. Listen for live changes via `matchMedia(...).addEventListener`. — [WebKit](https://webkit.org/blog/7551/responsive-design-for-motion/)

### Inferences (Papo mapping)
- Under reduce motion, the mascot shows still key poses and expression swaps (eyes, brows, mouth via cross-fade under 200 ms). There is no idle breathing or sway, no full-screen scale-pop or spin celebrations, and no confetti parallax. Lip sync can stay as mouth-only changes, since it is small and essential to "speaking". A "triumphant spin" (Duo) is exactly a vestibular-trigger type, so swap it for a pose plus glow.
- Flutter: `MediaQuery.disableAnimationsOf(context)` / `accessibleNavigation`. Rive: switch the state machine to a "static" input. Sourcing for these APIs was not fetched in this pass.
- Peripheral constant motion near text (for example an idle mascot beside a reading exercise) is a listed trigger. Even without reduce motion, consider pausing idle while the learner is reading or answering.

### Gaps
- Apple HIG Motion page text was not retrievable (JS-rendered), so there is no direct Apple quotes or numbers.
- Android "Remove animations" behavior specifics for third-party Rive or Lottie were not verified.

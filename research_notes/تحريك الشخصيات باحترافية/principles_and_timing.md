# Disney's 12 principles + spline/timing craft, as numeric rules for a chubby wolf-pup mascot

Scope note: frame counts below are at 24 fps unless stated. To convert for 30 fps multiply by 1.25; for 60 fps multiply by 2.5 (inference, simple arithmetic: a duration in seconds is what matters, not the frame count). Most numbers in the craft literature are **rules of thumb from teachers and tutorials, not measured standards**; this is flagged inline.

## Q1. What concrete numeric guidance exists for each of the 12 principles?

### Takeaway
Only a few principles carry hard numbers in the sources: squash & stretch (volume constant, i.e. product of scales ~1), holds (6 frames minimum at 24 fps, 12-18 frames to register an expression), slow in/out (more drawings near the extremes), blinks (6-9 frames total) and cycle timing charts. Anticipation, overshoot and follow-through are given only as rough frame offsets (1-4 frames) or proportions ("bigger anticipation, bigger action"); no source gave a canonical anticipation:action ratio or overshoot percentage.

### Cited Findings

**1. Squash & stretch**
- Core rule: "an object's volume does not change when squashed or stretched"; if it stretches vertically, width and depth must contract accordingly. — [Wikipedia, Twelve basic principles](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- Stretching along one axis must be matched by squashing the other axes to conserve volume, and the stretch should run along the direction of motion (may require rotating the object first). — [SIGGRAPH HyperGraph: Squash and Stretch](https://education.siggraph.org/static/HyperGraph/animation/character_animation/principles/squash_and_stretch.htm)
- 3ds Max "Select and Squash" scales down one axis while scaling up the other two to keep volume. — [Autodesk 3ds Max docs](https://help.autodesk.com/cloudhelp/2016/ENU/3DSMax/files/GUID-D51970C6-5F52-4C52-8CA8-55FDBEB7A030.htm)
- A patent describes the perpendicular-axis scale as the inverse of the stretch-axis scale to keep volume roughly the same. — [US 6593927](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6593927)
- A Pixar-style "squamount" control blends between full volume preservation (1) and none (0). — [US 7221379 / US20050007370](https://patents.google.com/patent/US20050007370)

**2. Anticipation**
- "The bigger the anticipation, the bigger the action. The smaller the anticipation, the smaller the action." (proportional rule, no ratio) — [School of Motion](https://www.schoolofmotion.com/blog/understanding-the-principles-of-anticipation)
- More anticipation frames = looming inevitability; fewer = explosive feel. — [CG Wire blog](https://blog.cg-wire.com/anticipation-principle)
- "even one frame of anticipation is enough to make a difference" (citing Mariel Cartwright's GDC talk); try "a frame or two" on any movement. — [Animator Island, Always Anticipate](https://www.animatorisland.com/?p=4041)
- "anything under 4 frames doesn't read" — attributed in a comment to The Animator's Survival Kit, hedged ("I think"); unverified secondhand. — [Animator Island comments](https://www.animatorisland.com/?p=4041)
- In games, designers want minimum anticipation; longer wind-ups are used for bigger-impact actions. — [Game Developer, 12 principles in games](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)

**3. Staging**
- Thomas & Johnston define staging as "the presentation of any idea so that it is completely and unmistakably clear"; avoid unnecessary detail. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- During a big dramatic movement facial expressions go unnoticed, so put them at the start and end of the move. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**4. Straight ahead / pose to pose**
- Straight ahead suits realistic/fluid action; pose to pose (keys first, inbetweens later) suits dramatic/emotional scenes; computer inbetweens still need oversight. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**5. Follow-through & overlapping action**
- Loose parts keep moving after the body stops and are "pulled back" toward the centre of mass; drag parts take "a few frames to catch up"; fleshier parts move more independently than bony ones. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- Common manual method: offset each joint's keys in the dope sheet/graph editor by "a couple of frames", each successive joint further offset. — search summary of [Animation Mentor blog](https://www.animationmentor.com/?p=87279) (page itself not fetched)
- Stiffer parts (example: ears) get a smaller, faster overshoot (~4 frames) than long loose parts. Low-authority source, illustrative only. — [webiano knowledge base](https://webiano.digital/knowledge-base/3d-graphics-animation/rigging-animation/follow-through/)

**6. Slow in / slow out**
- "More pictures are drawn near the beginning and end of an action," fewer in the middle. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**7. Arcs**
- Natural action follows arcs (limbs rotate about joints; thrown objects follow parabolas); straight lines read as mechanical; leaving an arc without reason looks erratic. Faster movement = flatter arc (fastballs, fast skaters turn wider). — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**8. Secondary action**
- Must support, not distract from, the main action; otherwise remove it. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**9. Timing** (numbers from Brian Lemay's school timing chapter)
- 24 fps; on twos = 12 drawings/s, "most animation is done" on twos. — [Brian Lemay, Timing](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- Cycle chart (frames per step at 24 fps): 4 = very fast run / fast "no" head shake; 6 = fast run; 8 = normal run / very fast walk; 12 = march (2 steps/s); 16 = walk with attitude; 18 = deliberate walk; 24 = slow tired walk / sneak. — [Brian Lemay](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- Same drawings over half the distance = half the speed (spacing, not frame count, sets speed). — [Brian Lemay](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- Light objects react faster than heavy ones to the same force; timing conveys mood and personality. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**10. Exaggeration**
- Perfect imitation of reality "can look static and dull"; keep exaggeration balanced across elements. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- Push extreme first, then dial back ("animate a bit more extremely and then dial it back"). — [tutkit, avoid twinning](https://www.tutkit.com/en/text-tutorials/28479-avoid-twinning-bring-animations-to-life-with-offset)

**11. Solid drawing**
- Forms need volume/weight in 3D space; Thomas & Johnston warn against "twins" (left/right sides mirroring). — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**12. Appeal**
- Likable characters often have symmetrical or baby-like faces; a complicated or hard-to-read face lacks appeal. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

**Overshoot & settle (spring maths, from motion-design tooling, not character-animation books)**
- You can choose only two of {overshoot %, duration, damping}; damping ratio > 1 = no overshoot. — [Observable notebook](https://observablehq.com/d/c44469b300f95031)
- Bounce 0 = critically damped, 1 = extremely bouncy, negative = overdamped (no overshoot). — [Apple Motion user guide](https://support.apple.com/guide/motion/motn0c60c821/mac)
- Damping nearer 0 = more oscillation and overshoot before settling. — [Wave Spring API](https://www.mintlify.com/jtrivedi/Wave/api/spring)
- Bezier overshoot = control point with Y > 1 (or < 0). — [skill-wiki, curve overshoot](https://skill-wiki.github.io/atom/frontend-design/fact-animation-curve-overshoot) (third-party compilation)

### Inferences
- Volume rule as a testable check: in 2D, keep scaleX × scaleY ≈ 1 (e.g. squash to scaleY 0.8 → scaleX 1.25). In 3D the exact form is s × (1/√s)² = 1; using 1/s on both other axes halves volume. This is arithmetic derived from the "volume constant" rule, not a quoted number. For a "squamount"-like softer look, blend compensation between 1 and 1/s.
- Squash amounts for a chubby, soft mascot: no source gave typical percentages. A defensible starting range is 5–15% for idle/breathing/landing and up to ~25–30% for big impacts, then tune by eye (my inference, unsourced).
- Anticipation: with "<4 frames doesn't read" (unverified) and "1–2 frames makes a difference" (games), a safe UI-mascot rule is 3–6 frames @24 (≈125–250 ms) for small actions, and an anticipation at least as long as the hold needed to read it for big ones.
- Overshoot: for a spring, overshoot % = exp(−ζπ/√(1−ζ²)) (standard damped-oscillator formula, general knowledge). ζ≈0.5 → ~16% overshoot; ζ≈0.7 → ~5%. For a "premium, easy on the eye" mascot, ζ 0.6–0.8 (≈1–2 visible settles, 3–10% overshoot) is my recommended band; mark as a tunable default.

### Gaps
- No primary-source number found for an anticipation:action length ratio, standard overshoot percentage, settle-oscillation count or decay factor, or typical squash ratios in The Illusion of Life / Survival Kit (books not accessible; Survival Kit only available via copies I did not fetch).
- Lasseter's 1987 SIGGRAPH paper ("Principles of Traditional Animation Applied to 3D Computer Animation") is commonly quoted for a head-turn timing table (0 inbetweens = hit by tremendous force, 1 = hit by a brick, 2 = nervous twitch, 3 = dodging a flying object, 4 = crisp order, 6 = sees something inviting, 9 = thinking, 10 = stretching a sore muscle). **Recalled from memory; the PDF URL tried (evl.uic.edu) returned 404, so this is unverified in this session.**

## Q2. Spline / graph-editor cleanup: linear interpolation, ease shapes, moving vs dead holds, twinning, offsets, breakdowns, timing charts, spacing

### Takeaway
Clean splines come from solid blocking and timing first; then go channel by channel, biggest controls (root/body) first, keep curves smooth ("not wobbly"), never fully flat tangents on a held pose, and break twinning with 2–4 frame offsets. Holds must be ≥6 frames (24 fps), never 2–5, and should "move" (ease-in or overshoot-and-settle, breathing) rather than freeze.

### Cited Findings
- Never hold 2–5 frames: 2 frames "isn't a hold", 3 is "very rare", 4–5 "looks like a mis-shoot"; 6 frames is the "absolute minimum" hold. — [Brian Lemay, Timing](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- A moving hold alternates a drawing with its trace-back to keep the line alive (2D technique). — [Brian Lemay](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- Moving holds are built with a slow ease-in into the pose or an overshoot-and-settle; a few frames of total freeze gives a "mannequin" feel. — search summary of [Blender 2.5 Character Animation Cookbook, "Hold, but not still"](https://www.oreilly.com/library/view/blender-25-character/9781849513203/ch09s03.html) and [Animation Mentor, moving hold](https://animationmentor.com/blog/why-all-animators-need-to-master-the-moving-hold) (pages returned 403/not fetched directly)
- Even still characters need subtle motion such as breathing to avoid looking "lifeless". — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- Ensure no tangents go completely flat (Animation Mentor advice, via search summary). — [Animation Mentor blog](https://www.animationmentor.com/?p=87279)
- Twinning breaks with an offset of 2–4 frames. — [tutkit](https://www.tutkit.com/en/text-tutorials/28479-avoid-twinning-bring-animations-to-life-with-offset)
- Fix symmetry in the graph editor, non-destructively (shift one limb's curve up/down). — [Animation Mentor](https://animationmentor.com/?p=4836)
- Twinning is sometimes used on purpose; use it consciously. — [Animator Island, Twinning 102](https://www.animatorisland.com/?p=2053)
- AnimSchool (Martin Scotto): tighten timeline and spacing first, then select all keys and set auto tangents when ready to spline. Ricky Renna: start with the largest controllers (body/root), one channel at a time (TX, TY, TZ...). — [AnimSchool blog, spline tips](https://blog.animschool.edu/tag/spline-tips/)
- Drew Adams (Animation Mentor): "comb through the graph editor, channel by channel"; curves should be "clean; not wobbly"; good splining "starts with solid blocking and timing". — [Animation Mentor](https://www.animationmentor.com/?p=39102)
- Slow in/out = more drawings near extremes (spacing chart). — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)
- Keys every 6 frames ≈ 18 inches spacing between keys in one timing tutorial (example of linking key interval to spacing). — [Scribd Timing Tutorial (search snippet)](https://www.scribd.com/doc/148444528/Timing-Tutorial)

### Inferences
- Testable rules for code-driven mascot animation: (1) no linear interpolation on any position/rotation/scale channel except constant-velocity loops (e.g. a spinning object); (2) every pose arrival uses an ease-out curve or a damped spring; (3) any hold ≥6 frames @24 (≥250 ms) must contain at least one live channel (breathing scale ≈1–3%, tail/ear sway, or eye blink); (4) paired parts (two ears, two eyes, two paws) never share identical keys: offset 2–4 frames @24 and vary amplitude.
- At 60 fps the 6-frame hold minimum ≈ 15 frames (250 ms); 2–4 frame offsets ≈ 5–10 frames (83–167 ms).

### Gaps
- No numeric guidance found for tangent weights / bezier handle lengths used by pros, or a standard "spacing chart" ratio (e.g. halving spacing per inbetween into a key). The Survival Kit's charts were not accessible.

## Q3. Acting: eyes lead head lead body, blinks, silhouettes, holds to read a pose

### Takeaway
Eyes move first (eye darts ~1–3 frames), the head follows, then the body; a standard blink is ~6–8 frames at 24 fps with 1–2 frames fully closed, opening slower than closing, and a blink almost always goes with a head turn or change of gaze. An expression needs about 12–18 frames (0.5–0.75 s) of hold to register.

### Cited Findings
- "The eyes usually move first. The head follows when the thought requires commitment"; eyes may arrive first, then the head settles into alignment; don't lock eyes and head together. — [Thinking Animation, Eyes](https://www.thinkinganimation.com/eyes)
- Pupils and lids move very quickly, typically 1–2 frames per movement (AnimSchool blog, via search summary). — [AnimSchool blog](https://blog.animschool.edu/?p=723)
- Eye darts "usually take 3 frames" (start, one transition, end); changing point of interest "should take 3-4 frames". — [Bloop Animation, blinking](https://www.bloopanimation.com/blinking-animation/)
- Regular blink: close 2 frames, hold closed 1, open 3 (=6). Fast blink: close 2, open 3 (=5). Long blink: close 3, hold 2, open 4 (=9), used for long head movements. Eye batting: close 3/4 in 1 frame, open in 2. — [Bloop Animation](https://www.bloopanimation.com/blinking-animation/)
- A head turn "would almost always get us to blink". — [Bloop Animation](https://www.bloopanimation.com/blinking-animation/)
- Standard blink ~8 frames with ~2 frames closed, eased ends; offset upper/lower lids by 1 frame (Animation Mentor tutorial, via search summary; page returned 403). — [Animation Mentor, blinks & eye movement](https://www.animationmentor.com/blog/tutorial-animate-blinks-eye-movement/)
- Blink whenever the eyes change direction; on a fast head turn put the blink near the middle or end of the turn (search summaries). — [Animation Mentor](https://www.animationmentor.com/?p=86526); [Animation Apprentice](https://animationapprentice.blogspot.com/2020/09/do-animated-characters-need-to-blink.html)
- Squash/stretch the lids in the frames before and after the closed frame (fast-in, cushion, ease-out); half blinks = casual, rapid blinks = nervous, long closed = fear. — search summary of [UAL student blog](https://tyang.myblog.arts.ac.uk/?p=312) (low authority)
- Eyebrows usually lead expressions — "a decent rule of thumb", not 100%. — [Animation Mentor](https://www.animationmentor.com/?p=3653)
- Expression hold: 12 frames (½ s) is "just about enough" to register; 16–18 if the scene allows; 24+ too long except for comedy. Chuck Jones's coyote fall: 12 frames too short, 20 too many, 14 the "magic number". — [Brian Lemay](https://brianlemay.com/Pages/animationschool/animation/lipsyncbook/timing.html)
- Keep the eyes alive and the body can nearly freeze while the character still feels alive (search summary). — [Animation Mentor, moving hold](https://animationmentor.com/blog/why-all-animators-need-to-master-the-moving-hold)
- Staging = idea "completely and unmistakably clear"; hard-to-read faces lack appeal. — [Wikipedia](https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation)

### Inferences
- Lead/follow offsets for the wolf pup (rule of thumb synthesised from "eyes first, head follows" + 2–4 frame overlap offsets): eyes start at frame 0, head 2–4 frames later @24, torso 2–4 frames after the head, tail/ears 2–4 frames after the torso and overshoot on settle. At 60 fps: 5–10 frames per link.
- Blink at 60 fps: regular ≈ 5 close / 2–3 closed / 7–8 open (≈250 ms total); opening slower than closing in every source.
- Idle blink frequency: no animation source gave one; real humans blink roughly every 3–5 s (general knowledge, not sourced here). For a mascot, randomise idle blinks in a ~2–6 s window and force a blink on every head turn or gaze change.
- Silhouette: no numeric test found; a practical test is to fill the character black and check that each key pose reads (ears, tail, paw clearly separated from the body).

### Gaps
- No sourced idle-blink frequency or ideal head-turn blink placement in frames.
- No sourced numeric silhouette/readability test.
- Disney Research's "Modeling and Animating Eye Blinks" paper ([PDF](https://la.disneyresearch.com/wp-content/uploads/Modeling-and-Animating-Eye-Blinks-Paper.pdf)) likely has measured blink durations/frequencies but was not fetched within the call budget.

# How Duolingo's characters are built and animated so they feel soft and human-like (craft notes for Papo's Rive wolf pup)

Scope note: Duolingo has published very little about rig internals (bones, meshes, weights, blinks). The primary sources are a Rive case study about Lily's Video Call, the Duolingo blog posts on World Character visemes, "Building character" and "Shape language", an Apple developer article on Duo's redesign, a Rive post on creative technologists, and Duolingo job postings. Many "Duolingo-style Rive" articles on dev.to and Medium come from one freelance agency selling mascot work. They are reconstructions, not Duolingo internals, and are marked as such below.

## Q1. One continuous mesh or separate cutout parts? How are arms and wings attached so they read as one body?

### Takeaway
Nothing public confirms that Duolingo uses skinned meshes or one continuous body piece. What is confirmed points the other way: the characters are built from very simple, separate geometric shapes. Duo is "a cylinder with wings", and his wings are half circles hiding behind the body. The "one body" look comes from overlap (limbs tucked behind the torso silhouette) and shared colour, not from a shared mesh. For Lily's video call, head and body are separate nested artboards.

### Cited Findings
- The 2018 Duo was redesigned with "very simple geometry", "more or less a cylinder with wings". His wings are "just half circles hiding behind the body". From a side view his silhouette is "very predictable". (Tyler Murphy, head of design) — [Apple Developer: The evolution of the Duolingo owl](https://developer.apple.com/news/?id=e2e1faj4)
- The simple geometry "made the animation and illustration time go down drastically", and "our animators really appreciated that". The goal was a character that could be "more easily animated" with a full range of emotions, unlike the old two-state Duo (happy and crying). — [Apple Developer](https://developer.apple.com/news/?id=e2e1faj4)
- The World Characters (Lily, Zari, Junior and others) were designed to match Duo's visual language. That language is simple geometric construction (body plus wings), large expressive eyes, a distinctive body shape and **detached feet**. A GIF compares Duo and Junior built from the same basic shapes. The cast took about 18 months to design. — [Duolingo blog: Building character](https://blog.duolingo.com/ko/building-character/)
- Greg Hartman (head of art) says the key is designing characters for animation from the start, since that drives how well they loop. — reported via search snippet of [Apple: Behind the Design: Duolingo](https://developer.apple.com/news/?id=jhkvppla) (not fetched in full)
- The art style uses "the fewest details needed", a few deliberately placed vector shapes, clear silhouettes, and exaggeration "almost to the point of caricature". Everything is vector, so it can "scale up and down". — [Duolingo blog: Shape language](https://blog.duolingo.com/shape-language-duolingos-art-style/)
- For Lily's Video Call, **nested artboards separated Lily's head and body so each could move independently**, which made the animation more fluid. — [Rive blog: Duolingo's AI-powered Video Call brings Lily to life](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- A community remix of the Duolingo bear avatar uses Bind Bones for vector deformation in the scarf and head. This is community work, not Duolingo's. — [Rive community: bear avatar remix](https://rive.app/community/595-1139-bear-avatar-remix) (search snippet)
- How Rive does soft joints: vector-path vertices, and their Bézier handles separately, can be weighted to bones. Weights per vertex sum to 100%, with 1 to 4 influences. Auto-Weights has Blend and Influences settings, and there are Smooth and Lock tools. Rive's docs recommend giving vertices near a joint influence from both neighbouring bones for smoother bends, and combining a rigid part parented to a bone (a hand) with a flexible part weighted across several bones (a sleeve). — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)

### Inferences
- Duolingo's "softness" seems to come mainly from **design for animation**: rounded primitives, limbs hidden behind the body, detached or floating feet so there are no visible joints, and big eyes. It does not seem to come from heavy skinning. For the wolf pup, the same idea suggests tucking arms partly behind the belly silhouette and using the same fill with no outline at the joint. Paws can float or be minimal, so there is no hard joint to break.
- Where a limb must bend (a tail, a floppy ear, a sleeve-like forearm), use Rive's path-vertex binding to 2 or 3 bones, with blended weights at the joint and weighted Bézier handles. That gives a curved bend instead of a hinge.
- A body-level squash (breathing, landing) can be done by binding the torso path to a short root-to-chest bone chain, or by scaling a group from a bottom pivot. Separate rigid parts then ride on it.

### Gaps
- No public source gives Duolingo's actual bone counts, whether character bodies are mesh-skinned, or how wing-to-body seams are handled in Rive.
- The Duolingo "Inside Design Studio #5 Technical Art/Animation" LinkedIn post (which reportedly mentions "Maker", described as the system behind all in-lesson characters) could not be fetched (LinkedIn blocked access). That makes "Maker" unverified.

## Q2. Blinks, eye closes, mouths and face deformation

### Takeaway
Confirmed: idle behaviour includes blinking, head nods and eyebrow movement. Mouths are a per-character set of 20+ visemes, switched by a dedicated mouth layer in the State Machine that runs at the same time as body pose states. The face is a stack of separate layers: eyes, brows and mouth combine into an expression "like risograph printing". No public source describes eyelid construction (lid shape, squash of the eye, happy arcs).

### Cited Findings
- Each World Character has its own viseme set that matches its personality, with "20+ mouths" per character and a viseme chart per character. Each shape was checked for consistency with the Duolingo look and for looking believable when animated. — [Duolingo blog: World Character visemes](https://blog.duolingo.com/world-character-visemes)
- The State Machine has general pose states for lesson moments **plus separate states just for the mouth**. Mouth states run at the same time as body states and are combined with the pose animations. — [Duolingo blog: visemes](https://blog.duolingo.com/world-character-visemes)
- Idle includes **head nods, blinking and eyebrow movement**. If the learner answers before speech ends, the character stops talking, then moves to a final right or wrong reaction state. — [Duolingo blog: visemes](https://blog.duolingo.com/world-character-visemes)
- The pipeline generates speech, then in-house speech recognition and pronunciation models produce word and phoneme timings. A timing "factory" produces viseme timings, with tools to audit and correct them. At runtime the app fetches audio plus timing data and drives the State Machine. Hand-animating lip sync for ten characters across 100+ courses was "out of the question". — [Duolingo blog: visemes](https://blog.duolingo.com/world-character-visemes)
- For Lily, the expression is layered. Eyes, brows and mouth are separate layers, and the full expression appears only when they combine, which Jasmine Vahidsafa (senior animator) compares to risograph printing. — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Rive's own character-animation example puts **blinks on their own State Machine layer**, separate from idle, walk and run. This is a generic Rive example, not Duolingo's file. — [Rive: character animation use case](https://rive.app/use-cases/character-animation) (search snippet)
- Third-party claims, unverified: 15 to 20 visemes, or "10+ mouth shapes and over 20 mouth movements", and ping-pong blink loops with smooth easing. — [dev.to (UI Animation agency)](https://dev.to/uianimation/how-duolingo-uses-rive-for-their-character-animation-and-how-you-can-build-a-similar-rive-mascot-5d19); [Medium: Dew character](https://medium.com/@devadhathanmd18/why-ai-needs-a-face-building-dew-my-duolingo-inspired-ai-character-2d4e56f94772)

### Inferences
- Build the wolf's face as independent layers (eyes, lids, brows, mouth), each with its own State Machine layer: a blink layer, an emotion (brow and eye shape) layer, and a mouth or viseme layer. Expressions then combine instead of each needing its own clip.
- Blinks: a separate blink layer triggered randomly from code or by a timer, with occasional double blinks. This follows from the confirmed "blinking in idle" plus Rive's blink-layer pattern. Specific lid construction (a lid path that follows the eye curve, squashing the eye vertically, happy "^" arcs) is standard 2D practice, but Duolingo has not documented it.
- Mouths: a set of discrete mouth shapes, swapped by a number input. Morphing one path between shapes (same vertex count) gives softer transitions than hard swaps. Duolingo has not stated which approach it uses.

### Gaps
- No source describes Duolingo's eyelid geometry, partial blinks, lashes, or whether mouths are vertex-morphed paths or swapped shapes.
- The exact viseme count per character varies by source ("20+" is the only primary figure).

## Q3. Getting "not locked" motion: bendy limbs, squash, overlap, follow-through, arcs, springs

### Takeaway
Duolingo's documented approach to lively, non-robotic motion is **variety plus layering**, not physics. Lily has 8 head and 8 body idle animations that combine at runtime into 64+ idle variations, so loops never visibly repeat. Head and body sit on separate nested artboards so they drift out of phase. Real-time State Machine blending replaces pre-baked clips. Classic principles (squash and stretch, follow-through, anticipation, secondary motion, flexible designs) are named by an outside commentator, not by Duolingo, and no source documents springs or physics.

### Cited Findings
- 8 head animations × 8 body animations combine at runtime into **64+ neutral idle variations**, which avoids repetitive loops. If every reaction were animated by hand, "the file size would be too much". (Jasmine Vahidsafa) — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- The State Machine blends animations in real time instead of using pre-baked clips for every reaction. It drives mouth positions, expressions and camera moves. Transitions cover subtle head bobs and idle motion, and AI processing delay is played as Lily "pondering". — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Each World Character has a unique animation for correct answers (for example, Junior's celebration). Mid-lesson interstitials (for example, Duo and Lily walking across the screen) reward streaks. — [Duolingo blog: Building character](https://blog.duolingo.com/ko/building-character/)
- An outside motion newsletter credits Duolingo's characters with squash and stretch, follow-through, anticipation, secondary movement and "flexible designs". This is commentary, not a Duolingo source. — [Human and Motion: Why an app bought 2 motion studios](https://humanandmotion.substack.com/p/why-an-app-bought-2-motion-studios)
- Duolingo's motion team reportedly follows "5 principles that guide every motion". The visible ones are: make people feel something, find a rhythm or "beat" even without sound, and get to the point quickly (respect the learner's time). — LinkedIn "Inside Design Studio #3" (search snippet only; [link](https://co.linkedin.com/in/felipe-quintero-a3487b167))
- The animation process (a 3D intern pilot with Zari) runs from thumbnails to acting reference, then blocking key poses, then polish. — [Duolingo blog: art intern animation case study](https://blog.duolingo.com/duolingo-art-intern-animation-case-study) (search snippet)
- The streak-milestone work says timing matters most. The team runs several rough passes to test variations before refining rhythm and energy. — [Duolingo blog: streak milestone design animation](https://blog.duolingo.com/streak-milestone-design-animation/) (search snippet)

### Inferences
- For the wolf pup, the cheapest win is **decoupled idle layers**: head-sway, body-breath, tail and ear loops of **different, non-multiple lengths** (for example 2.4 s, 3.1 s, 3.7 s) on separate State Machine layers or nested artboards. They drift in and out of phase, so the motion never looks locked. This copies the idea behind 8×8, not its files.
- Overlap and follow-through on ears and tail: offset each child bone's keys by a few frames after its parent, with a slight overshoot and settle. Rive's IK and distance constraints, plus bound paths, can give bendy tails without physics. No Duolingo source confirms that they use these.
- Squash on the body for landings and celebrations: scale non-uniformly from a bottom pivot while keeping volume (taller means narrower).

### Gaps
- No source says whether Duolingo uses springs, physics, smears, or IK constraints in its character Rive files.

## Q4. Talks, posts, case studies, people, and job descriptions

### Takeaway
The main public material is three Rive and Duolingo blog posts plus job postings. Named people include Jasmine Vahidsafa (senior animator, Lily Video Call), Jeff Masters (first creative technologist), Alex Chopjian (associate creative director of animation), Clint Fanelli (senior studio manager, animation), Hazel Jennings (head of design infrastructure), Greg Hartman (head of art), and Tyler Murphy (head of design at the time of the 2018 Duo redesign). Duolingo bought two Detroit studios, Gunner (2022) and Hobbes (2024). It hires "creative technologists" who build the State Machine logic, while animators build timelines.

### Cited Findings
- Animators build timelines in Rive. Creative technologists build the State Machine logic, write input spec docs and hand off to engineers. Assets are often templatized across courses. — [Rive blog: Creative technologists, Duolingo's solution to the designer-to-developer handoff](https://rive.app/blog/creative-technologists-duolingo-s-solution-to-the-designer-to-developer-handoff) (byline July 25, 2024)
- Quotes from that post: "In Rive, the design is the final product." (Jeff Masters). "In motion design, the end frame is all that matters. But with interactivity, how it's built really matters." (Alex Chopjian). "if you create less complexity for engineers, your animations will more likely be performant." (Masters) — [Rive blog](https://rive.app/blog/creative-technologists-duolingo-s-solution-to-the-designer-to-developer-handoff)
- Hiring signals: passing a technical test on **rigging and state machines**, and experience learning a new tool. Adjacent skills include VFX, Unity, C++, Houdini, Nuke, After Effects and Cinema 4D. — [Rive blog](https://rive.app/blog/creative-technologists-duolingo-s-solution-to-the-designer-to-developer-handoff)
- Rive at Duolingo moved from reward animations (a chest shaking, gems jumping out) to character animation, then phonetic lip sync, then scalable interactive animation. — [Rive blog](https://rive.app/blog/creative-technologists-duolingo-s-solution-to-the-designer-to-developer-handoff)
- Lily workflow: designers, animators and engineers meet twice a week. Animators label animations, inputs and transitions clearly. A new Rive file ("Riv Deliv") ships every Monday. — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Job postings (from search snippets): the Senior Motion Designer role lists "experience in animating and rigging interactions in Rive" as a nice-to-have. The Senior Character Animator role lists After Effects, Lottie/JSON and/or Rive. The Senior Creative Technologist role lists general 3D skills (modeling, texturing, rigging, animating) plus Rive. — [The Muse: Senior Motion Designer](https://www.themuse.com/jobs/duolingo/senior-motion-designer); [Wellfound: Senior Creative Technologist](https://wellfound.com/jobs/3114757-senior-creative-technologist); [Greenhouse listing](https://job-boards.greenhouse.io/duolingo/jobs/7635193002)
- Duolingo acquired Gunner (Detroit, 2022, 15 people, after work on Duolingo ABC) and Hobbes (Detroit, 2024, 12 people). — [Human and Motion](https://humanandmotion.substack.com/p/why-an-app-bought-2-motion-studios)

### Inferences
- Duolingo splits the work into an artist who makes the motion and a technical person who builds the rig and State Machine. For Papo, that suggests writing a clear spec of inputs (names, types, ranges) for the wolf before animating. Then code and animation can meet cleanly, per Masters's point about less complexity for engineers.

### Gaps
- No Rive Conference or Config talk by Duolingo animators on rigging craft was found. No Behance, Dribbble or ArtStation portfolio of a Duolingo animator showing a Duo or World Character rig breakdown was found.
- An AWN article ("Duolingo: The Vital Role of Animated Characters in Language Learning") likely contains animator interviews but returned 403 and could not be read: [AWN](https://www.awn.com/animationworld/duolingo-vital-role-animated-characters-language-learning).

## Q5. Frame rates, file structure, artboards, bone and mesh counts

### Takeaway
Confirmed: one runtime .riv per character feature, with nested artboards (head and body separated for Lily), a single State Machine with parallel layers (poses plus mouth), and a file under 1 MB for Lily's video call. Small file size was a hard requirement for Android, iOS and Web. Frame rate, bone count and mesh count are not public.

### Cited Findings
- The final Lily Rive file is **under 1 MB**, and the inputs are named logically for developers. — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- The State Machine is exported as a single runtime file for engineers. Small Rive files were needed to run on Android, iOS and Web, and sending timing data instead of video keeps transfer tiny. — [Duolingo blog: visemes](https://blog.duolingo.com/world-character-visemes)
- Nested artboards separate head and body. — [Rive blog: Lily](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- A third-party claim (unverified) says characters are broken into nested artboards and merged into one "Character" artboard, and recommends few bones to keep runtime cost down. — [dev.to (UI Animation agency)](https://dev.to/uianimation/how-duolingo-uses-rive-for-their-character-animation-and-how-you-can-build-a-similar-rive-mascot-5d19)

### Inferences
- A sensible structure for the wolf: a main "Wolf" artboard that nests "Head" (eyes, lids, brows, mouth) and "Body" (torso, arms, tail). One State Machine with layers for idle-body, idle-head, blink, emotion, mouth and reactions. Keep the file in the low hundreds of KB to 1 MB.

### Gaps
- No public figure exists for Duolingo's animation fps, bones per character, or use of meshes.

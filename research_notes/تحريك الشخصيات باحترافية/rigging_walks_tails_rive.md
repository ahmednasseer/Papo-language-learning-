# Professional cutout / rigged 2D character animation: hiding joints, tails and ears, walks and runs, Rive

Scope: rules for rigging and animating a vector cartoon mascot built from separate shapes (head, ears, tail, arms with paws, legs, hoodie body) so that it moves smoothly and does not look like a "paper doll".

## 1. Limb attachment: pivots, overlaps, joint caps, IK vs FK, bending sleeves

### Takeaway
Put every pivot at the centre of a circular joint. Hide the joint by letting the fill of the child overlap under the parent while the outline is trimmed. You can also bind one continuous shape to two bones with blended weights so the joint bends instead of rotating as a separate piece. Use IK for hands and feet that must reach or stay planted, and use the IK "strength" setting to blend between FK and IK.

### Cited Findings
- Toon Boom: "Joint design is usually a circle; the overlapping part cannot be sent behind without showing the joint." The classical fix is to trim the outline of the overlapping piece so only its fill overlaps, taking care "not to leave a gap between the line and the fill." — [Toon Boom: Fixing the Articulations](https://docs.toonboom.com/help/harmony/Content/HAR/Stage/011_Character_Building/028_H2_Fixing_the_Articulations.html)
- Toon Boom: put rotation pivots "at the centre of the articulation." — [Toon Boom: Fixing the Articulations](https://docs.toonboom.com/help/harmony-12-2/advanced/rigging/fix-articulations.html)
- Toon Boom's Auto-Patch approach: draw both pieces complete, with their outlines overlapping in semicircles. The tool then builds a seamless joint, so you don't have to cut outlines by hand. — [Toon Boom: Patch Articulation](https://docs.toonboom.com/help/harmony-12-2/advanced/rigging/patch-articulation.html)
- Toon Boom: a separate colour-fill patch drawn on its own layer can cover the joint. If it is extracted from the Colour Art layer, it changes along with the main drawing during drawing substitution. — [Toon Boom: Patch Articulation (Harmony 10)](https://docs.toonboom.com/help/harmony/Content/HAR/Stage/011_Character_Building/071_H2_Patch_Articulation.html)
- Toon Boom: "If you are using deformations to animate the limbs, your articulations don't need to overlap. The deformer effect will create the joint for you." To make a bent elbow read as a fold, add extra lines on the Overlay layer. — [Toon Boom: Fixing the Articulations](https://docs.toonboom.com/help/harmony-12-2/premium/rigging/fix-articulations.html)
- A Toon Boom rigging artist: "avoid putting any patterns or designs through an elbow or knee joint," because doing so takes many cutters and deformers. — [Toon Boom: Deconstructing the Punk rig](https://www.toonboom.com/?p=11879)
- Practitioner on circular joints: overlapping circles give a smaller range of flexibility, so parts often need several drawing states to look natural at different angles. — [Adobe community: types of joints in digital cutout](https://community.adobe.com/questions-540/types-of-joints-used-in-digital-cutout-animation-106544)
- Tahoma2D: build the rig from the parent section outward, linking one limb at a time (trunk, then arm, forearm, hand). Basic rigs may look wrong because the pivot positions are fixed. — [Tahoma2D: Creating Cutout Animation](https://tahoma2d.readthedocs.io/en/latest/creating_cutout_animation.html)
- Godot cutout docs:
  - The hip is the root of the skeleton.
  - Every part sits under the parent it should move with.
  - Draw order is controlled separately from the hierarchy, using Z index, RemoteTransform2D, or a keyable "Behind Parent" setting. This lets an arm swap in front of or behind the body.
  - IK is "useful for animating extremities like hands and feet."
  - [Godot: Cutout animation](https://docs.godotengine.org/en/3.5/tutorials/animation/cutout_animation.html)
- Rive bones and binding:
  - A shape parented to a bone follows it rigidly, which suits paws and hands.
  - Alternatively, a vector path's vertices and Bézier handles can be bound to several bones.
  - Each vertex's weights always total 100%.
  - Auto-Weights has a Blend setting (how widely weights blend between bones) and an Influences setting (1 to 4 bones per vertex).
  - Rive's tip: vertices near a joint "often work best when influenced by both neighboring bones."
  - Rectangles and ellipses must first be converted to custom paths (press Enter) before they can be deformed.
  - [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- Rive IK constraint:
  - Bone Count sets how far up the chain IK reaches.
  - Invert Direction flips which way the joint bends.
  - Strength runs from 0 to 100% and can be animated, so you can blend FK and IK or move between targets.
  - When two constraints sit on the same bone, the lower one wins.
  - Leg example: the leg target is made a child of the foot target.
  - Rive cites "keeping feet planted on the ground" as a use case.
  - [Rive docs: IK constraint](https://rive.app/docs/editor/constraints/ik-constraint)

### Inferences
- For Papo's mascot, the suggested approach is:
  - Draw each sleeve and arm as one path bound to two bones (upper arm and forearm), with blended weights at the elbow, instead of two separate rotating rigid pieces.
  - Parent the paw rigidly to the forearm bone.
  - Start the arm's root inside the hoodie body, so the shoulder end is always covered by the body or sleeve cuff.
  - Draw the shoulder end as a full circle centred on the pivot, so any rotation keeps it within the same silhouette.
- If limbs stay rigid pieces, the circle-at-pivot plus covered-overlap rule is what keeps seams hidden. The Adobe practitioner's point implies that large rotations (for example, an arm raised overhead) need a swapped drawing. In Rive, a Solo could provide that swap.
- Keep stripes and patterns on the hoodie away from the elbow and shoulder seams, per the Toon Boom tip.

### Gaps
- No source gave a numeric maximum rotation (in degrees) for a rigid cutout limb before the illusion breaks. Treat this as something to test by eye on the actual art.
- I did not reach Moho or After Effects Duik documentation within the budget, so Moho smart bones and Duik's bone and IK tools are not covered here.

## 2. Tails and ears: bone chains, weights, wave, follow-through, wag frequency

### Takeaway
Build tails and ears as bone chains with a skinned mesh or path. Make them move as a wave by delaying each bone's keys behind its parent. Sources give about 2–4 frames of delay per level at 24fps, scaled for higher frame rates. A physics or spring constraint can generate the lag automatically, which is what Spine's physics constraints do. I found no scientific Hz figure for dog tail wagging.

### Cited Findings
- Overlapping action:
  - Offset each joint's keys in time, so each joint trails the one before it.
  - The first joint lags the base by a couple of frames, and later joints are offset further.
  - [Animation Mentor blog](https://www.animationmentor.com/?p=96605)
  - [Animation Mentor blog (Seymour)](https://www.animationmentor.com/?p=87279)
- About 2–4 frames of offset per level of the hierarchy at 24fps, scaled down for higher frame rates. These are presented as starting points. — [Playbooks: follow-through and overlapping](https://playbooks.com/skills/dylantarre/animation-principles/follow-through-overlapping); [RebusFarm: follow through and overlapping action](https://rebusfarm.net/blog/follow-through-and-overlapping-action-the-animation-principle-that-prevents-stiff-motion)
- Spine has an "Offset" function, used in its official tutorial to create "overlapping action for the tail." The page itself doesn't give frame values. — [Spine Tips #2: Offsetting](https://it.esotericsoftware.com/blog/Offsetting-Spine-Tips-2)
- Spine physics constraints simulate secondary motion "for hair, clothing, and other items." The settings are:
  - **Inertia:** how much bone movement transfers into the physics offset.
  - **Strength:** pulls the bone back toward its pose.
  - **Damping:** reduces large, fast movements more than slow ones, which cuts oscillation.
  - **Mass:** resistance to acceleration.
  - **Wind and gravity:** constant forces.
  - **Mix:** keyable influence of the constraint.
  - **FPS:** recommended at 30–60, because lower values make the simulation fail more easily.
  - Longer bones rotate more.
  - **Deterministic mode:** keeps scrubbing consistent, but may cause a jump at the end of a loop.
  - [Spine User Guide: Physics constraints](http://esotericsoftware.com/spine-physics-constraints)
- Spring-bone approach: each joint behaves like a weight on a spring, and the springs add lag on top of keyed motion without stretching any segment. — [AzureLib docs: secondary motion](https://moddedmc.wiki/hu/project/azurelib/latest/docs/misc/animating/secondary_motion)
- Spline-IK tools are "particularly well suited" for tails, tentacles and spines. This is from Blender, cited only for the general principle. — [Blender manual: Spline IK](https://docs.blender.org/manual/en/dev/animation/constraints/tracking/spline_ik.html)
- Rive bones and weights apply here as in section 1. A tail drawn as one path bound to 3–5 bones with blended weights bends smoothly. — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- Dog tail-wag science: a 2023 review says wagging parameters still need to be quantified systematically, and asks whether different parameters relate to arousal. I found no published Hz value. — [Leonetti et al. 2023, Biology Letters (PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC10792393/)

### Inferences
- Rules that follow from the sources:
  - Never rotate a tail as a single rigid piece pivoting at its base, which gives the "windshield wiper" look.
  - Use 3–5 bones.
  - Key the base bone. Copy the same curve to each child, shifted later by about 2–4 frames at 24fps. That is about 3–5 frames at 30fps or 5–10 frames at 60fps, scaled proportionally.
  - Make the rotation amplitude grow toward the tip.
  - For a loop, shifted keys must wrap around the cycle so the loop stays seamless.
- Ears work the same way, with 2–3 bones, and react mainly to head motion (follow-through after the head stops).
- In Rive, which has no built-in physics constraint like Spine's in the docs I read, the lag must be keyed by hand. The other option is driving it from code, but that is not verified here.
- Wag speed, relaxed versus excited, has no measured basis in these sources. Choose it by feel and test it with users.

### Gaps
- No scientific frequency (Hz) for relaxed or excited dog or wolf tail wags. The NC State 2024 computer-vision paper (doi 10.1145/3702336.3702340) may contain figures but was not checked.
- I did not confirm whether Rive has a native spring or physics constraint. Check the current Rive constraint docs: Translation, Rotation, Scale, Distance, Transform, Follow Path.

## 3. Walk and run cycles for a small chubby character (side, front, 3/4)

### Takeaway
Walk:
- Key poses: contact, down, passing, up.
- Timing: about 12 frames per step at 24fps (24 per full cycle). Use 14–18 frames for slower walks and 8–10 for faster ones.
- Build one step, then mirror it.
- In front view, the hips tilt and shift sideways while the shoulders counter-rotate. The body traces a slight S-curve from foot to foot.

Run:
- Adds an airborne pose.
- About 8 frames per stride at 24fps (16 per cycle), usually animated on ones.

### Cited Findings
- Walk timing:
  - 12 frames per step at 24fps is a common starting point, which gives 24 frames per full cycle.
  - Slower walks use 14–18 frames per step, faster ones 8–10.
  - The poses run contact, down, passing, up.
  - Build half the cycle, then mirror it to the other leg, for example the opposite contact at frame 13.
  - [Cursa: Building a walk cycle](https://cursa.app/en/page/character-animation-starter-kit-building-a-walk-cycle-with-contacts-passing-and-extremes)
  - [Adobe: animation walk cycle](https://www.adobe.com/uk/creativecloud/animation/discover/animation-walk-cycle.html)
- Bounce:
  - The up position sits slightly higher than contact.
  - A longer stride means more vertical bounce and hip travel.
  - For a heavier or sadder walk, bring the up and down heights closer together and hold contact and down longer.
  - [Pluralsight: walk cycle in Blender](https://www.pluralsight.com/blog/tutorials/walk-cycle-animation-in-blender)
  - [Cursa](https://cursa.app/en/page/character-animation-starter-kit-building-a-walk-cycle-with-contacts-passing-and-extremes)
- Hips "rotate, tilt, and shift side to side as weight moves from one leg to the other." — [Pluralsight: 12 steps to a great walk cycle](https://www.pluralsight.com/blog/tutorials/12-steps-walk-cycle-animation)
- Front-view walk:
  - Tilt the hips so the leading hip sits higher, and have the shoulders mirror the hips.
  - At passing, the weight of the free leg pulls the hip off centre, which makes the shoulders counter-rotate.
  - [SIGGRAPH HyperGraph walking exercise](https://education.siggraph.hosting.acm.org/static/HyperGraph/animation/character_animation/walking/walking_excercise.htm)
- The centre of gravity moves foot to foot along a slight S-curve, and the vertical bounce stays subtle. Get the up-down motion right first, then refine the side-to-side motion. A missing weight shift is a common error. — [Animost: tips for walk cycles](https://animost.com/tutorials/tips-for-animating-walk-cycles/)
- Walking toward camera: draw the near foot larger and the far foot smaller, and foreshorten an arm swinging toward the camera. — [Tuts+: animating a character walking from the front view](https://design.tutsplus.com/tutorials/animation-for-beginners-how-to-animate-a-character-walking-from-the-front-view--cms-25975)
- Run frame counts:
  - Adobe: a run cycle should be at least 8 frames.
  - anim.works: 16 frames per full cycle at 24fps (8 per stride), with an airborne phase where neither foot touches the ground, often animated on ones.
  - Ulster blog: usually 12–16 frames per run cycle.
  - Lynda: a stylized run on twelves.
  - Sebastian Lague: poses are contact, passing, down, up, airborne, in a six-frame example.
  - These counts conflict depending on whether they count per stride or per full cycle.
  - [Adobe: run cycle](https://www.adobe.com/uk/creativecloud/animation/discover/animation-run-cycle.html)
  - [anim.works](https://anim.works/?p=32499)
  - [Sebastian Lague](https://rosetta.to/u/sebastianlague/blender-character-creation-e06-run-animation)
- Planted feet: Rive's IK targets are meant for "keeping feet planted on the ground." — [Rive docs: IK constraint](https://rive.app/docs/editor/constraints/ik-constraint)

### Inferences
- Converted frame counts for a 12-frame step at 24fps (0.5s per step): 15 frames at 30fps, 30 frames at 60fps. Rive interpolates between keys, so you can key at 24-frame timing and let it play at display rate.
- A small chubby mascot has short legs, so steps should be shorter and quicker (closer to 8–10 frames at 24fps). Make up the difference with a strong vertical bounce and a squash on the down pose to show weight. This applies the general rule that stride length drives bounce.
- Arms swing opposite to the legs, and the head counter-moves and lags slightly. Offset the head and ears with the same 2–4 frame overlap used for tails.
- To keep feet from sliding in a walk-in-place cycle, the planted foot must move backward at exactly the ground speed, or be IK-pinned to a target that moves at that speed.

### Gaps
- I did not read the Animator's Survival Kit directly, so its exact walk timings ("on 12s", "on 16s") and its numbers for "double bounce" are not verified here.
- No source gave numeric bounce heights (for example, as a percentage of body height) for chubby characters.

## 4. Rive specifics and Duolingo's Rive pipeline

### Takeaway
In Rive, a character is:
- Bones, with paths and meshes bound to them by weights.
- IK, Solos and joysticks.
- A state machine with parallel layers. Mouth, eyes and body run on separate layers, and when two layers animate the same property, the lower layer wins.
- 1D and additive blend states.

Duolingo's published approach:
- Body pose states, plus separate mouth (viseme) states that run in parallel.
- Idle nods, blinks and brows.
- Nested artboards for head and body.
- Combinatorial idle variety: 8 head and 8 body animations give more than 64 combinations.
- Files under 1 MB, achieved by generating transitions instead of pre-animating them.

### Cited Findings
- Layers:
  - "A layer plays one state at a time. To play more than one animation at once, add more layers." An example is walk on one layer and blink on another.
  - "When two layers animate the same property, the layer lower in the list wins."
  - A layer can be disabled for testing.
  - [Rive docs: Layers](https://rive.app/docs/editor/state-machine/layers)
- States:
  - Single state, with speed control; a negative speed plays backward.
  - 1D blend: crossfades timelines by one number. "Capture Base State" is on by default so results are deterministic.
  - Additive blend: several timelines each at 0–100.
  - Any State: transitions out of it can happen from any state.
  - Exit State: stops the layer and holds its last pose.
  - Exit Time: waits for a timeline to finish before transitioning.
  - [Rive docs: States](https://rive.app/docs/editor/state-machine/states)
- Solos:
  - Only one child is visible at a time.
  - Inactive children aren't drawn or updated, so switching is cheaper than animating opacity.
  - Uses: rig switching between front and 3/4 views, and frame-by-frame swaps such as mouth images.
  - The Active property can be data-bound from the app.
  - [Rive docs: Solos](https://rive.app/docs/editor/manipulating-shapes/solos)
- Joysticks and blending:
  - A Rive staff member says blend states can drive a joystick on both X and Y.
  - A forum reply claims 1D blends mix non-linearly, so an input of 50/100 doesn't reach the midpoint, while additive blending is linear. This is a community claim, not verified in the docs.
  - [Rive forum: joystick integration](https://rive.app/community/forums/support/fsnLLkXUaA62/joystick-integration/ft69arMTSAI4)
  - [Rive forum: blend node with joystick values](https://rive.app/community/forums/bugs/fsLjspgTHYcR/blend-node-with-joystick-values-error/ftQWLXXHisg5)
- Duolingo visemes:
  - Each speech sound maps to a mouth shape. Duolingo designed "20+ mouths" across the cast, and each of its ten World Characters has its own viseme chart.
  - Each character has general pose states plus separate mouth-only states that run alongside them.
  - Idle behaviour includes head nods, blinking and eyebrow movement.
  - Word and phoneme timings come from speech recognition and pronunciation models. A timing "factory" produces and audits the viseme data.
  - At runtime the app drives the state machine in sync with the audio, which costs "much less than sending down a little movie."
  - [Duolingo blog: World Character visemes](https://blog.duolingo.com/world-character-visemes)
- Duolingo Video Call (Lily):
  - The state machine drives mouth, expressions, camera moves and everything else.
  - Lily is a "modular actor," with nested artboards for head and body.
  - Expressions are built from layered eyes, brows and mouth.
  - Listening, thinking and reaction behaviours include leaning in, tilting the head, squinting, nodding and eye-rolling.
  - 8 head and 8 body idle animations combine into more than 64 neutral variations.
  - The file is under a megabyte, because transitions are generated rather than pre-animated.
  - Eye widening was dialled down because overly wide eyes made her look unexpectedly happy.
  - [Rive blog: Duolingo's AI-powered Video Call](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- Duolingo's creative technologists bridge animators and engineers, and Rive powered the characters' phonetic lip sync. — [Rive blog: Creative technologists at Duolingo](https://rive.app/blog/creative-technologists-duolingo-s-solution-to-the-designer-to-developer-handoff)
- Unofficial third-party write-ups describe Duolingo-style rigs (bone hierarchy for body and head). They are not authoritative. — [DEV Community series](https://dev.to/uianimation/how-duolingo-uses-rive-for-their-character-animation-and-how-you-can-build-a-similar-rive-mascot-5d19)

### Inferences
- A suggested Rive structure for Papo's mascot:
  - Layer 1: body locomotion and poses (idle, walk, run, cheer, sad), using 1D blends where speed varies.
  - Layer 2: face, with eyes and blinking, and brows.
  - Layer 3: mouth visemes through a Solo, if Papo talks.
  - Layer 4: secondary motion for tail and ears, as additive loops.
  - Keep layers on separate properties so their order doesn't matter.
- Use Solos for limb drawings that need different art at extreme angles, and for front versus 3/4 rigs.
- Get idle variety by combining a few short head and body loops at random, following the Lily method.

### Gaps
- I couldn't load the Rive joystick docs (404 at the URL tried), and I didn't read the transition (mix duration) docs or the Translation and Rotation constraint docs.
- I found no published Rive performance numbers beyond "under a megabyte."
- Duolingo has not publicly documented its rig internals: bone counts, mesh use, or layer and input names.

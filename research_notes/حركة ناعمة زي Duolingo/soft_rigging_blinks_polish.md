# Soft, organic 2D rigging: one-piece meshes, weights, bendy limbs, blinks and polish (Rive focus; Spine, Moho, Harmony as references)

Scope note: about 18 tool calls. Primary sources are the official Rive, Spine and Toon Boom docs, plus animation-teaching blogs. Several numeric "craft" values that animators commonly use (for example vertex spacing at a joint, or physics stiffness numbers) were **not** found in a citable source. They are listed under Gaps or marked as inferences, never as facts.

## 1. One-piece characters (torso+arms as one mesh skinned to several bones)

### Takeaway
Both Rive and Spine support the same core workflow. Put the whole body part on one mesh (raster) or one vector path, bind it to a bone chain, run auto-weights, then blend weights on the vertices around each joint across both neighbouring bones and smooth them. That blend is what makes a sleeve or hip stretch and curve instead of hinging. Hands and shoes stay rigid by parenting them to a bone instead of deforming them.

### Cited Findings
**Rive: what can be deformed**
- A raster image must have a mesh before bones can bind to it. Bones then drive the mesh vertices. Vector paths are bound directly: the bones drive their vertices **and Bézier handles**. Rectangles and ellipses must first be converted to custom paths (select the layer, press Enter). — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- On vector paths, a vertex and its Bézier handles can be weighted **independently**, which gives finer control over curvature. — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones); [Rive community: Bone tips](https://rive.app/community/doc/bone-tips/docJsBjzcTNQ)
- Meshes also work on component instances (Mode = Node). The component's artboard is drawn as a flat image and deformed. — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)

**Rive: mesh building**
- A default mesh has 4 vertices (2 triangles); a version with a centre vertex has 4 triangles. Auto-Trace builds a contour from the image's alpha, with settings Detail, Concavity, Uniform (vertex spacing), Alpha threshold and Padding. — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)
- Moving a vertex deforms only the triangles connected to it. **Forced edges** (drawn as thicker lines) set where triangles must follow: seams, creases, corners. **Generate** adds vertices. More vertices give smoother deformation but are harder to edit. — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)
- Only the area inside the contour renders, so one image can feed several meshes. A mesh can be copied and pasted onto another image with the same structure, and it keeps working when the image is swapped. — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)
- View options include Show Weights, Show Triangles, and Deform (toggle between deformed and undeformed). — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)

**Rive: weights**
- Each vertex's weights always total 100%. Each vertex shows a pie chart in the bone colours. — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- **Auto-Weights** assigns weights by nearest bone. Settings: **Blend** (how widely weights spread at bone boundaries; higher Blend = softer, lower = more rigid) and **Influences** (maximum bones per vertex, **1–4**). — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- Edit Weights: select a vertex and a bone, then drag up or down. **Smooth** evens out weights across neighbours (applies to the selection, or the whole shape if nothing is selected). **Lock** a bone's weight on a vertex to protect it. — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones)
- "Vertices near a joint usually look better when influenced by both neighboring bones. Blending their weights softens the bend." Rigid parts (hands, shoes) should be parented to a bone rather than deformed. You can mix both in one rig: parent the hand and weight the sleeve across several bones. — [Rive docs: Bones](https://rive.app/docs/editor/manipulating-shapes/bones); [Rive Bone tips](https://rive.app/community/doc/bone-tips/docJsBjzcTNQ)

**Spine (a mature reference for the same problems)**
- Workflow: bind bones → **Auto** weights → fix by hand. Select only the vertices you want recomputed so manual work elsewhere is kept. Brushes (Add/Remove/Replace) have Strength, Size and Feather. Favour **adding** weight over removing it, because adding renormalises the other bones predictably. — [Spine User Guide: Weights](http://esotericsoftware.com/spine-weights)
- **Smooth** averages each vertex with its neighbours along hull and internal edges. Repeated clicks spread the weights further. Follow it with **Prune**, because smoothing leaves tiny weights behind. Prune has a **Bones** cap per vertex and a **Threshold** that removes small weights. — [Spine: Weights](http://esotericsoftware.com/spine-weights)
- "Distortion increases as a part bends further, so start the mesh near the middle of its range". In other words, draw and bind the limb in a half-bent pose, not fully straight. Long, thin shapes suit parts that bend a lot (tails). — [Spine: Weights](http://esotericsoftware.com/spine-weights)
- Test by building an animation that moves the bones through their full range, then edit weights while it plays. If the mesh overlaps itself, reorder bones (bone order sets which triangles draw on top). — [Spine: Weights](http://esotericsoftware.com/spine-weights)
- **Weld** matches weights across separate meshes so they deform as one image. Both must be bound to at least the same two bones. This is the alternative to a literal one-piece mesh. — [Spine: Weights](http://esotericsoftware.com/spine-weights)
- Vertex placement: keep the hull tight, add vertices around the features you want to control, then Generate the rest. Automatic edges never cross manual edges, so a manual edge stops a deforming region from pulling its neighbours (for example a cheek moving with the nose). Use weights for most deformation and keep deform keys to a minimum. — [Spine: Meshes](http://esotericsoftware.com/spine-meshes)
- Performance: each vertex is computed every frame, and each bone that influences a vertex adds a vertex transform. Prune, and be careful with smoothing, which "can greatly increase transforms". — [Spine: Meshes](http://esotericsoftware.com/spine-meshes)

**Moho**
- Smart Bones are "a blend of corrective deformations and driven keys". They are used to fix joint defects, for example a shoulder or elbow that tears from the torso. Bone → Make Smart Bone Dial creates the actions, and points are adjusted at the angle where the bend breaks. — [Lost Marble forum](https://www.lostmarble.com/forum/viewtopic.php?p=171792); [AnimeStudioTutor: Smart Bone Actions](https://www.animestudiotutor.com/bones/smart_bone_actions_in_moho_anime_studio/)
- Problem reported in practice: when the collarbone and shoulder bones move, the underarm area separates from the torso. The suggested fix is a corrective smart bone. — [Lost Marble forum](https://www.lostmarble.com/forum/viewtopic.php?p=171792)

### Inferences
- Rive recipe for a one-piece torso+arm: one mesh over the whole image, Auto-Trace contour, forced edges running **across** the limb at the shoulder and elbow (edge rings), bones spine→shoulder→upper arm→forearm, Auto-Weights with high Blend and Influences = 2 (3 only at the armpit, where the spine, shoulder and upper arm all meet), then Smooth only the joint rows, then lock and fine-tune. Bind the arm slightly bent (per the Spine advice above).
- Candy-wrapper collapse in 2D shows up when a limb rotates a lot around a joint with only 2 vertex rows there and hard 100/0 weights. More rows across the joint, a gradual weight gradient (for example 100/0 → 75/25 → 50/50 → 25/75 → 0/100), and binding at mid-range all reduce it. This is a reasoned extrapolation from the Rive and Spine guidance, not a quoted number.
- For a vector character (SVG paths) in Rive, binding paths directly gives cleaner edges than meshing a raster, and weighting the Bézier handles separately is the main lever for keeping curves round at the elbow.

### Gaps
- No official source gives a recommended vertex count per limb, or exact weight percentages per row at a joint. Rive's docs give no numeric limits beyond Influences 1–4.
- No primary source found on "candy-wrapper" artifacts specifically in 2D. The term and fixes come from 3D skinning (dual-quaternion skinning, twist bones). Rive does not document dual-quaternion skinning.
- Rive "translation constraints" and joystick docs were not fetched (the joystick URL returned 404). Rive documents joysticks as a state-machine feature that blends two timelines by X/Y, but its current page and settings were not verified here.

## 2. Rubber-hose / bendy limbs (arcs instead of hinges)

### Takeaway
There are three proven approaches. (a) A 2–3 bone chain with heavily blended weights, plus IK so the limb solves as one arc. (b) A path/curve deformer that bends the whole drawing along a curve (Harmony Curve deformer, Moho curvers, AE plugins like RubberHose). (c) In Rive specifically, bind a vector stroke's vertices **and Bézier handles** to bones so the tangent handles rotate with the bones and the stroke stays a smooth arc.

### Cited Findings
- Toon Boom: deformers support "rubber hose style, where arms and legs are animated like extensible, flexible tubes rather than articulated bone structures". A drawing with a curve deformation "does not merely bend, it will deform along its entire length to match the curve deformation's shape". Curve deformers are mostly used for parts without joints (hair, facial features). Bone deformers are mostly used for limbs and torsos. — [Toon Boom Harmony 25: How to Use Deformers](https://docs.toonboom.com/help/harmony-25/premium/getting-started/deformation.html)
- Toon Boom: the Envelope deformer is not recommended on bitmap images. Game Bone deformers lack the Bias and Region of Influence settings. — [Toon Boom Harmony: Deformers](https://docs.toonboom.com/help/harmony-25/premium/getting-started/deformation.html)
- Moho riggers report that a hybrid of curver and bones makes rubber-hose arms simpler, with curver points bound to bones and no extra joint bones. — [Lost Marble forum: rig rubber hose arms](https://lostmarble.com/forum/viewtopic.php?p=218330)
- Rive IK: add an IK constraint on the last bone of a chain and point it to a Target group. **Bone Count** sets how far up the chain it reaches. **Invert Direction** flips the bend. **Strength** (0–100%, animatable) blends FK and IK or blends between several targets. If two IK constraints are both at 100%, the lower one wins. Legs can use nested targets (leg target under foot target). — [Rive docs: IK Constraint](https://rive.app/docs/editor/constraints/ik-constraint)
- After Effects has a dedicated rubber-hose rig tool (Battle Axe RubberHose). — [Battle Axe RubberHose docs](https://battleaxe.co/rubberhose/docs/rubberrig)

### Inferences
- In Rive: draw the arm as one stroked path (shoulder → wrist) with 3 vertices (shoulder, elbow, wrist). Bind the shoulder to the upper arm bone, the wrist to the forearm bone, and the elbow vertex at about 50/50, with its in/out handles weighted towards their own side. The elbow then becomes a smooth curve rather than a corner. Add a 2-bone IK on the forearm with a hand target to drive it.
- Adding translation on the elbow vertex or a mid bone, on top of rotation, creates an arc of motion rather than a pure pivot swing.

### Gaps
- No Rive-official rubber-hose tutorial was found. A community file, "Control Bezier handles with bones", is linked from the Rive docs but was not opened.

## 3. Blink design

### Takeaway
A good blink is fast to close and slower to open, with a short hold (about 2 frames down, 1 held, 3 up at 24 fps). It is motivated by something (a head turn or a change of thought), and the timing is asymmetric. The lid edge should follow the eyeball's curvature, and the upper lid does most of the work. Pure ease-in/ease-out curves look wrong compared with measured human blinks.

### Cited Findings
- Bloop Animation timings (frames at about 24 fps): **regular** = close 2, hold 1, open 3. **Fast** = close 2, open 3, no hold. **Long** = close 3, hold 2, open 4. **Eye bat** = about 3/4 closed in 1 frame, open in 2. — [Bloop Animation: Blinking animation](https://www.bloopanimation.com/blinking-animation/)
- Triggers: a quick head turn "almost always" produces a blink. Others are realising something and breaking a long stare. Eye darts take about 3 frames (start, in-between, end), and gaze shifts about 3–4 frames. — [Bloop Animation](https://www.bloopanimation.com/blinking-animation/)
- Animation Mentor: most blinks take 3–5 frames down, a brief hold, then 2–4 frames to open. The top lid does most of the movement and the lower lid catches up, so offset the brows and lids. — [Animation Mentor blog](https://www.animationmentor.com/blog/tutorial-animate-blinks-eye-movement/) (page returned 403 to the fetcher; content from the search summary only)
- Disney Research / CMU: simple ease-in/ease-out does not accurately mimic human eyelid motion. Natural blinks show pronounced asymmetry in time and space, and the lower lid moves horizontally as well as vertically. — [Disney Research: Modeling and Animating Eye Blinks](https://la.disneyresearch.com/publication/modeling-and-animating-eye-blinks/)
- Blink types: passive, eye-dart, reactive and acting blinks. Speed and amplitude should vary with emotion (slower when tired or sad, faster when excited or nervous). Big-eyed characters need extra curve polish because their blinks take longer. In 2D, the lower lid rarely moves in a regular blink because "it looks weird". — [Clip Studio Tips: Blink Animation Tips](https://tips.clip-studio.com/en-us/articles/2643)
- A linear blend between open and closed lid shapes makes the lid cut straight across the eye. Following the eye's curvature needs a spline blend or an in-between shape. — [SideFX forum](https://www.sidefx.com/forum/post/180172)
- Common rig bug: the pupil shows above the lid when the lid comes down. The fix is to clip or mask the eye contents to the lid or eye shape. — [Adobe community: eyelid distortions](https://community.adobe.com/t5/character-animator-discussions/eyelid-distortions-during-blinks/m-p/9724531)
- Getting the lid curves to overshoot their zero state takes extra keys. — [Blender Artists](https://blenderartists.org/t/human-progress/1143224/74.md)

### Inferences
- A flat slab sliding over the eye looks cheap because its edge is a straight line while the eye is a sphere, and the motion is a pure translation, which reads as a shutter rather than skin wrapping a ball. In Rive, make the lid a bound path or mesh whose lower edge stays convex and follows the eye. Animate the lid's edge vertices, or use 2 bones, so the middle leads and the corners follow. Clip it with the eye-white shape.
- Polish layers to add (craft practice, not verified by a source here): a small eye squash (scaleY about 0.9) at the closed frame; the closed lid as a curved line (smile- or frown-shaped depending on mood); the pupils shifting slightly down during the blink; the brow dropping 1–2 frames later; one frame of lid overshoot past fully open; occasional half-blinks.
- For an app mascot driven by a state machine, randomise the blink interval (for example 2–6 s) and sometimes chain double blinks. That avoids the metronome feel. This is an inference; no source gives the interval.

### Gaps
- No citable source found for the exact eyeball squash amount, the closed-lid line shape, or "eyes roll down during a blink". These are widespread animator lore but unverified here.
- The Disney paper's actual numbers (close/open durations, lower-lid displacement) could not be extracted (PDF binary; no PDF library available).

## 4. Why procedural/AI animation looks robotic, and fixes (overlap, springs, arcs, drag)

### Takeaway
The robotic feel comes from every part moving at once, with the same timing, rigidly around one pivot, at linear spacing, symmetrically, with no settle. The fixes are the classic principles applied at the rig level: offset keys a few frames per part (overlap and drag), overshoot and settle, add squash and stretch or deformation, combine rotation with translation for arcs, break symmetry, and drive soft parts (tails, ears, hair) with spring physics.

### Cited Findings
- Cutout animation is "stiff" by nature, so squash and stretch is needed for plasticity. Choose poses that read by silhouette. — [MY.GAMES on Medium: 2D animation theory with Unity tools](https://medium.com/my-games-company/the-fundamentals-of-modern-2d-animation-theory-using-unity-tools-0c7fe80758ff)
- Overlap: secondary parts should lag behind the primary motion and overshoot when the body stops. Drive them with separate controls and offset their keys a few frames from the primary action. Example: a coat comes to a full stop about **3–4 frames** after the hand and foot. — [Fiveable: overlapping action](https://fiveable.me/2d-animation/unit-7/implementing-overlapping-action-complex-animations/study-guide/nWr8UAhVRkGwCVAp); [LinkedIn Learning: 2D Animation Tips and Tricks, Moving Hold](https://origin-www.lynda.com/3D-Animation-tutorials/19-Moving-Hold-Advanced/480958/699149-4.html)
- Soft parts (hair, weak limbs) drag behind the main mass. Secondary actions must not overshadow the primary one. — [Fiveable](https://fiveable.me/2d-animation/unit-7/implementing-overlapping-action-complex-animations/study-guide/nWr8UAhVRkGwCVAp)
- Puppet tools make head motion especially rigid; "up down settle" patterns are very common. — [School of Motion: common 2D character animation mistakes](https://schoolofmotion.com/blog/new-to-2d-character-animation-here-are-the-most-common-mistakes-and-how-to-avoid-them)
- The same principles apply to cutout, and limited frame-by-frame drawing can be mixed in. — [Synfig forum: Is cutout animation too stiff?](https://forums.synfig.org/t/is-cutout-animation-too-stiff/4303)
- Spine physics constraints, the reference model for spring secondary motion: **Inertia** (0–100%, how much bone movement carries into the physics), **Strength** (spring back to pose), **Damping** (reduces oscillation, mostly at high speed), **Mass** (raise Strength to compensate), **Wind** (world X), **Gravity** (world Y), **Mix** (keyable influence), and **Limit** (maximum translation speed). Several constraints per bone are allowed (for example separate rotation and shear). Physics FPS of **30–60** works; lower is jumpy or unstable. Bone length changes the result. Leave Deterministic off for loops, because it can jump at the loop point. — [Spine User Guide: Physics constraints](http://esotericsoftware.com/spine-physics-constraints)
- Research rigs ("follow" rigs) propagate a character's primary motion into hair, tails and scarves using simple simulation for inertia and oscillation. — [Willett et al. 2017, Princeton: Secondary Motion for Performed 2D Animation](https://gfx.cs.princeton.edu/pubs/Willett_2017_SMF/paper.pdf)
- Spring-bone systems commonly expose stiffness (how fast the spring returns to rest) and damping (how fast oscillation dies out). — [Citrus mikan jiggle docs](https://citrus-software.github.io/mikan-docs/references/mod/rig/jiggle)

### Inferences
- Rive has no documented built-in physics constraint equivalent to Spine's (not found in the docs searched). In Rive, secondary motion is usually done by: (a) hand-keyed offset curves (copy the parent's key, shift it 2–4 frames later, reduce the amplitude, add one overshoot); (b) blending several looping timelines on separate layers in the state machine, with loop lengths that are not multiples of each other (for example 2.0 s breath and 3.3 s tail), so the pose never repeats exactly; or (c) a spring computed at runtime (or in Rive scripting, if available) that writes to a number input bound to a bone rotation.
- Anti-robot checklist for generated animation:
  - Never key all parts on the same frame; stagger by 1–4 frames down the chain (body → head → ears/tail).
  - Use eased or overshoot curves (cubic or back-out), never linear.
  - Make arcs by keying translation together with rotation.
  - Break left/right symmetry: different amplitude and a 1–2 frame offset between the two ears or eyes.
  - Add a settle: overshoot about 10–20%, then one smaller counter-swing.
  - Deform soft parts instead of rotating rigid ones.
  These are standard principles; the numbers are craft defaults, not sourced.

### Gaps
- No verified source on whether current Rive (late 2026) ships a physics or spring constraint, or whether Rive scripting is GA. This needs checking in the Rive docs or changelog.
- No source found with recommended numeric Strength/Damping values for ears and tails.

## 5. Body squash/stretch and breathing via mesh deformation (not group scaling)

### Takeaway
Scaling the whole group squashes the eyes, outlines and features along with the body. That reads as a sticker being scaled. Professionals instead deform the mesh: belly and chest vertices are bound to body bones (or keyed), so volume shifts while the face and outline thickness stay intact.

### Cited Findings
- In Spine, deformation should mostly come from weights (bones moving bound vertices), with deform keys kept to a minimum. Manual edges stop a deforming region from dragging its neighbours (for example the nose pulling the cheek). — [Spine: Meshes](http://esotericsoftware.com/spine-meshes)
- In Rive, vertex positions can be keyed directly (Key All Vertices or Key Selected Vertices) or driven by bones. Moving a vertex affects only its connected triangles, so a chest or belly region can be isolated. — [Rive docs: Meshes](https://rive.app/docs/editor/manipulating-shapes/meshes)
- Squash and stretch is the main remedy for cutout stiffness. — [MY.GAMES: 2D animation theory](https://medium.com/my-games-company/the-fundamentals-of-modern-2d-animation-theory-using-unity-tools-0c7fe80758ff)

### Inferences
- Rive breathing rig:
  - Add a short "chest" bone (or a belly bone) inside the torso mesh, with chest and belly vertices weighted to it with a soft falloff and the head and feet weighted 0.
  - Animate the bone's scale Y (about +2–4%) and a tiny scale X in the opposite direction (preserves volume), plus 1–2 px of upward translation of the head bone, delayed 2–4 frames after the chest.
  - Use an eased loop of about 3–4 s.
  - For a squash on landing, scale the body bone, not the root group, so the eyes keep their shape. Counter-scale or parent the eyes to a non-deforming bone.
  These are craft-derived; no source gave the percentages.
- Preserve volume: when stretching on one axis, shrink on the other.

### Gaps
- No primary source found with measured breathing amplitudes or loop lengths for cartoon characters. Duolingo's own Rive files were not inspected in this pass.
- After Effects Puppet tool and Duik Bassel/Angela (Bones, Wiggle, Spring/Kleaner effectors) were not researched in depth due to the tool-call budget. Duik's "Kleaner" (automatic follow-through/overlap) is a relevant reference to check.

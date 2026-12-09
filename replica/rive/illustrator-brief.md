# Character design brief: "Papo" the parrot

*(English for the illustrator. An Arabic summary for you is at the bottom.)*

## The project
**Papo** is a mobile app that teaches German to Arabic speakers. Short, playful lessons; the mascot cheers
the learner on, reacts to right and wrong answers, and appears on almost every screen.
The mascot will be **animated in Rive** (bones + mesh), so the art must be **rig-ready**.

## Who Papo is
- A young parrot, about 8 years old in personality: curious, warm, a little goofy, never mocking.
- Name from German *Papagei* (parrot). Loves repeating words, which is the whole joke: parrots repeat, and so do learners.
- Never sarcastic, never shames the user. When the learner is wrong, Papo is *shy/encouraging*, not angry.

## Look & style
- **Flat vector with cel shading**: 3 tones per part (base, shadow 12–18% darker and slightly more saturated, highlight ~15% lighter).
  Light always from the **top-left**. **No outlines**; edges come from colour contrast.
- **Chunky, soft, rounded construction**: head and body read as **one main mass** (big round body, head blending in),
  short legs, wings that work like hands (they gesture, point, cover the eyes, clap).
- **Huge expressive eyes** (about 40% of the face): coloured iris, two highlights, **eyelid/brow shapes** that change per emotion.
- **Beak that acts like a mouth**: upper and lower beak separate, with an open-mouth interior (tongue) for talking and shouting.
- **Silhouette test**: must read in pure black at 48 px.
- Feather texture by shape only (a 3-feather crest, a few layered breast feathers, wing feather tips). No hatching or noise.

## Colour (suggested, open to your proposal)
| Part | Base | Shadow | Highlight |
|---|---|---|---|
| Body, head, wings | cobalt blue #3B5BDB | #2E48C2 | #5C7BF2 |
| Belly, cheeks area | warm yellow #F5B83D | #E09A1F | #FFD683 |
| Crest, tail, wing tips | orange #F28C28 | #D96B12 | #FFB45C |
| Beak | dark plum #2B2640 | — | #6E6890 |
| Eyes | amber iris #8A5A1C | | |

## Must NOT look like
- **Duolingo's owl (Duo) or any existing mascot.** No green bird, no owl shape, no round "two-eye-disc" owl face.
- No realistic feathers, no gradients that look 3D-rendered. Keep it flat and cel-shaded.

## Deliverables
1. **Model sheet** (front view, plus 3/4 view), with proportions marked.
2. **Expression sheet**, 8 faces: neutral, happy (eyes ^ ^), very happy/celebrating, sad, thinking, surprised, shy (wings over eyes), sleeping.
3. **Beak/mouth set** for talking: closed, slightly open, open "A", open "O", smile.
4. **Wing poses**: rest, wave, point, thumbs-up-like gesture, cover eyes, clap/flap up.
5. **Rig-ready layered SVG** (the most important file):
   - Every moving part on **its own named layer/group**: `body`, `belly`, `head`, `crest_1..3`, `eye_L/eye_R` (white, iris, pupil, highlights
     as separate layers), `lid_L/lid_R`, `brow_L/brow_R`, `beak_upper`, `beak_lower`, `tongue`, `cheek_L/R`,
     `wing_L/wing_R` (split into upper and lower feathers so they can bend), `tail`, `leg_L/R`, `foot_L/R`.
   - **Overlap at joints** (parts extend under the part above them) so nothing gaps when it rotates or bends.
   - Shading shapes are **separate layers above the base** (named `*_shadow`, `*_highlight`), not merged.
   - Artboard 1000×1100 px, character centred, feet on a ground line at y=1000.
   - Paths only: no embedded images, no masks or clip-paths, no blend modes, no text.
6. Source file (Figma / Illustrator / Affinity).

## Rights
- 100% original work. **Full commercial rights / IP transfer** to the client (app, store listing, marketing, merchandise).
- No AI-generated imagery.

## Reference from us
Our current rough concept (`papo.svg` and the screenshots) only shows the palette and the idea. Please **redesign freely**
and make it far more appealing.

---

## ملخص بالعربي
- **الفكرة:** دي الرسالة اللي بتتبعت للرسام على Fiverr أو Upwork. ابعتها زي ما هي بالإنجليزي، ومعاها ملف `papo.svg` وصور الشاشات كمرجع للألوان والفكرة بس.
- **المهم إنه يسلّم:** ملف **SVG متقسم طبقات بأسماء** (كل جزء بيتحرك في طبقة لوحده، والتظليل طبقات منفصلة). ده اللي هيخليني أعمل عضم وتحريك احترافي في Rive.
- **الشرط:** أصلي 100%، مش شبه بومة دولينجو، ونقل كامل لحقوق الاستخدام التجاري ليك.
- **السعر التقريبي:** رسامين الشخصيات على Fiverr بياخدوا تقريباً من 80 لـ 300 دولار لشخصية بالشكل ده، وده بيختلف حسب الرسام. شوف أعماله السابقة الأول (portfolio) واختار حد عنده شخصيات كرتونية flat.
- **لما الملف يوصل:** حطه في `replica/rive/` وقولي، وأنا أبني منه Papo في Rive بعضم و mesh وفيزياء.

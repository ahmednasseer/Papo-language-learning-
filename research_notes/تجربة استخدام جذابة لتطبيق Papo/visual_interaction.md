# Visual & Interaction Design Factors That Make Users Love an App's Look and Feel (for Papo: Arabic-RTL, playful German-learning app, chunky Duolingo-like style, parrot mascot)

Labels used below: **[PR]** = peer-reviewed / academic; **[STD]** = standard or platform guideline (W3C, Material, Apple); **[PRAC]** = practitioner (NN/g, Laws of UX, company blogs); **[CANON]** = well-known canonical book/paper cited from background knowledge and not re-fetched in this session (citation is real; verify the page/figure before quoting numbers).

---

## 1. Aesthetics, first impressions, complexity and prototypicality

### Takeaway
Users judge visual appeal in 17–50 ms, and simple-but-familiar (low complexity, high prototypicality) layouts win; beauty also raises *perceived* usability, but that is a correlation/halo, not proof that pretty UIs are easier to use. For Papo: look clean and "app-store familiar" at first glance, then earn delight in the details.

### Cited Findings
- [PR] Kurosu & Kashimura (1995, CHI '95 short paper, "Apparent Usability vs. Inherent Usability"): 252 participants rated ATM layouts; apparent usability was more strongly tied to aesthetics than to inherent usability — [CHI '95 proceedings](https://chi1995.chistatic.hosting.acm.org/proceedings/shortppr/mk_bdy.htm)
- [PR] Tractinsky (1997, CHI) replicated it in an Israeli sample; correlation between aesthetics and apparent usability reported as r = 0.59 — [CHI 97 paper](https://chi1997.acm.org/proceedings/paper/nt.html)
- [PR] Tractinsky, Katz & Ikar (2000), "What is beautiful is usable," *Interacting with Computers* 13(2):127–145: perceived beauty correlated with perceived usability before and after use — [OUP abstract](https://academic.oup.com/iwc/article-abstract/13/2/127/898608)
- Caveat: correlation does not establish causation, and the 1995 raters had not actually used the products; later work explores boundary conditions — [UXPA Journal: Boundary conditions of aesthetics → perceived usability](https://uxpajournal.org/?p=4392); [Monk & Lelos 2007](https://www-users.york.ac.uk/~am1/HOIT07MonkLelos.pdf)
- [PR] Lindgaard, Fernandes, Dudek & Brown (2006), *Behaviour & IT* 25:115–126: visual-appeal ratings after 50 ms exposure correlated well with 500 ms ratings; appeal related to most of seven design dimensions — [Taylor & Francis](https://tandfonline.com/doi/abs/10.1080/01449290500330448); [Nature news coverage](https://www.nature.com/news/2006/060109/full/news060109-13.html)
- [PR] Tuch, Presslaber, Stöcklin, Opwis & Bargas-Avila (2012), *IJHCS* 70(11):794–811: visual complexity (VC) and prototypicality (PT) affect aesthetic judgment within 17 ms; VC effect appears first, PT grows with exposure time; low-VC + high-PT sites rated most appealing (119 real screenshots; 50/500/1000 ms then 17/33/50 ms) — [Google Research PDF](https://research.google.com/pubs/archive/38315.pdf); [Google Research blog summary (practitioner-facing)](https://research.google/blog/users-love-simple-and-familiar-designs-why-websites-need-to-make-a-great-first-impression/)

### Inferences
- Papo's first screen (onboarding, home path) should be visually sparse with one dominant focal element (mascot or primary CTA), and should follow familiar learning-app conventions (path/map, bottom tabs, big green "continue" button) — novelty belongs in illustration, motion and voice, not in layout structure.
- Because the halo inflates perceived usability, beauty can mask real usability problems in testing — run task-based tests, not just preference ratings.
- Evidence is from websites/ATMs mostly, extrapolated to mobile apps.

### Gaps
- No peer-reviewed study found on first-impression timing specifically for mobile app screens or for Arabic-speaking users.

---

## 2. Color: emotion/attention, contrast/accessibility, feedback, cultural meanings

### Takeaway
Color-emotion research is real but fragile (the famous "red impairs achievement" effect has failed to replicate), so pick colors for clarity, contrast and convention, not psychological hacks. Meet WCAG contrast, never encode right/wrong by color alone, and treat green as strongly positive in Arab/Muslim contexts.

### Cited Findings
- [PR] Elliot & Maier (2014), "Color Psychology: Effects of Perceiving Color on Psychological Functioning in Humans," *Annual Review of Psychology* 65:95–120 — reviews color in achievement and affiliation contexts — [PubMed 23808916](https://pubmed.ncbi.nlm.nih.gov/23808916/)
- [PR] Elliot (2015) mini-review: red's meaning is context-dependent (e.g., attractive in mating context, "failure/danger" in competence contexts) — [Frontiers in Psychology](https://www.frontiersin.org/articles/10.3389/fpsyg.2015.00368/full)
- [PR] Replication problems: a 2020 bias-corrected meta-analysis found "no evidential value" for an effect of red on intellectual performance; Larsson & von Stumm (2015, large British adult sample) found no effect; Steele et al. failed in 3 large replications — [Psychonomic Bulletin & Review 2020](https://link.springer.com/article/10.3758/s13423-020-01772-1); [PMC copy](https://pmc.ncbi.nlm.nih.gov/articles/PMC7704521/); [Steele poster 2017](https://www.appstate.edu/~steelekm/documents/Psychonomic2017Poster_Steele.pdf)
- [STD] WCAG 2.2: text contrast ≥ 4.5:1 (large text ≥ 3:1) (SC 1.4.3, AA); UI components and graphical objects ≥ 3:1 against adjacent colors (SC 1.4.11, AA) — [W3C What's New in WCAG 2.2](https://w3.org/WAI/standards-guidelines/wcag/new-in-22/); [WebAIM WCAG 2.2](https://webaim.org/standards/wcag/wcag22)
- [STD][CANON] WCAG SC 1.4.1 Use of Color (A): color must not be the only means of conveying information — [W3C Understanding 1.4.1](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)
- [CANON] Color vision deficiency affects roughly 1 in 12 men and 1 in 200 women (mostly red–green), i.e., red/green right/wrong feedback alone is unsafe — [National Eye Institute](https://www.nei.nih.gov/learn-about-eye-health/eye-conditions-and-diseases/color-blindness)
- Cultural: green is strongly associated with Islam/paradise and appears on pan-Arab flags (land, fertility); red has mixed meanings (passion, strength, danger, martyrs' blood); sources are mostly educational/encyclopedic, not rigorous studies — [Wikipedia: Green in Islam](https://en.wikipedia.org/wiki/Green_in_Islam); [Wikipedia: Pan-Arab colors](https://en.wikipedia.org/wiki/Pan-Arab_colors); [Arab America: Colors of the Arab world](https://www.arabamerica.com/colors-of-the-arab-world-meaning-and-symbolism)
- A 2003 comparative paper argues basic color meanings show more cross-cultural similarities than differences — [Byrne 2003 (Metro library archive PDF)](https://libraryarchives.metro.net:443/DPGTL/articles/2003_culture_communications_color_meanings.pdf)

### Inferences
- Green = correct/progress/primary action fits both global UI convention and Arab cultural positives. Use a warm red/coral for incorrect but pair it with an icon (✗), text ("الإجابة الصحيحة: …"), sound and shape change; never color-only.
- Keep error red softer/warmer than alarm red to reduce threat in a learning context (inference; red-harm effects themselves are not reliably supported).
- Avoid religious-symbol misuse (e.g., don't put playful mascot gags on green crescents); keep green as a functional color.

### Gaps
- No rigorous peer-reviewed study found on color preferences of Arab app users specifically; no study found on red vs. orange error feedback in language-learning apps.

---

## 3. Typography for Arabic and mixed Arabic/Latin UIs; bidi, numerals, RTL mirroring

### Takeaway
Arabic needs larger sizes and more line height than Latin at the same nominal point size; on-screen Arabic legibility evidence is thin and mostly from children (sizes ≥14–16 pt read better than 10). Mirror layout and directional icons, but never mirror digits inside a number, media controls, or physical-object icons.

### Cited Findings
- [PR] Abubaker & Lu (2012), children aged 10–12, Arabic on screen at 10/14/16/18 pt: 10 pt too hard; 14–18 pt better; Simplified Arabic readable, especially at 14 and 18 — [Huddersfield eprint PDF](https://eprints.hud.ac.uk/id/eprint/16427/1/The_Optimum_Font_Size_and_Type_for_Students.pdf); [Pure record](https://pure.hud.ac.uk/en/publications/the-optimum-font-size-and-type-for-students-aged-9-12-reading-ara/)
- [PR] Abubaker (2014 PhD thesis): font size, type and line length for on-screen Arabic, ages 9–13 — [Huddersfield eprint](https://eprints.hud.ac.uk/id/eprint/19509/); conflicting findings on whether typeface affects Arabic reading speed — summarized in [arXiv 2011.02933, "Towards Usability Guidelines for Arabic Websites"](https://arxiv.org/pdf/2011.02933)
- [PR] Leiden PhD (2012) eye-tracking study of Arabic typeface legibility with 72 subjects, described as the first comprehensive study of Arabic typeface legibility — [Leiden repository](https://scholarlypublications.universiteitleiden.nl/access/item%3A2937098/download)
- [STD] Apple HIG Right-to-Left: Arabic text may use Western or Eastern Arabic numerals; digits within a specific number (phone, card) always keep the same order; for progress bars, sliders and rating controls reverse numeral order to match the flipped control — [Apple HIG: Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left); [WWDC22 "Get it right (to left)"](https://developer.apple.com/videos/play/wwdc2022/10107/)
- [STD] Material Design bidirectionality: most important icons to mirror are back/forward and icons showing forward movement; physical objects (keyboard, headset) not mirrored; do not mirror media playback controls — [Material bidirectionality (M1)](https://m1.material.io/usability/bidirectionality.html); [M2 bidirectionality](https://m2.material.io/go/design-bidirectionality); [mdui mirror](https://www.mdui.org/en/design/1/usability/bidirectionality.html)
- Design systems disagree on details: Adobe Spectrum says don't mirror checkmarks or clock icons; Wikimedia Codex mirrors check symbols and media icons — [Adobe Spectrum bidi](https://spectrum.adobe.com/page/bi-directionality); [Wikimedia Codex bidi](https://doc.wikimedia.org/codex/latest/style-guide/bidirectionality.html); [Mozilla RTL guidelines](https://firefox-source-docs.mozilla.org/code-quality/coding-style/rtl_guidelines.html)

### Inferences
- German content inside an Arabic UI is LTR runs inside RTL paragraphs: isolate each German string (Unicode FSI/PDI or `dir="ltr"`/`bdi`, `TextDirection.ltr` in Flutter), left-align German exercise sentences, right-align Arabic instructions. Punctuation at run edges (e.g., "Hallo!") is the classic bidi bug — test it.
- German needs a Latin face with clear umlauts/ß and good I/l/1 distinction; pair a rounded Arabic face (e.g., Cairo, Tajawal, Rubik/Noto Sans Arabic families — choose one with matching weight range) with a rounded Latin face; match optical size: Arabic typically set ~1–2 steps larger than Latin for equal perceived size (practice-based inference; no paper found).
- Numerals: choose per locale (Gulf/Egypt users often read Eastern Arabic ٠١٢٣, Maghreb uses Western) — make it a setting tied to locale; streak/XP counts can use Western digits for consistency with German content (inference).

### Gaps
- No peer-reviewed evidence found on Arabic x-height, line height or minimum size for adult mobile reading, nor on mixed Arabic/Latin mobile legibility. Line-height recommendations below are practitioner convention.

---

## 4. Motion, microinteractions, game feel, haptics/sound, reduced motion

### Takeaway
Most UI animation should last 100–500 ms (≈100 ms for simple feedback, 200–300 ms for modals, exits faster than entrances); use M3 tokens as the scale. "Juice" (squash, bounce, particles, sound) is what makes Duolingo-style apps feel alive, but must be reducible for users with motion sensitivity.

### Cited Findings
- [PRAC] NN/g: most animations 100–500 ms depending on complexity/distance; simple feedback (checkbox/toggle) ~100 ms; modals 200–300 ms; entering slightly longer than exiting (e.g., 300 in / 200–250 out) — [NN/g Animation duration](https://nngroup.com/articles/animation-duration)
- [STD] Material 3 duration tokens: Short1–4 = 50/100/150/200 ms; Medium1–4 = 250/300/350/400; Long1–4 = 450/500/550/600; ExtraLong1–4 = 700/800/900/1000. Easing: Standard cubic-bezier(0.2,0,0,1); Standard decelerate (0,0,0,1); Standard accelerate (0.3,0,1,1); Emphasized decelerate (0.05,0.7,0.1,1); Emphasized accelerate (0.3,0,0.8,0.15) — [material-components-android Motion.md](https://github.com/material-components/material-components-android/blob/master/docs/theming/Motion.md)
- [CANON] Saffer, *Microinteractions: Designing with Details* (O'Reilly, 2013): microinteraction = trigger → rules → feedback → loops & modes — [O'Reilly](https://www.oreilly.com/library/view/microinteractions/9781449342760/)
- [CANON] Swink, *Game Feel: A Game Designer's Guide to Virtual Sensation* (Morgan Kaufmann, 2008): real-time control + simulated space + "polish" (effects that emphasize interaction) — [Routledge/CRC listing](https://www.routledge.com/Game-Feel-A-Game-Designers-Guide-to-Virtual-Sensation/Swink/p/book/9780123743282)
- [PRAC] Duolingo art style: fewest details needed, clear silhouettes, rounder friendlier shapes since 2018 redesign, bright colors on white, exaggerated characters; humor reduces learners' fear of mistakes — [Duolingo blog: Shape language](https://blog.duolingo.com/shape-language-duolingos-art-style/)
- [PRAC] Duolingo character animation done right creates loops tied to higher replay (former head of art); Duolingo uses Lottie/Rive-style vector animation at scale — [LottieFiles Duolingo case study](https://lottiefiles.com/case-studies/duolingo/en); Duolingo design director describes confetti/coins/sound effects as completion celebrations — [Amplitude interview with Yudi Sun](https://www.amplitude.com/blog/next-gen-builders-yudi-sun)
- [STD][CANON] WCAG SC 2.3.3 Animation from Interactions (AAA): motion triggered by interaction can be disabled unless essential; honor OS "reduce motion" (`prefers-reduced-motion`, iOS Reduce Motion, Android "Remove animations") — [W3C Understanding 2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html)

### Inferences
- Each answer check is a microinteraction: trigger (tap "تحقق"), rules, feedback (color + icon + sound + haptic + mascot reaction within ~100 ms), loop (continue). Keep celebration (confetti, mascot dance) ≤ ~1 s and skippable by tap.
- Use haptics sparingly: light tick on selection, success notification haptic on correct, a soft/different pattern on wrong — and a global toggle for sound and haptics (many users learn in public/quiet places).

### Gaps
- I found no Duolingo primary post on sound design or haptics, and no peer-reviewed study in this session quantifying audio feedback's effect on learning outcomes in mobile language apps. Sound effects' benefit should be A/B tested (retention, lesson completion).

---

## 5. Performance perception: Doherty threshold, skeletons vs spinners, app size in MENA

### Takeaway
Aim for sub-400 ms responses to every tap (a heuristic, not a law). Skeleton screens are not reliably better than spinners — evidence is small and mixed — so prefer making things actually fast, preloading the next lesson, and using optimistic UI. App size measurably hurts installs, especially in data-cost-sensitive emerging markets.

### Cited Findings
- [PRAC/historic] Doherty & Thadani (1982, IBM report GE20-0752-00) "The Economic Value of Rapid Response Time" — origin of the 400 ms target; commentators note 400 ms is a practical heuristic, not a proven attention cliff — [IBM VM devpages](https://www.vm.ibm.com/devpages/jelliott/evrrt1.html?lnk=hmhm); [Laws of UX: Doherty threshold](https://lawsofux.com/doherty-threshold/); [Kent Beck commentary](https://newsletter.kentbeck.com/p/the-precious-eyeblink?open=false)
- [PR] Shneiderman (1984) review: frequent users prefer sub-second responses; productivity tends to rise as response time falls — [UMD PDF](https://www.cs.umd.edu/users/ben/papers/Shneiderman1984Response.pdf)
- [PR] Mejtoft, Långström & Söderström (2018), "The effect of skeleton screens" (DOI 10.1145/3232078.3232086): skeleton page scored higher on perceived speed and ease of navigation — cited in [NN/g Skeleton screens](https://nngroup.com/articles/skeleton-screens/); contradicted by [Viget 2017 test, 136 participants](https://viget.com/articles/a-bone-to-pick-with-skeleton-screens) where skeletons lost on every metric. The popular "20–30% faster" claim has no study support.
- [PRAC] Google Play (2017): for APKs < 100 MB, each +6 MB ≈ −1% install conversion; removing 10 MB ≈ +2.5% conversion in markets like India and Brazil; ~70% of emerging-market users consider app size before downloading (correlational; data ~2017) — [Google Play: Shrinking APKs, growing installs](https://medium.com/googleplaydev/shrinking-apks-growing-installs-5d3fcba23ce2); [Android Developers: game size](https://developer.android.com/games/optimize/game-size); [Android Go: reduce app size](https://developer.android.com/guide/topics/androidgo/optimize-size)

### Inferences
- Many Arabic-speaking learners (Egypt, Syria refugees in Germany, Iraq, Morocco) are on mid/low-end Android and metered data → keep the initial download small (target < 30–40 MB), download lesson audio packs on demand, use vector (Lottie/Rive) animation instead of video/PNG sequences.
- Inside lessons, prefetch the next 1–2 exercises (incl. audio) so answer checks are local and instant.

### Gaps
- No MENA-specific device-tier or app-size study found in this session; device-mix claims above are inference, not sourced.

---

## 6. Layout and navigation: thumb zones, bottom nav, targets, Hick/Fitts, progressive disclosure, empty/error states

### Takeaway
Most people use phones one-handed with the thumb and change grips often, so primary actions belong in the bottom area; targets ≥ 44 pt / 48 dp; 3–5 bottom tabs; fewer choices per screen.

### Cited Findings
- [PRAC] Hoober (2013, UXmatters), 1,333 observed users: 49% one-handed, 36% cradled, 15% two-handed; grips change frequently with context; two-thirds of one-handed grips in right hand — [UXmatters](https://uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php); [Smashing: Thumb zone](https://smashingmagazine.com/2016/09/the-thumb-zone-designing-for-mobile-users)
- [STD] WCAG 2.2 SC 2.5.8 Target Size (Minimum, AA): ≥ 24×24 CSS px (or spacing so a 24 px circle doesn't overlap neighbors); SC 2.5.5 (AAA): 44×44 — [W3C Understanding 2.5.8](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)
- [STD][CANON] Apple HIG: hit targets at least 44×44 pt — [Apple HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility); Material: touch targets at least 48×48 dp — [Material 3 accessibility: designing](https://m3.material.io/foundations/designing/structure)
- [STD][CANON] Material 3 navigation bar: for 3–5 top-level destinations — [M3 Navigation bar](https://m3.material.io/components/navigation-bar/guidelines)
- [PR][CANON] Hick (1952) choice reaction time grows with log of number of alternatives — [Hick 1952, QJEP](https://journals.sagepub.com/doi/10.1080/17470215208416600); Fitts (1954) movement time grows with distance/size — [Fitts 1954, J Exp Psych](https://doi.org/10.1037/h0055392)

### Inferences
- In RTL, bottom-nav order mirrors (first tab on the right); right-handed one-hand reach favors bottom-right/center — conveniently where RTL "primary" items sit. Full-width bottom CTA ("تحقق" / "متابعة") is reachable by either thumb in either direction.
- Progressive disclosure: hide leaderboards, settings, grammar tips behind one tap; lesson screens show one task at a time.
- Empty states: use mascot + one CTA ("ابدأ أول درس"); error states: plain Arabic, cause + fix + retry button, never blame the user; offline state should still allow downloaded lessons.

### Gaps
- No RTL-specific thumb-reach study found; NN/g articles on empty/error states not fetched in this session.

---

## 7. Delight: Kano, Norman's three levels, illustration/character style, chunky 3D buttons

### Takeaway
Delight only works on top of a reliable base (Kano: basic needs first); Norman's visceral/behavioral/reflective levels map to look, feel-in-use, and identity (streaks, mascot persona). Chunky 3D buttons give strong press affordance, but evidence is from flat-vs-signifier research, not chunky style per se.

### Cited Findings
- [PR][CANON] Kano et al. (1984), "Attractive quality and must-be quality," *Journal of the Japanese Society for Quality Control* 14(2) — must-be vs one-dimensional vs attractive (delighter) qualities; delighters decay into expectations over time — [J-STAGE](https://www.jstage.jst.go.jp/article/quality/14/2/14_KJ00002952366/_article)
- [CANON] Norman, *Emotional Design: Why We Love (or Hate) Everyday Things* (Basic Books, 2004): visceral, behavioral, reflective levels — [Basic Books](https://www.basicbooks.com/titles/don-norman/emotional-design/9780465051366/)
- [PRAC] Duolingo: rounded friendly shapes, simple shapes, clear silhouettes, exaggerated characters reduce fear of mistakes — [Duolingo shape language](https://blog.duolingo.com/shape-language-duolingos-art-style/)
- [PRAC][CANON] NN/g eyetracking found flat designs with weak signifiers made users less sure what was clickable, i.e., visible depth/affordance cues help — [NN/g Flat UI elements attract less attention](https://www.nngroup.com/articles/flat-ui-less-attention/)

### Inferences
- Chunky button (solid face + darker bottom "lip" 3–4 dp, pressed state translates down and removes lip) = strong signifier + satisfying juice; justified by signifier evidence, not by a study of the chunky style itself (trend component acknowledged).
- Parrot mascot: simple silhouette, limited palette, expressive poses for states (idle, happy, sad-but-encouraging, sleeping for empty streak); avoid guilt-heavy messaging.

### Gaps
- No controlled study found comparing 3D/skeuomorphic-lite "chunky" buttons vs flat buttons on task performance or enjoyment.

---

## 8. Dark mode and accessibility (low vision, color blindness)

### Takeaway
Light mode (positive polarity) gives better legibility for both young and older adults; offer dark mode as preference/comfort (night use, battery on OLED), not as a legibility upgrade, and design it with its own tokens.

### Cited Findings
- [PR] Piepenbrock et al. (2013), *Ergonomics*: positive polarity (dark text on light) advantage in visual acuity and proofreading for younger and older adults; mechanism: brighter screen → smaller pupil → sharper image — [Ergonomics abstract](https://informahealthcare.com/doi/abs/10.1080/00140139.2013.790485); [related PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5213401)
- [PR] Dobres et al. (2017): positive polarity had lower legibility thresholds under dark ambient light, results vary with lighting — [PubMed 28166901](https://pubmed.ncbi.nlm.nih.gov/28166901/)
- [PR] Younger adults may prefer dark for aesthetics, older for reduced fatigue with light (summarized) — [arXiv 2409.10841](https://ar5iv.labs.arxiv.org/html/2409.10841)

### Inferences
- Default to light; follow system setting; dark theme uses off-black (#121212-ish surfaces) and desaturated accents; re-verify 4.5:1 in both themes.
- Support Dynamic Type/font scaling to 200% without truncating Arabic (Arabic ascenders/descenders clip easily — set no fixed heights).

### Gaps
- No study found on dark mode usage share among MENA users.

---

## Concrete design-system rules for Papo (synthesis; sources above, numbers marked "conv." are practitioner convention)

**Type scale (Arabic UI; Latin/German set ~1 step smaller to visually match — conv.)**
- Display 32/40 · Headline 24/32 · Title 20/28 · Body-L 18/28 (exercise prompts) · Body 16/26 (min. for any reading text) · Label 14/20 (min. for UI labels) · Caption 12/18 only for non-essential metadata.
- Arabic line height ≥ 1.5–1.6× (conv.; dots/diacritics clip); German exercise text ≥ 1.4×. Never fixed-height text containers; support 200% scale.
- Weights: Regular 400, Bold 700, Heavy/ExtraBold 800 for buttons. One Arabic + one Latin rounded family max.

**Spacing**: 4-pt base grid; tokens 4/8/12/16/24/32/48; screen side gutter 16 (20 on ≥ 400 dp width); vertical gap between answer tiles ≥ 8–12.

**Touch targets**: ≥ 48×48 dp (Android) / 44×44 pt (iOS); answer tiles and primary CTA ≥ 56 dp tall, full-width CTA pinned in bottom 25% of screen; ≥ 8 dp between adjacent targets; never below WCAG 24 px.

**Motion (M3 tokens)**: tap feedback/press 50–100 ms; toggles/selection 100–150 ms; correct/incorrect banner slide-in 250–300 ms (emphasized decelerate), out 200 ms; screen transitions 300–400 ms; mascot celebration ≤ 1000 ms and tap-to-skip; nothing blocks input > 400 ms. Reduced-motion mode: replace slides/bounces with ≤ 150 ms fades, disable confetti/parallax, keep sound+haptic+color+icon feedback.

**Color roles** (verify all pairs ≥ 4.5:1 text, ≥ 3:1 UI): Primary/Correct = green (Papo brand + success); Error = warm red/coral; Accent/XP = gold/orange; Streak = orange flame; Info/selection = blue; Neutral surfaces = white/very light gray (light), #121212-ish (dark); each role has `container`, `on-container`, `border/lip` (darker 15–20%) variants for chunky buttons.

**Feedback states (answer check)**: Correct = green banner + check icon + "أحسنت!" text + chime + success haptic + mascot happy; Incorrect = coral banner + ✗ icon + correct answer shown in text + soft low tone + light haptic + mascot encouraging (no shame); Neutral/skip = gray. All shown within 100 ms of tap; color never the sole cue. Buttons: default / pressed (translate-y 2–4 dp, lip removed) / disabled (gray, no lip, still 3:1 border) / loading (inline spinner inside button, width fixed).

**RTL rules**: whole layout mirrored (start = right); mirror back/forward/progress/sliders/"next" arrows and the lesson path direction; do NOT mirror media play/pause, checkmarks (pick one rule and apply consistently), clocks, logos, the parrot's handedness-neutral poses unless directional, physical-object icons; digits inside a number never reorder; progress bars fill right→left; every German string isolated as LTR (bdi/FSI…PDI), German exercise blocks left-aligned with `dir=ltr`; numeral system per locale setting (Eastern ٠-٩ vs Western 0-9); test mixed punctuation and umlauts.

**Performance budgets**: tap→visual response ≤ 100 ms; answer check ≤ 100 ms (local); screen/lesson start ≤ 400 ms from cache (Doherty heuristic), ≤ 1 s cold; cold app start ≤ 2 s on a low-end Android (2–3 GB RAM) (conv.); install size target ≤ 30–40 MB with on-demand audio/lesson packs; animations as vector (Lottie/Rive), 60 fps target, drop decorative motion on low-end devices; prefer prefetch/optimistic UI over skeletons; use skeletons only for network lists (leaderboard, friends) and spinners only inside buttons.

**Navigation**: 4–5 bottom tabs max (e.g., الرئيسية/المسار، التدريب، الترتيب، الملف الشخصي), icons + labels; one primary action per screen; progressive disclosure for settings/grammar; designed empty, error, offline and first-run states with mascot + single CTA.

**Accessibility**: WCAG 2.2 AA baseline; screen-reader labels in Arabic, German strings tagged `lang="de"` so TTS reads German correctly; sound/haptics toggles; color-blind-safe feedback (icon+text); light default, full dark theme.

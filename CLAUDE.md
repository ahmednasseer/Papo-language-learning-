# Papo — project instructions

Papo is a German-learning app for Arabic speakers. The user writes Egyptian Arabic; reply in Egyptian Arabic.

## The app's brain (binding)

`papo-brain/` is the evidence-based rulebook for everything in Papo. Each rule is its own file under `papo-brain/rules/<NN Arabic area name>/<NN> <Arabic title that states the rule>.md` (frontmatter: name, old_code, title, area, evidence, old_id); the file name must say what the rule says. Every rule has a short, clear Egyptian Arabic **name** that says what it is about (e.g. «نموذج الذاكرة FSRS», «الجواهر من التعلم أو المتجر»); refer to rules by that name in «» everywhere (docs, code comments, tests), never by a code. Names live in `papo-brain/decisions/rule-names.json`; old codes (ECO-02...) map to names in `papo-brain/decisions/ADR-0014-rule-names-in-egyptian.md`, and older IDs (L1, Q3, Z1...) in `reports/` and `research_notes/` map through `papo-brain/decisions/ADR-0002-renumber-rules.md`. Rules inside an area run from foundational to detail. `papo-brain/INDEX.md` lists every rule and the open conflicts in the current designs.

- At the start of any Papo design, content, copy, curriculum or notification work, read `papo-brain/INDEX.md`, then read every rule file relevant to the task (when in doubt, read the whole area folder). Say which rules the choice follows by name (e.g. "per «تلميح قبل الإجابة», «شكل درس القواعد»").
- `papo-brain/AUDIT.md` lists each designed page's rule violations and the rebuild order; tick pages off there as they are rebuilt.
- New rules go in a new file in the right area folder with the next free number in that area, a new unique Egyptian name (added to `rule-names.json`), a title that states the rule itself, plus one line in INDEX.md; never merge rules back into one file.
- Every rule added, changed or removed gets a short decision record in `papo-brain/decisions/` (rule «سجل قرار لكل تغيير»). When two rules conflict, the ranked tenets in «ترتيب المبادئ وقت التعارض» decide.
- In `AUDIT.md`, P1–P11 are design page names, not rules.
- If a request conflicts with a rule, say so and name the rule before doing it.
- Rules marked 🔵 are tunable defaults; change them only with data or a stated reason, and update the file.
- Evidence behind the rules: `research_notes/علم التعلم لعقل Papo/` and `reports/علم التعلم لعقل Papo.md`.
- Duolingo review research: `replica/verdict.md`, `replica/fixes.md`.
- Engineering/code-quality rules (folders 24–35 in `papo-brain/rules/`: المعمارية، الكود، البيانات والمزامنة، الباك إند، الاختبارات، نظام التصميم في الكود، الترجمة والاتجاه، الصوت، الأداء، التشغيل والإصدار، الإتاحة، الإتقان والجودة) come from `reports/جودة الكود وتجربة المستخدم Papo.md`; read them before writing any app code (decision: `papo-brain/decisions/ADR-0005-engineering-and-ux-rules.md`).

## Design

- Any UI work (Flutter screen, admin dashboard page, artifact, component): load the `ui-ux-pro-max` skill first and follow «UI UX Pro Max في كل تصميم»; read `papo-brain/rules/37 تجربة المستخدم الاحترافية/`. Papo's own identity rules win on color, type and icons.
- No page ships without «مراجعة سينيور قبل أي صفحة»: screenshots of every state go to the `senior-ui-ux-reviewer` agent, then to the owner for the final yes.

Every artifact link lives in `papo-brain/ARTIFACTS.md`; add each new artifact there the moment it is created.

Designs live on the Claude Design canvas https://claude.ai/artifact/FJ5pSnDayfq3eWJWJT85tn (page v1 = old screens, v2 = redesign). Read the live version before editing; images must be uploaded assets referenced by `/_blob/<id>`.

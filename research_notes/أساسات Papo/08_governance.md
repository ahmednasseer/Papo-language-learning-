# Product Governance for Papo: Keeping Product, Design, Content and Engineering Coherent

Context: Papo is a planned language app. It has about 120 design/learning rules in separate files, designs on a canvas, a 1-3 person team, and no code yet. Evidence ratings: **strong** (peer-reviewed empirical or controlled study), **medium** (named practitioner or company primary source, or a small or vendor study), **inference** (my reasoning from the sources).

## 1. Decision records (ADRs), RFCs / design docs, and principle hierarchies

### Takeaway
ADRs are the cheapest and best-supported way to record "why", and they suit a 1-3 person team: one short Markdown file per decision, stored next to the rules, superseded rather than edited. RFCs and design docs scale the same idea up to larger orgs. Tenets or principles, ordered and open to revision ("unless you know better ones"), settle trade-offs that facts cannot. The research on ADR outcomes is thin. Most of the support is practitioner consensus (medium).

### Cited Findings
- Michael Nygard coined "Architecture Decision Record" in a 2011 article. Once accepted, an ADR should not be reopened. A new ADR supersedes it. Status values run proposed, accepted, superseded. **Medium** — [Fowler, ArchitectureDecisionRecord](https://www.martinfowler.com/bliki/ArchitectureDecisionRecord.html)
- ADRs exist so that people months or years later can understand why the system is built the way it is. Red Hat recommends a dedicated ADR folder kept next to the source, with one decision per record. **Medium** — [Red Hat, ADRs](https://www.redhat.com/architect/architecture-decision-records)
- Thoughtworks Tech Radar moved "Lightweight ADRs" from Trial (Mar 2017) to Adopt (May 2018). It recommends storing them in source control rather than a wiki so they stay in sync with the work, and says most projects have no reason to skip the technique. The blip is no longer on the current Radar edition. **Medium** — [Thoughtworks Radar](https://www.thoughtworks.com/radar/techniques/lightweight-architecture-decision-records); MADR template and tooling at [adr.github.io](https://adr.github.io)
- An action research study (ECSA 2024) introduced ADRs at a microservice company that had no decision documentation. ADRs addressed documentation culture, knowledge transfer and "what to document". They did not solve documenting shared or distributed components. Where the records are stored strongly affected how useful people found them. The authors note that the evidence base on ADR use is thin. **Strong-ish (single case, action research)** — [ECSA 2024 paper](https://rebekkaa.github.io/files/2024_ECSA.pdf); [conference page](https://conf.researchr.org/details/ecsa-2024/ecsa-2024-research-papers/9/Introducing-Architecture-Decision-Records-in-Practice-An-Action-Research-Study)
- Practitioner concerns about ADRs: documenting too much or too little, prioritisation, where to put them, and keeping them current. **Medium** — [Chalmers record](https://research.chalmers.se/en/publication/538920)
- Adoption was limited: only 6 of 46 surveyed architects reported using ADRs. **Medium** — [arXiv 2210.16089](https://arxiv.org/pdf/2210.16089)
- Google's design docs are informal. Their form fits the project, the sweet spot is about 10-20 pages for larger projects, they rarely contain code, and they are written to get feedback before coding. Google also requires a separate privacy design doc. **Medium** — [Malte Ubl, Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)
- RFCs and design docs help teams build faster by clarifying assumptions and circulating plans early. Formats vary widely, from heavy design docs to ADRs. **Medium** — [Pragmatic Engineer, Companies using RFCs/design docs](https://blog.pragmaticengineer.com/rfcs-and-design-docs/)
- At Uber, early RFCs in Google Docs became hard to find. Uber moved to a tiered planning process and a searchable tool holding planning docs and PRDs, with approvers clearly marked. **Medium** — [Orosz, Scaling Engineering Teams via RFCs](https://blog.pragmaticengineer.com/scaling-engineering-teams-via-writing-things-down-rfcs/)
- Critique of Stripe-style committees: the reception a proposal got correlated with the author's rank. **Medium (single practitioner)** — [brandur, RFCs and review councils](https://brandur.org/fragments/rfcs-and-review-councils)
- Practitioner maxim: "An RFC without a deadline and a decider is just a long email." **Medium (opinion)** — [Critical Path](https://buttondown.com/critical-path/archive/an-rfc-without-a-deadline-and-a-decider-is-just-a/)
- Amazon tenets align people on questions that cannot be settled with facts. They end with "unless you know better ones", which invites challenge and revision. **Medium** — [AWS, Tenets provide essential guidance](https://aws.amazon.com/blogs/enterprise-strategy/tenets-provide-essential-guidance-on-your-cloud-journey); [AWS, Tenets: supercharging decision-making](https://aws.amazon.com/blogs/enterprise-strategy/tenets-supercharging-decision-making)
- The AWS Rust team separates a charter (what we do) from tenets (how we do it), and uses its tenets day to day to resolve trade-offs. **Medium** — [AWS Open Source Blog](https://aws.amazon.com/blogs/opensource/how-our-aws-rust-team-will-contribute-to-rusts-future-successes)
- Secondary write-ups suggest 5-7 tenets per team and stress that they be memorable. **Inference/low** (not official) — [Pedro Del Gallego](https://pedrodelgallego.github.io/blog/amazon/mental-models/decision-making/tenets-at-amazon); [Medium summary](https://medium.com/fact-of-the-day-1/tenets-at-amazon-a2bb8a56ae94)
- Duolingo's handbook is built on five principles, framed as lessons learned from experience. It acknowledges that the principles are in tension with one another. **Medium** — [Duolingo Handbook](https://handbook.duolingo.com); [Mind the Product summary](https://www.mindtheproduct.com/lessons-from-duolingos-product-handbook/); [Duolingo operating principles](https://blog.duolingo.com/operating-principles)
- Linear's method is opinionated about practice: fast, integrated tools, and "write issues, not user stories" (an issue needs only a title, team and status). **Medium** — [Linear Method](https://linear.app/method); [Linear docs](https://linear.app/docs/linear-method)

### Inferences
- For Papo: keep `decisions/NNNN-title.md` (Nygard or MADR format: Context / Decision / Status / Consequences / **Rules affected**) in the same repo as the 120 rule files. Write an ADR whenever a rule is added, changed, or overridden by another rule. This is the Thoughtworks "keep it with the work" advice, and it addresses the ECSA finding that placement determines usefulness.
- 120 flat rules need a **precedence order**. Put 5-7 ranked tenets at the top (for example: learner safety and privacy > pedagogical correctness > accessibility > motivation/game feel > visual polish > engineering convenience). When two rules conflict, the higher tenet wins and an ADR records the outcome. Amazon's "unless you know better ones" stance keeps the tenets revisable. **Inference**
- A full RFC process is overkill for 1-3 people. A one-page design doc per feature, reviewed by the other person, with a named decider and date, captures most of the value. **Inference**, based on Ubl and Critical Path.

### Gaps
- I found no controlled study that measures defect or rework reduction from ADRs or design docs. Stripe's internal process details sit behind a paywall (Pragmatic Engineer). I found no public, primary Stripe "product principles" document.

## 2. Domain-Driven Design: ubiquitous language, bounded contexts, context maps

### Takeaway
Ubiquitous language is one rigorous vocabulary shared by domain experts and builders, and a bounded context is the boundary inside which each term has exactly one meaning. These ideas are widely endorsed, but the evidence that they reduce defects is weak. A 2023 systematic review found that many DDD studies lack empirical evaluation. Treat them as a well-reasoned practice, not a proven one.

### Cited Findings
- Ubiquitous Language (Evans) is the practice of building a common, rigorous language between developers and users, based on the domain model, because software handles ambiguity poorly. **Medium** — [Fowler, UbiquitousLanguage](https://martinfowler.com/bliki/UbiquitousLanguage.html)
- Bounded Context: large models are split into contexts. Because models act as a ubiquitous language, a different model is needed where the language changes, and human culture usually sets that boundary. **Medium** — [Fowler, BoundedContext](https://martinfowler.com/bliki/BoundedContext.html)
- The Open Group standard defines a bounded context as an explicit boundary within which a specific ubiquitous language is consistent and unambiguous, and covers context maps among its strategic patterns. **Medium** — [Open Group O-AA, DDD strategic patterns](https://pubs.opengroup.org/architecture/o-aa-standard/DDD-strategic-patterns.html)
- A systematic literature review of 36 peer-reviewed studies (Özkan, Babur, van den Brand) found that DDD improved software systems, with emphasis on Ubiquitous Language, Bounded Context and Domain Events. It also found that some studies lacked empirical evaluation and called for more. **Strong (SLR), but the underlying evidence is weak** — [arXiv 2310.01905](https://arxiv.org/abs/2310.01905)
- I found no study that directly links ubiquitous language to defect counts (search result above). The closest is industrial action research by the same group on DDD refactoring and maintainability. **Gap noted** — [arXiv 2310.01905](https://arxiv.org/html/2310.01905v4)

### Inferences
- A language app carries real ambiguity risk. "Lesson", "unit", "skill", "streak", "XP", "level", "mistake", "review", "mastery" and "word" can each mean different things to the content author, the designer and the code. A single `glossary.md` (term, definition, owner context, synonyms not to use, example) that every rule file and canvas label must use is cheap, and it targets exactly this ambiguity. **Inference**
- Likely bounded contexts for Papo: Curriculum/Content, Learning Engine (spaced repetition, mastery), Progress/Gamification, Identity/Account, Monetization, Social (if any). A one-page context map showing which context owns each term (for example, "level" in Curriculum vs "level" in Gamification) prevents the most common naming collisions. **Inference**
- Rename terms on the canvas and in the rule files together. A glossary nobody enforces decays. A simple lint (grep for banned synonyms) works before any code exists. **Inference**

### Gaps
- There is no quantitative defect evidence for ubiquitous language. A 2026 large-scale open-source DDD characterisation ([arXiv 2607.06471](https://arxiv.org/pdf/2607.06471)) exists, but I could not verify whether it measures defects.

## 3. Design system governance (Material, Polaris, Carbon, Duolingo) and evidence of impact

### Takeaway
Mature systems govern through a small set of stewards, a defined contribution and review flow, and documentation that is part of the system. Evidence of impact is medium: a vendor-run controlled experiment (Figma, 34% faster) and a small Carbon study (consistency improved for 5 of 8 developers). Both rely on the system being current and fitting the task.

### Cited Findings
- Figma's data-science experiment: participants with a design system finished a task 34% faster than those without. The system was directly applicable and up to date. Figma notes that real teams fall between that ideal and partial fit. **Medium (vendor, controlled)** — [Figma, Measuring the value of design systems](https://www.figma.com/blog/measuring-the-value-of-design-systems/)
- Sparkbox had developers build a form from scratch and then with IBM Carbon. Visual consistency improved for 5 of 8 developers, and only one developer's from-scratch version clearly beat their Carbon version. The sample was small. **Medium (small study)** — [Sparkbox](https://sparkbox.com/foundry/design_system_roi_impact_of_design_systems_business_value_carbon_design_system)
- A FHNW bachelor thesis at SIX Group compared three projects. Efficiency, consistency and learning were highest in the project using a shared Figma library and lowest in the ad hoc one. **Medium-low (small case comparison)** — [FHNW](https://studierendenprojekte.wirtschaft.fhnw.ch/view/5089)
- Figma recommends defining metrics for a design system (adoption, coverage, and so on). **Medium** — [Figma, Design systems 104: making metrics matter](https://www.figma.com/blog/design-systems-104-making-metrics-matter/)
- Polaris: all contributions go through GitHub, except the Figma UI kits. Large changes start with a written proposal or GitHub discussion. Staff review for fit with the system, user need and quality. Figma changes need a Polaris design reviewer. The reviewing role is called "steward". Documentation contributions have their own guide. **Medium** — [Polaris Contributing](https://polaris.shopify.com/contributing); [Documenting in Polaris](https://polaris.shopify.com/contributing/documentation)
- Brad Frost's governance process starts with a conversation with the design system team. It then runs a concept review and a formal design/dev workflow, and was later extended with separate paths for bugs, design discrepancies, new features and "recipes" (product-specific compositions that stay outside the core). **Medium** — [Frost, A design system governance process](https://bradfrost.com/blog/post/a-design-system-governance-process/); [Frost, bugs, discrepancies, features, recipes](https://bradfrost.com/blog/post/design-system-governance-bugs-design-discrepancies-features-and-recipes/); [Big Medium](https://bigmedium.com/ideas/master-design-system-governance-weird-trick.html)
- EightShapes on stewarding contributions. **Medium** — [EightShapes](https://eightshapes.com/articles/stewarding-design-system-contributions/)
- Duolingo: the Duolingo Design System was its first shared library for its visual language, built so designers could build screens faster without limiting creativity. An effective system should first reduce inconsistencies. **Medium (quoted designer)** — [Dribbble, What are design systems](https://dribbble.com/stories/2019/02/22/what-are-design-systems)
- Duolingo's core-tabs redesign warns that consistency without purpose makes tabs lose their uniqueness, and balances consistency with purpose. **Medium** — [Duolingo blog, core tabs redesign](https://blog.duolingo.com/core-tabs-redesign)

### Inferences
- For a pre-code team, the "design system" is (a) tokens (colour, type, spacing, radius, motion), (b) a component inventory on the canvas, where each component has states (default, pressed, disabled, loading, error) and a link to the rule files it implements, and (c) a "recipes" layer for Papo-specific compositions such as lesson cards and celebration screens, kept separate from the core. Frost's recipe distinction keeps the core small. **Inference**
- With 1-3 people, governance means one named steward per layer (design system, content, engineering) and a rule that nothing new goes on the canvas unless it is in the inventory or comes with an ADR adding it. **Inference**
- The Figma result only holds when the system is current. Every canvas change and rule change must land together (one change, one ADR or changelog line). **Inference** from Figma's caveat

### Gaps
- I found no public governance write-up from Material or Carbon in this pass. Duolingo has no public design-system documentation site (design.duolingo.com reportedly redirects to a small blog hub, which is secondhand). I found no independent, non-vendor controlled studies.

## 4. Definition of Done, acceptance checklists, and requirement traceability

### Takeaway
A Definition of Done (DoD) is a shared, objective quality bar that every increment must meet. Traceability has the strongest empirical result in this whole area. Rempel and Mäder (IEEE TSE 2017) found that more complete requirement traceability correlates with lower defect rates. A lightweight trace (feature → rules → screens → acceptance checks) is feasible for 1-3 people in plain Markdown or a spreadsheet.

### Cited Findings
- The 2020 Scrum Guide: the Definition of Done is the formal description of the state of the Increment when it meets the required quality measures. It is a commitment created by the Scrum Team. An organizational standard is a baseline that teams may add to, and teams on one product share a common DoD. Work that does not meet the DoD is not released. **Medium (canonical practice source)** — [Scrum Guide 2020](https://www.scrumguides.org/scrum-guide.html); [Scrum.org, 2020 DoD created by the Scrum Team](https://www.scrum.org/resources/blog/2020-scrum-guide-definition-done-created-scrum-team)
- Keep the DoD objective and keep subjective approval separate. **Medium (practitioner)** — [Scrum.org, DoD objective vs subjective](https://www.scrum.org/resources/blog/definition-done-objective-vs-subjective)
- Rempel and Mäder, "Preventing Defects: The Impact of Requirements Traceability Completeness on Software Quality", IEEE TSE 43(8):777-797, 2017: traceability completeness significantly affects a component's defect rate, and more complete traceability goes with fewer defects. **Strong (peer-reviewed empirical)**. The exact effect sizes were not verified because the full text was not reachable. — [researchr entry](https://researchr.org/publication/RempelM17); [Wikipedia, Requirements traceability](https://en.wikipedia.org/wiki/Requirements_traceability)
- Mäder and Egyed (Empirical Software Engineering 2015) studied whether developers benefit from traceability during maintenance. The widely cited result is faster and more correct maintenance tasks with traceability, but I did not verify the numbers in this pass. — cited in [Grand Challenges of Traceability](https://arxiv.org/pdf/1710.03129)
- Traceability is created and maintained by humans, who make mistakes, so its quality has to be assessed. **Medium** — [Rempel and Mäder, quality model for traceability](https://dl.gi.de/items/63818d09-7d63-4ae0-9e1e-b3bbb251a4d1/full)
- Requirements quality affects whether trace links can be recovered at all. Vague requirements produce poor traceability. **Medium** — [Chalmers, How requirements quality makes or breaks traceability link recovery](https://research.chalmers.se/publication/554139)

### Inferences
- A lightweight Papo DoD for a feature or screen, before it counts as "designed": (1) every rule ID it implements is listed; (2) all states are drawn (loading, empty, error, offline, success); (3) only glossary terms are used; (4) only tokens and components from the inventory are used, or an ADR adds new ones; (5) accessibility checks pass (contrast, target size, text scaling, RTL if relevant); (6) entry and exit links exist in the flow map; (7) content rules are met (level-appropriate language, audio present); (8) analytics events are named. After coding, add tests that map to acceptance criteria. **Inference**
- Traceability for 120 rules: give each rule a stable ID (for example `PED-014`, `UI-032`). Each feature spec lists the rule IDs it satisfies, and each canvas frame is tagged with the feature ID. A simple script or spreadsheet can then flag rules no feature cites (dead or untested rules) and features that cite no rules. This is the Rempel and Mäder "completeness" property at small scale. **Inference**

### Gaps
- I found no empirical study of DoD on its own and quality outcomes. The evidence is practitioner-level. The Rempel and Mäder effect sizes and the Mäder and Egyed numbers need a check against the full texts.

## 5. Information architecture, journey maps and service blueprints (no orphan screens, consistent states)

### Takeaway
A journey map (one actor, one scenario, the user's view) plus a service blueprint (what the system and people do behind each step) together show whether every screen has an entry, an exit and a backing process. Put an IA/flow map alongside them and orphan screens and dead ends become visible before code. The evidence is practitioner methodology (NN/g, medium).

### Cited Findings
- A journey map visualizes one specific actor's process through one scenario toward a goal. "User journey map" and "customer journey map" are interchangeable terms, and an experience map is broader and not tied to one product. **Medium** — [NN/g, Journey Mapping 101](https://www.nngroup.com/articles/journey-mapping-101/)
- A service blueprint is tied to one specific customer journey. It shows how people, processes and props (frontstage and backstage) support each customer touchpoint. It is built from research or an existing journey map. **Medium** — [NN/g, Service blueprints definition](https://nngroup.com/articles/service-blueprints-definition/); [NN/g, Service blueprinting in practice](https://www.nngroup.com/articles/service-blueprinting-practice/)
- The journey map takes the customer's perspective, and the blueprint documents how the organization delivers it. They share the customer-actions lane when persona and scope match. **Medium** — [NN/g, Service blueprinting FAQ](https://www.nngroup.com/articles/service-blueprinting-faq/)
- NN/g describes a 5-step blueprinting process. **Medium** — [NN/g, 5 steps to service blueprinting](https://www.nngroup.com/articles/5-steps-service-blueprinting/)

### Inferences
- For Papo, map 5-8 core journeys: first open → placement → first lesson; daily lesson loop; mistake → review; streak break → recovery; subscription/paywall; account deletion; offline lesson. Each canvas screen must sit on at least one journey with a defined entry and exit. A screen on no journey is an orphan: delete it or assign it. **Inference**
- In the blueprint, the backstage lane is where engineering and content consistency show up. For example, "lesson complete" requires a progress write, an XP award, a streak update and a spaced-repetition schedule, all named in the glossary and owned by one bounded context. **Inference**
- A state matrix (screen × {loading, empty, error, offline, success}) on the canvas, linked from the DoD, enforces consistent states across screens. **Inference**

### Gaps
- I found no empirical studies quantifying the defect or consistency impact of journey maps or blueprints. The evidence is method guidance. I did not search IA-specific sources (for example, Rosenfeld and Morville) in this pass.

## Summary: lightweight governance stack for Papo (inference, built from the findings above)
1. `tenets.md`: 5-7 ranked tenets, used as the tie-breaker between rules ("unless we know better ones").
2. `glossary.md` plus a one-page context map: one meaning per term, per context.
3. `rules/` with stable IDs. Each rule file lists its tenet, its owner, and the ADRs that changed it.
4. `decisions/`: Nygard/MADR ADRs, append-only and superseded rather than edited, stored next to the rules.
5. `features/`: one-page spec per feature, listing rule IDs, journey, states and acceptance criteria. Canvas frames are tagged with the feature ID.
6. `definition-of-done.md`: an objective checklist covering design-done before code and code-done after.
7. `journeys/`: 5-8 journey maps and blueprints, plus a screen inventory with an orphan check.
8. A trace check (spreadsheet or script) that flags uncited rules, features with no rules, and screens on no journey.

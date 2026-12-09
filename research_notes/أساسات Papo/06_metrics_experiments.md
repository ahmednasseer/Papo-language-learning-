# Product Measurement, Experimentation and Learning-Efficacy Evaluation for Papo (German for Arabic speakers)

Evidence ratings: **strong** = peer-reviewed or primary first-party data with a clear method; **medium** = company-reported data, practitioner accounts, or credible secondary write-ups; **inference** = my reasoning from the cited findings, not a sourced fact.

Context: the existing rule H1 (`F:/NewProject/papo-brain/rules/12-habit-loop/H1-north-star-curr.md`) says: north star = active-learner return rate (CURR) because it was Duolingo's strongest DAU lever (5x any other), paired with a learning metric (spaced-recall accuracy, CEFR milestone pass rate). Any experiment that raises usage but lowers learning is rejected, even if it raises revenue. Evidence 🟡 (Mazal/Lenny 2023). The notes below confirm that rule, sharpen its definitions, and propose extensions (summarised at the end of Q1 and Q3 Inferences).

## Q1. Duolingo's growth model (DAU, CURR, resurrection), A/B testing culture and guardrails

### Takeaway
Duolingo's growth model splits every user into exactly one daily state. Simulations showed that current-user retention (CURR) moved DAU about 5x more than the next-best lever, and acting on it grew DAU 4.5x in four years (medium: company account in Lenny's Newsletter). Experiments run at scale with guardrail metrics, mostly engagement and retention, that cannot be harmed without senior review. Notification volume is protected on purpose (medium).

### Cited Findings
- **User-state definitions (medium):** New = first day ever. Current = active today and on at least one of the prior 6 days. Reactivated = back after 7–29 days away. Resurrected = back after 30+ days. At-risk WAU = inactive today but active in the prior 6 days. At-risk MAU = inactive 7 days but active in the prior 23. Dormant = inactive 31+ days. New + Current + Reactivated + Resurrected = DAU; DAU + at-risk WAU = WAU; WAU + at-risk MAU = MAU. — [Lenny's Newsletter, Jorge Mazal, "How Duolingo reignited user growth"](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- CURR was adapted from Zynga's weekly "current users retention rate" to a daily view. The article gives no formal formula. The implied definition is the share of yesterday's Current users who are active again today (inference about the exact formula). — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Sensitivity analysis (medium):** each transition rate was moved by 2% per quarter for 3 years with the others held constant. CURR's effect on DAU was about 5x the second-best lever (iWAURR) and 6x CURR's own effect on MAU. — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Outcomes (medium):** DAU growth had fallen to single digits year over year by mid-2018. DAU then grew 4.5x over four years. CURR rose 21%, which cut daily churn of the best users by more than 40%. The share of DAU on a 7+ day streak almost tripled, to more than half of DAU. — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Levers (medium):** leaderboards raised total learning time 17% and tripled highly engaged learners (1+ hour a day, 5 days a week). D1 and D7 improved significantly, but CURR significance could not yet be computed at launch. Referrals raised new users only 3%. A gamified move counter was neutral. — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Selection-bias warning (medium):** the 10-day-streak correlation with lower drop-off was flagged as likely partly selection bias, which is why it was tested causally. — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Notification channel as guardrail (medium):** timing, copy and templates were optimised with A/B tests and a bandit, but raising notification volume needed strong justification and CEO approval ("protect the channel", after a Groupon cautionary tale). The team also deliberately deprioritised new-user retention to focus on CURR. — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Guardrail metrics (medium, secondary):** metrics that "can never be hurt without a deliberate, senior-level review", generally engagement and retention rather than monetisation. — [FirstMark, "How Duolingo Runs Experiments at Scale"](https://firstmark.com/story/how-duolingo-runs-experiments-at-scale/). Guardrails are used so changes are not shipped too fast without understanding their implications, and metrics are checked daily. — [Google Play Dev, "Mindful Experimentation"](https://medium.com/googleplaydev/mindful-experimentation-1f291fc16b78)
- **Platform (medium):** gradual rollouts, and report templates that pair each experiment's own metrics with universal metrics that are always reviewed. — [Duolingo blog, "Improving Duolingo one experiment at a time"](https://blog.duolingo.com/improving-duolingo-one-experiment-at-a-time). Scale: 3,000+ A/B tests reported, and up to ~100 running at once. — summarised from [Google Play Dev, "1% improvement every week"](https://medium.com/googleplaydev/duolingo-1-improvement-every-week-ab7d61689119) and [TechCrunch](https://techcrunch.com/?p=2171178). I did not verify the exact figures in the full texts.
- **Testing tenets from Duolingo's growth lead (medium):** [First Round Review, Gina Gotthilf](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker). Found but not fetched in full.
- **Learning algorithm validated by A/B test (strong, peer-reviewed plus operational test):** half-life regression (HLR) cut recall-prediction error by 45%+ versus baselines and raised daily engagement 12% in an operational user study. The blog reports retention up 9.5% for practice sessions and 1.7% for lessons. — [Settles & Meeder, ACL 2016](https://preview.aclanthology.org/landing_page/P16-1174); [Duolingo blog, "How we learn how you learn"](https://blog.duolingo.com/how-we-learn-how-you-learn)

### Inferences
- H1's choice of CURR is well grounded, but the 5x figure is Duolingo's own simulation at Duolingo's scale and state mix. Papo should rerun the same sensitivity model on its own transition rates once it has about 8–12 weeks of data. The biggest lever may differ early on, when new-user retention dominates because few users are "current" yet. (inference)
- Proposed extension to H1: define the states exactly as Duolingo does, with "active" = completed at least one *learning unit* (lesson or review session with answers), not app opened. That stops CURR being inflated by opens driven by notifications or streak repairs. (inference)
- Add a standing guardrail set to H1: notification volume per user, notification opt-out and uninstall rate, crash rate, refund rate, and a learning guardrail (recall accuracy on spaced-review items), all non-degradable without owner sign-off. (inference, modelled on the Duolingo practice above)
- HLR is a precedent for a learning-quality change (better spacing) that also raised retention. Learning and engagement are not always in tension, which supports H1's "both metrics" framing. (inference)

### Gaps
- No primary Duolingo source lists its exact guardrail metrics or OEC formula. FirstMark and Google Play are secondhand.
- The CURR formula and Duolingo's "active" threshold are not published.

## Q2. Experimentation best practice (Kohavi, OEC, guardrails, novelty, small-sample, Bayesian vs frequentist, holdouts, metric gaming)

### Takeaway
Kohavi's framework says: pick an OEC of short-term metrics that predict long-term value (not revenue alone), always run trust guardrails such as sample-ratio mismatch (SRM) plus organisational guardrails, and watch for novelty effects over time (strong: book and peer-reviewed papers). Small startups cannot detect small lifts. They should test only bold changes, use qualitative research, and use sequential or properly corrected tests. Choosing Bayesian methods does not by itself fix peeking (medium).

### Cited Findings
- **OEC must be clear, and revenue alone is insufficient (strong).** — [Kohavi, Tang & Xu, *Trustworthy Online Controlled Experiments*, Cambridge excerpt](https://assets.cambridge.org/97811087/24265/excerpt/9781108724265_excerpt.pdf). Bing's OEC weighs revenue against user-experience metrics, including sessions per user. — [Ch. 1 "Introduction and motivation"](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/701E908D3B64F6948FDCE242465B1862/9781108724265c1_3-25.pdf/introduction-and-motivation.pdf)
- **Classic metric-gaming example (strong/medium):** queries per user as Bing's OEC would have rewarded a worse search engine, because users had to search more. Bing instead aimed to minimise queries per task and maximise tasks or sessions. — [GrowthBook summary of Kohavi](https://blog.growthbook.io/designing-ab-testing-experiments-for-long-term-growth); [Kohavi slide deck](https://www.exp-platform.com/Documents/2016-12PavelUPittNR.pdf)
- **Short-term metrics should predict long-term value (strong):** — [Dmitriev, Frasca, Gupta, Kohavi, Vaz, "Pitfalls of Long-Term Online Controlled Experiments"](https://www.microsoft.com/en-us/research/?p=683337). Sessions-per-user metrics predict long-term goals, but slow user learning delays treatment effects, so short tests can mislead. — [Hohnhold, O'Brien & Tang, KDD 2015](https://Www.Gwern.net/doc/economics/advertising/2015-hohnhold.pdf)
- **Guardrails come in two types, organisational and trust (strong):** SRM should be checked in every experiment to protect internal validity. — [Cambridge chapter, "Sample Ratio Mismatch and Other Trust-Related Guardrail Metrics"](https://www.cambridge.org/core/books/trustworthy-online-controlled-experiments/sample-ratio-mismatch-and-other-trustrelated-guardrail-metrics/8DBB0F59AC7729D7BC6B94690DB9CCD5). SRM is detected with a chi-squared test of observed versus configured split. — [Fabijan et al. checklists, via The Morning Paper](https://blog.acolyer.org/2019/07/10/three-key-checklists-and-remedies-for-oces/)
- **Novelty effects (strong):** some changes win only because they are new, and the effect wears off. Analysing the effect over time (day-by-day treatment effect) detects it. — [Fabijan et al., via The Morning Paper](https://blog.acolyer.org/2019/07/10/three-key-checklists-and-remedies-for-oces/)
- **Platform trust checks (strong):** A/A tests and SRM tests are needed to trust an experimentation platform. — [Larsen et al., "Statistical Challenges in Online Controlled Experiments", The American Statistician](https://arxiv.org/pdf/2212.11366.pdf)
- **Small-sample reality (medium, secondary attribution):** detecting single-digit lifts needs a few hundred thousand users. Below that, user research is often a better use of time. This is attributed to Kohavi by a secondary site and was not verified in his own writing. — [Coddy.tech reality check](https://coddy.tech/tools/ab-test-calculator/reality-check). Small startups should pick bold changes, since small changes can stretch tests to months, and user tests are a better use of time at small scale. — [Tom Tunguz](https://www.tomtunguz.com/ab-testing-saas/index.md); [UX Planet](https://uxplanet.org/why-smaller-websites-shouldnt-bother-with-a-b-testing-5f28b8b1a14d)
- **Bayesian vs frequentist (medium):** a flat prior with a "stop when P(B>A)>0.95" rule reproduces the false-positive rate of frequentist peeking. Spotify uses group-sequential tests and always-valid intervals instead. — [Spotify Engineering, "Why Spotify Is Not Using Bayesian A/B Testing" (2026)](https://engineering.atspotify.com/2026/9/why-spotify-is-not-using-bayesian-a-b-testing/); [Spotify Confidence, "Why not Bayes"](https://confidence.spotify.com/why-not-bayes). The counter-view is that Bayesian output is easier for stakeholders to read and informative priors can help. — [GrowthBook](https://www.growthbook.io/insights/what-bayesian-experiments-when-should-you-use-them); [Statsig](https://statsig.com/blog/informed-bayesian-ab-testing)
- **Measuring cumulative impact:** the long-term holdout (a small permanent control group) is standard industry practice, but my searches found no fetched primary source on it. See Gaps.

### Inferences
- **Papo's OEC (inference):** CURR (learning-unit-active), combined with a learning guardrail that is non-degradable. Learning should not be an optional secondary metric. This is the Bing lesson applied to learning apps: "more sessions" can mean the lesson is confusing, just as "more queries" meant worse search.
- **Gaming risks specific to Papo (inference):** streak freezes or repairs, notification spam, easier questions (raising accuracy while lowering learning), XP for trivial taps, and lesson-shortening all lift engagement metrics. Each needs a paired learning check, such as delayed-recall accuracy on items first seen 7+ days earlier, measured on *held-out review items*, not on items the variant itself made easier.
- **Small-scale playbook (inference):**
  1. Until the app has tens of thousands of weekly learners, A/B test only big swings (onboarding flow, placement test, daily-goal design). Use 50/50 splits, a pre-registered single primary metric, a fixed horizon or group-sequential design, and an SRM check.
  2. Use higher-sensitivity metrics (D1/D7 learning-active, lessons per learner) as leading indicators, and treat CURR as directional.
  3. Run every test at least 2 full weeks so weekday cycles and novelty decay show up, and plot the daily effect.
  4. Keep a 5% long-term holdout from the gamification layer (leagues, streak mechanics) to measure cumulative effects on both retention and exam outcomes.
  5. Use qualitative sessions with Arabic-speaking learners for everything else.
- **Statistics choice (inference):** use frequentist tests with sequential correction (or Bayesian with explicitly reported decision rules). The method matters less than not peeking and not testing many metrics without correction.

### Gaps
- Primary text on long-term holdout design (size, duration) was not retrieved.
- I could not verify Kohavi's own minimum-user figure in his writing.

## Q3. Learning-efficacy evidence for language apps (Duolingo, Babbel, critiques, designs, speaking)

### Takeaway
Most efficacy evidence is company-funded, uses volunteer completers, and is cross-sectional or pre/post without a control group. The best studies use standardised external instruments (ACTFL reading/listening tests, OPI, Versant) and benchmark against university-semester norms (medium overall; the peer-reviewed papers are strong on method transparency but weak on causal design). No large independent RCTs were found.

### Cited Findings
- **Vesselinov & Grego (2012), Duolingo-funded (medium):** Spanish learners over about 8 weeks (Sep–Nov 2012). The mean gain was 8.1 points per hour of study (95% CI 5.6–10.7). Participants were volunteers recruited via an ad, with a 2-hour minimum threshold (30 hours recommended). Funded by Duolingo, but data collection and analysis were independent. — [Report (Scribd copy)](https://www.scribd.com/doc/295554832/DuolingoReport-Final); [TechCrunch coverage](https://techcrunch.com/2013/01/17/study-learning-spanish-with-duolingo-can-be-more-effective-than-college-classes-or-rosetta-stone/amp). Headline claim: about 34 hours on Duolingo equals one university semester. This figure appears in secondary sources and I did not confirm it in the original.
- **Critique (medium):** Krashen notes large variability (SD 12.1, median only 3.9 points per hour), and argues a real semester involves far more than 34 hours, so the equivalence is loose. — [Krashen, "Does Duolingo trump…"](https://www.scribd.com/doc/311656246/krashen-does-duolingo-trump-pdf); [Krashen, research on Duolingo](https://mail.sdkrashen.com/content/articles/research_on_duolingo.pdf)
- **Independent review (strong, peer-reviewed):** limited independent research exists and it reports issues with learner persistence, motivation and efficacy. — [Loewen et al. 2019, "Mobile-assisted language learning: A Duolingo case study", ReCALL](https://www.cambridge.org/core/journals/recall/article/abs/mobileassisted-language-learning-a-duolingo-case-study/A4D7C8F71782A37D258C19F357DDBCBE)
- **Jiang, Rollinson, Plonsky, Gustafson & Pajak (2021), peer-reviewed (strong on instruments, medium on design):** beginner Spanish and French course completers reached Intermediate Low in reading and Novice High in listening, comparable to university students at the end of the 4th semester. Published in *Foreign Language Annals* 54(4), 974–1002. Cross-sectional, Duolingo-affiliated authors, comparison to existing university benchmarks rather than a randomised control. — [NAU record](https://experts.nau.edu/en/publications/evaluating-the-reading-and-listening-outcomes-of-beginning-level-/); [Duolingo whitepaper](https://duolingo-papers.s3.amazonaws.com/reports/Duolingo_whitepaper_language_read_listen_2021.pdf); [Duolingo IR release](https://investors.duolingo.com/news-releases/news-release-details/leading-language-research-journal-publishes-study-showing). A follow-up company report says Unit 7 completers were comparable to 5 university semesters. — [Duolingo blog, effective intermediate learning](https://blog.duolingo.com/effective-intermediate-learning). There is also a later English-course study in CALICO. — [CALICO](https://journal.equinoxpub.com/Calico/article/view/26704)
- **Duolingo speaking study (2021) (medium):** 258 learners who had just finished Unit 5 (end of A2) in Spanish and French, with no prior knowledge and no other study materials, were tested with the Pearson Versant test. 66% of Spanish and 53% of French learners scored A2 or above. Spanish pronunciation came close to B1; French pronunciation was below A2. Run by Duolingo researchers, single snapshot, no control group. — [Duolingo blog, "How well does Duolingo teach speaking skills"](https://blog.duolingo.com/how-well-does-duolingo-teach-speaking-skills)
- **Babbel / Michigan State (Loewen, Isbell & Sporn 2020) (medium–strong):** 85 undergraduates used Babbel for 12 weeks of Spanish. 54 completed (36% attrition). 59% improved at least one ACTFL OPI sublevel in speaking. Among those who studied at least 6 hours, 69% gained; at least 15 hours, 75%. Quasi-experimental, no control group, done in collaboration with Babbel. — [MSU Today](https://msutoday.msu.edu/news/2019/new-study-gives-insight-on-effectiveness-of-language-learning-apps); [MSU CAL](https://cal.msu.edu/news/do-language-learning-apps-really-work/); [Babbel press release](https://www.babbel.com/press/en-us/releases/2019-07-25-How-learning-with-babbel-develops-conversational-skills-in-a-new-language.html); [ScienceDaily](https://www.sciencedaily.com/releases/2020/06/200609095027.htm)
- **Babbel's research hub** lists further studies (Yale, CUNY and others), which are marketing-framed. — [Babbel, "Why Babbel works"](https://uk.babbel.com/why-babbel-works); [Babbel Verified](https://www.babbel.com/magazine/babbel-verified)

### Inferences
- **Design hierarchy Papo can use (inference):**
  1. In-app delayed-recall accuracy as the continuous learning metric.
  2. Periodic in-app CEFR-aligned checkpoint tests, built from a held-out item bank and never used for practice.
  3. Pre/post with an external instrument (a Goethe model test, or a third-party test like Versant/OPI) on a recruited cohort.
  4. Comparison to course or classroom norms.
  5. Ideally a randomised study, such as Papo versus a waitlist, or Papo with versus without a feature, where the outcome is the checkpoint score.
- **Avoid the industry's common flaws (inference):** report attrition (Babbel lost 36%), report medians and distributions, not just means (Krashen's critique), state hours studied, and include learners who dropped out (intention-to-treat) where possible.
- **Speaking must be measured separately (inference):** the only speaking data above uses Versant/OPI, and results were weaker for some subskills (French pronunciation). For German, Papo needs a speaking checkpoint that mirrors the Goethe "Sprechen" module, scored by human raters or a calibrated automatic scorer validated against human raters.
- **Proposed extension to H1 (inference):** split the "learning metric" into
  - (a) leading: 7-day delayed-recall accuracy on spaced items;
  - (b) milestone: checkpoint pass rate per CEFR band (A1/A2/B1), on held-out items, per skill: Lesen, Hören, Schreiben, Sprechen;
  - (c) outcome: self-reported, verified real Goethe results.

### Gaps
- I found no independent RCT of Duolingo or Babbel and no efficacy study of German courses for Arabic speakers.
- I could not machine-read the full Jiang et al. whitepaper PDF, so the exact sample size is not captured here.

## Q4. Measuring outcomes for exam-goal learners (Goethe pass prediction, proficiency estimates)

### Takeaway
The Goethe criteria are explicit: B1 needs at least 60% in each of the 4 modules (Lesen, Hören, Schreiben, Sprechen). Start Deutsch A1 needs at least 60% overall with all sections taken (strong: official). Goethe publishes no pass-rate statistics I could find. Duolingo's own model, a fine-grained in-course score plus a separately validated IRT/CEFR test, is the best template for a proficiency estimate (medium–strong).

### Cited Findings
- **Goethe B1 (strong, official):** pass requires at least 60% in each of the four modules. Modules can be taken on the same day or separately. — [Goethe-Institut, B1 exam results info](https://www.goethe.de/en/spr/prf/pes/pab1.html)
- **Goethe A1 (strong, official):** Start Deutsch 1 passes with at least 60% of the maximum score with all four sections taken. Fit in Deutsch 1 needs at least 30 points (50%). — [Goethe-Institut, A1 exam results info](https://www.goethe.de/en/spr/prf/pes/paa1.html); [Goethe A1 Fit in Deutsch 1](https://www.goethe.de/en/m/spr/prf/pes.html)
- **Pass rates:** none published in the sources found. — [Goethe-Institut exam pages](https://www.goethe.de/en/spr/kup/prf/prf.htm)
- **Duolingo Score (medium):** shown in CEFR-aligned courses, tracks progress in finer increments than CEFR bands, on a 160 scale (the same as the Duolingo English Test). Course content currently tops out around 120 (end of B2). — [Duolingo blog, Duolingo Score](https://blog.duolingo.com/duolingo-score/); [Duolingo blog, what does score mean](https://blog.duolingo.com/what-does-score-mean-on-duolingo/)
- **Validated proficiency estimation (strong):** the Duolingo English Test uses computer-adaptive, item-response-theory (IRT) ability estimation, with CEFR alignment validated by an expert panel (e.g. B1 ≈ 60–95). — [Settles et al., TACL 2020](https://aclweb.org/anthology/2020.tacl-1.17.pdf); [DET blog, CEFR alignment](https://blog.englishtest.duolingo.com/duolingo-test-aligned-with-cefr/); [CIOL-validated alignment PDF](https://www.ciol.org.uk/sites/default/files/DET-CEFR-Alignment-CIOL-Validated.pdf)

### Inferences
- **Papo pass-prediction model (inference):**
  1. Build per-module ability estimates (IRT or Elo-style) from a held-out checkpoint item bank modelled on the Goethe formats.
  2. Predict P(≥60%) per module.
  3. Because B1 needs *every* module ≥60%, predicted pass ≈ the product (or a correlated joint estimate) of the per-module probabilities, so the weakest module, often Schreiben or Sprechen, drives the prediction. Show learners "your weakest module" rather than one blended score.
- **Calibration loop (inference):** after each real exam, ask learners for their official module scores (optionally verified by certificate upload, with consent). Compare predicted against actual using a calibration plot and Brier score per CEFR level. Publish "Papo-ready learners passed X%" only when n is large enough and include the confidence interval. The predictor stays unvalidated until then.
- **Exam-goal north-star variant (inference):** for learners who set a Goethe goal, the outcome metric is "on track to exam date". The predicted pass probability on the exam date should be ≥ a threshold, given their current trajectory. This should sit alongside CURR, not replace it.
- **Selection bias warning (inference):** learners who report results will skew towards those who passed. Track the response rate and treat outcome claims as medium evidence.

### Gaps
- Official Goethe pass rates by level and country (Egypt, Gulf) are not published in the sources found.
- No published validation exists for any app's predicted versus actual Goethe outcomes.

## Q5. Event taxonomy, analytics design and privacy-friendly analytics

### Takeaway
Use one consistent object-action naming convention, a single owned tracking plan that is versioned and validated in CI, and the same properties for the same object across actions (medium: vendor docs). For privacy: EU-hosted or self-hosted analytics, opaque app-generated IDs (no emails or phone numbers in events), IP capture disabled, data minimisation and a deletion path (medium: vendor docs, legal points need counsel).

### Cited Findings
- **Object-action framework (medium):** pick the object first, then the actions, and collect the same properties for an object regardless of action. — [Segment Academy, naming conventions](https://segment.com/academy/collecting-data/naming-conventions-for-clean-data/)
- **Casing (medium):** Title Case events ("Song Played") and snake_case properties. Inconsistent casing creates duplicate events. — [Amplitude blog, analytics tracking practices](https://amplitude.com/blog/analytics-tracking-practices). Consistency matters more than the particular style. — [mParticle, naming your events](https://support.mparticle.com/hc/en-us/articles/11368278790669-Naming-Your-Events)
- **Governance (medium):** the product team owns the tracking plan, tracking ships with every release, and tracking code is treated like code with CI checks. Spreadsheets go stale. — [Amplitude data planning playbook](https://amplitude.com/docs/data/data-planning-playbook); [Amplitude office hours](https://amplitude.com/community/tracking-plan-thora-gudfinnsdottir)
- **Scaling (medium, third-party):** use {category}_{object}_{action} and a controlled set of canonical entities beyond about 30 events. — [Trackingplan blog](https://trackingplan.com/blog/event-taxonomy)
- **Privacy (medium):** the PostHog EU cloud is hosted in Frankfurt. Self-hosting makes you both controller and processor. Personal data should be anonymised if it is stored outside the EU. Product analytics does not require PII, and transformations can anonymise data before storage. — [PostHog GDPR docs](https://posthog.com/docs/privacy/gdpr-compliance.md); [PostHog Cloud EU](https://posthog.com/blog/posthog-cloud-eu)
- **Persistent IDs are personal data (medium):** in cookieless mode PostHog says you cannot call identify(), because a distinct ID would be personal data under GDPR. — [PostHog cookieless tracking](https://posthog.com/docs/product-analytics/cookieless-tracking)

### Inferences
- **Draft Papo event taxonomy (inference), object_action in snake_case:**
  - `lesson_started` / `lesson_completed`, with props: lesson_id, unit_id, cefr_level, skill, duration_s, items_total, items_correct, hearts_lost
  - `item_answered`, with props: item_id, skill, exercise_type, correct, latency_ms, is_review, srs_interval_days. This feeds HLR-style recall modelling.
  - `review_session_completed`
  - `checkpoint_test_completed`, with props: cefr_band, module (lesen/hoeren/schreiben/sprechen), score_pct, predicted_pass_prob
  - `speaking_attempt_scored`
  - `streak_extended` / `streak_frozen` / `streak_lost`
  - `notification_sent` / `notification_opened` / `notification_disabled`
  - `exam_goal_set` (exam_type, target_date) / `exam_result_reported` (module scores, verified bool)
  - `paywall_viewed` / `subscription_started` (server-side, from the backend source of truth)
  - `experiment_exposed` (experiment_id, variant), logged at first exposure. This is needed for SRM checks.
- **User-state table (inference):** compute daily states (new/current/reactivated/resurrected/at-risk/dormant) server-side from `lesson_completed` or `review_session_completed`, not from app opens, so CURR measures learning activity.
- **Privacy defaults (inference):**
  - Opaque random user_id; no name, email or phone number in analytics.
  - Gender and age stored only in coarse buckets, if at all.
  - IP capture off.
  - EU or self-hosted storage.
  - Raw events retained for a defined period (e.g. 13 months); aggregates kept longer.
  - Deletion request propagates to analytics.
  - Speaking audio is not sent to analytics; only scores are. Audio storage needs separate explicit consent.

### Gaps
- PostHog mobile SDK defaults (ID persistence, consent) were not verified.
- Egyptian and Gulf data-protection specifics (e.g. Egypt Law 151/2020) were not researched in this pass. Legal review is needed.

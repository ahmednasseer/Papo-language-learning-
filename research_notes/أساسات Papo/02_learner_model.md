# Unified learner model ("learner brain") for Papo: knowledge tracing, memory models and architecture

Evidence tags: **[strong]** = peer-reviewed or large open benchmark, numbers checked against the primary source in this session. **[medium]** = primary industry source (blog or press) without published metrics, or a peer-reviewed claim known only from abstract or search snippet. **[inference]** = my reasoning from the cited findings.

Corrections to existing Papo rules are marked **CORRECTION** (R1, R2, R3, Q1, Q3 and Q5 in `papo-brain/rules/4-question-bank` and `papo-brain/rules/5-review`, and `research_notes/علم التعلم لعقل Papo/memory_science.md`).

---

## 1. How the model families compare (BKT, PFA, DKT/SAKT/AKT, IRT/Elo, HLR, Birdbrain, FSRS/DSR, SM-2)

### Takeaway
The model families split into two jobs, and Papo needs both:
- **Memory models** (FSRS/DSR, HLR, SM-2) answer "when will this item be forgotten?"
- **Performance models** (IRT/Elo, PFA/logistic regression, BKT, DKT) answer "will this learner get this exercise right now?"

With zero data, the best-evidenced choices are FSRS-style DSR state per knowledge component for memory, and an Elo/IRT-style logistic model for performance. Deep KT only pays off at large scale. BKT lags. HLR's well-known "45%" win was over weak baselines, and HLR is now clearly behind FSRS on the open benchmark.

### Cited Findings

**HLR (Settles & Meeder 2016), checked against the PDF**
- **[strong]** The model is p = 2^(−Δ/h), with h fitted from interaction counters (times seen, correct, incorrect) plus sparse lexeme-tag indicators (about 20k tags; 3,000–5,000 per course). It was trained on 12.9M student-word traces from two weeks of logs. — [Settles & Meeder 2016, ACL](https://aclanthology.org/P16-1174.pdf)
- **[strong] CORRECTION to R1 and memory_science.md:**
  - The "45%+" is a reduction in **MAE** (calibration) against Leitner, Pimsleur and logistic regression. It is not a general win.
  - On **AUC** (ranking), Leitner scored slightly higher than HLR (0.542 vs 0.538). All methods sat near 0.51–0.54, because recall averaged 0.859 and the task is noisy.
  - The live result was **+12% daily engagement** (users returning next day), not a measured learning gain.
  - Source for all three points: [Settles & Meeder 2016](https://aclanthology.org/P16-1174.pdf)
- **[strong]** Lexeme-tag features overfit in production: learners complained that some words "decayed rapidly regardless of practice."
  - A 3.3M-student A/B test found HLR *without* lexeme features (HLR −lex) better on all three retention metrics. Dropping those features also solved cold start for new courses.
  - The authors suggest dense tag components (part of speech, tense, gender, case), corpus frequency and word length instead of per-word IDs.
  - Source: [Settles & Meeder 2016](https://aclanthology.org/P16-1174.pdf)

**FSRS / DSR vs HLR and others (open-spaced-repetition srs-benchmark)**
- **[strong]** The benchmark covers about 10k Anki collections and about 350M evaluation reviews (excluding same-day reviews). Log loss and RMSE(bins) measure calibration; AUC measures discrimination. Results without same-day reviews:

| Model | Log loss | RMSE (bins) | AUC |
|---|---|---|---|
| FSRS-6 | 0.346 | 0.065 | 0.703 |
| FSRS-7 (optimized) | 0.340 | 0.063 | 0.717 |
| FSRS-7 (default params) | 0.362 | 0.091 | 0.703 |
| GRU | 0.333 | 0.055 | 0.732 |
| LSTM | 0.333 | 0.054 | 0.733 |
| DASH | 0.368 | 0.084 | 0.631 |
| ACT-R | 0.403 | 0.107 | 0.523 |
| HLR | 0.469 | 0.128 | 0.637 |
| Ebisu v2 | 0.499 | 0.163 | 0.605 |

  - The best entry is RWKV, a sequence model pretrained across users, with log loss 0.277. SM-2 was not in the fetched table. memory_science.md notes it needs added formulas to produce probabilities.
  - Source: [srs-benchmark](https://github.com/open-spaced-repetition/srs-benchmark)
- **[strong]** FSRS-7 with **default parameters** (no per-user fitting) still beats HLR clearly (log loss 0.362 vs 0.469). This is the key cold-start fact: a sensible prior DSR model beats a trained HLR. — [srs-benchmark](https://github.com/open-spaced-repetition/srs-benchmark)
- **[medium]** The Anki manual says:
  - Fewer than "a few hundred" reviews is a common reason FSRS performs poorly when parameters are optimized.
  - Monthly re-optimization is enough.
  - The default desired retention of 0.9 is "a good balance"; keep it below 0.97.
  - Source: [Anki manual, deck options](https://docs.ankiweb.net/deck-options.html)

**Deep KT vs logistic regression vs BKT**
- **[strong]** Gervet et al. (JEDM 2020) compared models on 9 datasets:
  - Logistic regression with the right features (the PFA/IRT family, "best-LR") leads on moderate-size datasets and on datasets with very many interactions per student.
  - DKT leads only on large datasets or where precise timing matters.
  - BKT and other Markov models lag.
  - Calibration matters for downstream use.
  - Source: [Gervet et al. 2020](https://jedm.educationaldatamining.org/index.php/JEDM/article/view/451)
- **[strong]** Khajah, Lindsey & Mozer (2016): BKT extended with forgetting/recency, ability variation and skill similarity becomes indistinguishable from DKT. DKT's gains "do not come from the discovery of novel representations." — [arXiv 1604.02416](https://arxiv.org/abs/1604.02416)
- **[medium]** pyKT (NeurIPS 2022 datasets track) standardizes 10 deep KT models on 7 datasets:
  - Attention models, especially AKT, tend to win. Example AUC on ASSIST2009: AKT about 0.785, DKT+ about 0.755, SAKT about 0.725.
  - Top models are typically within about 0.02 AUC of each other.
  - One replication found SAKT *below* DKT on all its datasets, contradicting the original SAKT paper.
  - Sources: [pyKT](https://arxiv.org/abs/2206.11460); [Empirical evaluation of DLKT](https://arxiv.org/pdf/2112.15072); [simpleKT](https://arxiv.org/pdf/2302.06881)

**Elo / IRT**
- **[strong]** Pelánek (2016, *Computers & Education*):
  - Elo treats each answer as a "match" between student and item, estimating student skill and item difficulty on the fly.
  - It is simple, robust and suitable for adaptive systems, and is shown on geography-facts practice.
  - Sources: [Pelánek 2016 PDF](https://www.fi.muni.cz/~xpelanek/publications/CAE-elo.pdf); [Pelánek et al. 2017, UMUAI](https://www.fi.muni.cz/~xpelanek/publications/umuai-adaptive-practice.pdf)
- **[medium]** Bolsinova et al. (2025) show Elo ratings are generally not unbiased.
  - Under adaptive item selection, rating variance grows artificially over time.
  - Their fix is two parallel rating chains.
  - So Elo is fine for selecting exercises, but weak as a reported "level" without correction.
  - Source: [Keeping Elo alive, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC12784335/)

**Duolingo Birdbrain**
- **[medium]** Birdbrain v1 (about 2020):
  - It was an IRT-inspired logistic regression: P(correct) = f(learner ability − exercise difficulty).
  - Exercise difficulty is the sum of feature difficulties (exercise type, vocabulary words, and so on).
  - It is updated by stochastic gradient descent, which is "a generalization of Elo."
  - Sources: [IEEE Spectrum](https://spectrum.ieee.org/duolingo); [Duolingo blog](https://blog.duolingo.com/learning-how-to-help-you-learn-introducing-birdbrain)
- **[medium]** Birdbrain v2:
  - It is an LSTM that compresses a learner's history into a 40-dimensional ability vector (for example strong on past tense, weak on future).
  - It updates within minutes, streaming during lessons, because about 20% of started lessons are never finished.
  - It ran in "shadow mode" before launch. A/B tests improved engagement and learning (speed of advancing), but no effect sizes were published.
  - Source: [IEEE Spectrum](https://spectrum.ieee.org/duolingo)

### Inferences
- **[inference]** Summary comparison for Papo:

| Model | Accuracy evidence | Data need | Cold start | Interpretability | Compute |
|---|---|---|---|---|---|
| SM-2 | Weakest; not probabilistic | None | Trivial | High | Trivial |
| HLR | Beats Leitner on MAE only; far behind FSRS | ~10M traces in the paper | Poor with lexeme features | Medium | Low |
| FSRS/DSR | Best interpretable memory model; defaults already good | Per-user fit after a few hundred reviews | Good with defaults | High (D/S/R) | Low |
| Elo/IRT | Strong, simple performance predictor | Learns online from the first answer | Good with feature priors | High | Trivial |
| PFA/best-LR | Leads on moderate-size data | Thousands of learners | Medium | High | Low |
| BKT | Lags | Per-KC fit | Poor | High | Low |
| DKT/SAKT/AKT, Birdbrain v2 | Best only at large scale; marginal gains | Very large | Poor | Low | High (GPU, streaming) |

- **[inference]** Neither HLR nor FSRS is a full learner model. FSRS models memory of a reviewed item and ignores transfer between related items. Elo/IRT models current performance and ignores time decay. Duolingo itself runs separate memory (HLR-era strength meters) and performance (Birdbrain) components, and I found no public note on how they are reconciled.

### Gaps
- I found no head-to-head learning-outcome RCT for FSRS vs HLR vs Elo-driven selection. All the comparisons above are of prediction accuracy.
- I could not retrieve SM-2's row from the current srs-benchmark README.
- I found no published Birdbrain accuracy (AUC) or A/B effect sizes.
- I did not fetch the PFA original (Pavlik, Cen & Koedinger 2009) in this session. PFA claims rest on Gervet's best-LR framing.

---

## 2. Skill granularity for language: lexemes, word forms, grammar concepts, four skills; KC models, Q-matrices, prerequisites

### Takeaway
Track knowledge at the **lexeme + grammar-feature** level, not as whole word forms or coarse "skills." Each exercise is tagged with several knowledge components (KCs), forming a Q-matrix. Difficulty and transfer come from **shared dense features**, not per-word IDs. Listening, speaking, reading and writing are modality dimensions on top of KCs, not separate KCs.

### Cited Findings
- **[strong]** Duolingo's tag format encodes lexeme, part of speech and morphology, for example `être.V.GER`. Each exercise is indexed by the tags of every word it contains, and the lexeme tag is the memory unit HLR schedules. — [Settles & Meeder 2016](https://aclanthology.org/P16-1174.pdf)
- **[strong]** Sparse per-word IDs overfit. The authors recommend decomposing tags into components (part of speech, tense, gender, case) plus frequency and length. — [Settles & Meeder 2016](https://aclanthology.org/P16-1174.pdf)
- **[strong]** SLAM 2018 (Duolingo shared task):
  - Data: more than 7M words from more than 6k learners of English, Spanish and French; token-level error prediction; 15 teams.
  - Best systems beat the logistic-regression baseline by about 12%. Top AUCs were about 0.86 (English), 0.84 (Spanish), 0.86 (French).
  - Winners used sequence models (RNNs) and/or GBDTs. A multitask model across languages helped further.
  - "Choice of learning algorithm appears to be more important than clever feature engineering" for this data. The authors caveat that data was beginners only, one L1 and 30 days.
  - In singsound's ablation, the token-context encoder mattered most and the grammatical-information encoder least.
  - One team improved predictions by ignoring each user's first day of data (learners still getting used to the app).
  - Source: [Settles et al. 2018, BEA](https://aclanthology.org/W18-0506.pdf); [shared task page](https://sharedtask.duolingo.com/2018.html)
- **[medium]** Birdbrain sums the difficulty of an exercise's component features (type plus words): a linear Q-matrix-style decomposition. — [IEEE Spectrum](https://spectrum.ieee.org/duolingo)
- **[strong]** ALEKS (Knowledge Space Theory) organizes about 500 topics into prerequisite-consistent "knowledge states."
  - The "outer fringe" is what the learner is ready to learn next; the "inner fringe" is what was most recently mastered.
  - Placement asks at most about 30 adaptive questions, and newer versions use a neural net to estimate per-topic probabilities.
  - Sources: [ALEKS KST overview (McGraw Hill)](https://www.mheducation.com/content/dam/mhe/research/prek-12/essa-tier-4/aleks-practical-perspective-knowledge-space-theory.pdf); [Matayoshi et al. 2019, IJAIED](https://link.springer.com/doi/10.1007/s40593-019-00176-0); [Doignon & Falmagne, arXiv 1511.06757](https://arxiv.org/pdf/1511.06757)
- **[strong]** Khajah et al. show that modeling inter-skill similarity is one of the extensions that closes the BKT–DKT gap. Shared structure between KCs carries real predictive signal. — [arXiv 1604.02416](https://arxiv.org/abs/1604.02416)

### Inferences
- **[inference]** Proposed KC layers for Papo (extends Q1 "item tagging"):
  - **L1 lexeme**: `Hund.N.M`. Holds memory state (DSR).
  - **L2 form-feature**: for example `N.M.ACC`, `V.SEP` (separable verb), `ART.GENDER(Hund)`, `PLURAL.CLASS(-e)`, `CASE.GOV(warten auf+AKK)`.
  - **L3 grammar concept**: for example "Akkusativ nach Präpositionen" or "V2 word order". These are nodes in a prerequisite graph aligned to CEFR units.
  - **L4 modality** (receptive vs productive × listening, reading, speaking, writing), stored as a separate stability per (KC × modality) for L1 lexemes only. This is because recognition and recall diverge (see Q2, receptive/productive ratio).
- **[inference]** Each exercise carries a Q-matrix row listing every L1, L2 and L3 KC it touches, with a flag for which KC is the **target**. Only the target KC(s) get a full memory update. Incidental KCs get a weaker "exposure" update, which avoids blaming every word in a sentence for one error. This matches Duolingo indexing exercises by all lexemes and Birdbrain's additive features.
- **[inference]** For Arabic L1, add per-feature priors to difficulty: no gender match with Arabic for der/die/das, no case system analogue for Dativ/Akkusativ, rare cognates, separable verbs, V2/verb-final order. These are feature priors in the Elo/IRT layer, not per-word IDs, which avoids HLR's overfitting failure.
- **[inference]** The prerequisite graph should be hand-authored (curriculum team, CEFR order) and used ALEKS-style for "ready to learn" (outer fringe) gating. It should not be learned from data until there are many learners.

### Gaps
- I found no published Q-matrix or KC model specifically for German grammar for Arabic speakers.
- SLAM data excludes German and Arabic L1. Transfer of its findings is inference.

---

## 3. How Duolingo, Khan Academy, ALEKS, Anki, Memrise and Busuu architect a shared learner model

### Takeaway
No vendor publishes a single unified model in full. Duolingo is the best documented, and its learner brain is two cooperating models: a memory model (HLR strength meters and practice word ranking) and a performance model (Birdbrain, feeding the session generator). ALEKS uses one knowledge-state model for both placement and learning paths. Khan Academy uses rule-based mastery levels. Anki/FSRS is memory-only.

### Cited Findings
- **[strong]** Duolingo (2016): one student model served the skill-tree strength meters, the ranking of target words in practice sessions, and practice exercise selection (exercises indexed by due lexeme tags). — [Settles & Meeder 2016](https://aclanthology.org/P16-1174.pdf)
- **[medium]** Duolingo (2020+): Birdbrain's predictions feed the session generator, which builds lessons at the right difficulty.
  - The shadow-mode-then-A/B rollout and the minute-level streaming updates are described in the source.
  - Scale is about 1B exercises a day.
  - Sources: [IEEE Spectrum](https://spectrum.ieee.org/duolingo); [Duolingo blog](https://blog.duolingo.com/learning-how-to-help-you-learn-introducing-birdbrain); [Duolingo experts + AI](https://blog.duolingo.com/how-duolingo-experts-work-with-ai)
- **[medium]** Khan Academy uses rule-based mastery levels:
  - Attempted (<70% correct), Familiar (70–99%), Proficient (100% on an exercise).
  - Mastered requires correct answers again on mixed-skill assessments (unit tests, course challenges).
  - "Skills to proficient" is its outcome metric. The engineering blog has older posts on machine learning and Bayesian networks for mastery; I did not read their content.
  - Sources: [Khan support: mastery levels](https://support.khanacademy.org/hc/tr/articles/5548760867853); [Khan blog: skills to proficient](https://blog.khanacademy.org/?p=13201); [Khan blog: ML to assess mastery](https://blog.khanacademy.org/?p=249)
- **[strong]** ALEKS uses one knowledge state per student (a set of mastered topics consistent with the prerequisite structure). Placement and the learning path ("ready to learn" outer fringe) both read it. — [ALEKS KST](https://www.mheducation.com/content/dam/mhe/research/prek-12/essa-tier-4/aleks-practical-perspective-knowledge-space-theory.pdf); [EDM 2022 industry](https://educationaldatamining.org/EDM2022/proceedings/2022.EDM-industry-track.109/index.html)
- **[strong]** Anki/FSRS keeps per-card D, S and R. R drives review ordering (ascending retrievability) and the workload simulator. Desired retention is the one user-facing knob. — [Anki manual](https://docs.ankiweb.net/deck-options.html); [srs-benchmark](https://github.com/open-spaced-repetition/srs-benchmark)

### Inferences
- **[inference]** A single store with several "views" fits Papo's goal of one brain read by all features. The store holds the per-learner, per-KC state:
  - memory: D, S, last review, per modality;
  - performance: learner ability θ (global plus per-grammar-concept offsets), item difficulty b (from features);
  - mastery: flags from Q5.

  Each feature reads only what it needs:
  - **Review scheduler**: R = f(S, elapsed time) and due KCs.
  - **Exercise selector**: P(correct) from Elo/IRT for candidate items, targeting a band (Q3), and restricted to the prerequisite outer fringe.
  - **Level / readiness**: aggregate mastery over CEFR-unit KCs, with a calibrated mock test (Q6). It should not use raw Elo, because of Bolsinova's bias finding.
  - **AI tutor**: a read-only digest of the weakest KCs (low R, high D, recent lapses) and their error types.
  - **Notifications**: number of KCs whose R is below target, so the message is "5 words fading" grounded in real state.
- **[inference]** Memrise and Busuu: I found no public papers or engineering posts describing their learner models in this session. Treat any claim about them as unverified.

### Gaps
- I found no public Memrise or Busuu technical sources.
- I did not see how Duolingo reconciles HLR memory with Birdbrain ability (one model or two, and which wins on conflict).

---

## 4. Recommended architecture for a zero-data startup, when to switch, and what to log from day 1

### Takeaway
Start with:
- **FSRS-style DSR memory per (learner, KC, modality)** with published default parameters;
- an **Elo/IRT-style logistic performance model** with difficulty priors from item features;
- a **hand-authored prerequisite graph**.

Log every attempt as an immutable event rich enough to replay later. Move up a tier only when shadow-mode metrics show a gain, as Duolingo did.

### Cited Findings
- **[strong]** FSRS default parameters already beat HLR on about 350M reviews. Per-user optimization adds a moderate further gain (log loss 0.362 → 0.340 for FSRS-7). — [srs-benchmark](https://github.com/open-spaced-repetition/srs-benchmark)
- **[medium]** Per-user FSRS optimization is unreliable below "a few hundred" reviews; monthly optimization is enough. — [Anki manual](https://docs.ankiweb.net/deck-options.html)
- **[strong]** Logistic models with good features beat deep KT on moderate data. Deep KT wins only at large scale or with timing-heavy signal. — [Gervet et al. 2020](https://jedm.educationaldatamining.org/index.php/JEDM/article/view/451)
- **[strong]** Elo learns item difficulty and student skill online from the first answers. — [Pelánek 2016](https://www.fi.muni.cz/~xpelanek/publications/CAE-elo.pdf)
- **[medium]** Duolingo logged Birdbrain predictions in shadow mode before using them, then A/B-tested engagement and learning. — [IEEE Spectrum](https://spectrum.ieee.org/duolingo)
- **[strong]** Feature-rich token-level data (format, time, history, token context) let SLAM teams reach AUC of about 0.86. Data from the first day of use was noisy. — [Settles et al. 2018](https://aclanthology.org/W18-0506.pdf)
- **[strong]** Pooled-data sequence models (RWKV trained across users) top the memory benchmark. This shows that cross-user pooled event logs are the asset that enables later gains. — [srs-benchmark](https://github.com/open-spaced-repetition/srs-benchmark)
- **[medium]** The EdNet dataset (Santa, 131M interactions from 784k students) logs actions in hierarchical levels KT1–KT4: question answers, then learning activities, through to the full action log including lecture consumption and purchases. It is a template for multi-level logging. — [EdNet, arXiv 1912.03072](https://arxiv.org/abs/1912.03072); [GitHub](https://github.com/riiid/ednet)

### Inferences

**Phase plan [inference]**

| Phase | Data | Memory | Performance / selection | Level |
|---|---|---|---|---|
| 0 | 0 learners | FSRS default params per KC × modality; target R = 0.90 | Elo with feature-based difficulty priors, K-factor decaying with attempt count | Rules from Q5/Q6 |
| 1 | ~1k+ learners, ~100k+ attempts | Fit global FSRS params on Papo data; per-user fit once a learner has a few hundred reviews | Fit IRT/PFA-style logistic regression offline on logs; Elo stays online | Calibrate item difficulty for mock tests |
| 2 | 100k+ learners, tens of millions of attempts | Test a pooled sequence model (GRU/RWKV) in shadow mode | Test a DKT/AKT-style model in shadow mode | — |

Switch only if the new model beats the current one on held-out log loss **and** an A/B test on retention or learning.

**Corrections and extensions to existing rules [inference]**
- **R1 (CORRECTION):** Replace "HLR/FSRS" with **FSRS-style DSR as the primary memory model**. Cite the srs-benchmark (HLR log loss 0.469 vs FSRS 0.34–0.36). Restate the 45% claim as an MAE reduction vs Leitner, with ranking AUC no better than Leitner, and the live gain as +12% next-day engagement.
- **R2 (CORRECTION):** The fixed ladder (1 → 3 → 7 → 16 → 35 → 90) is unnecessary once FSRS defaults exist. Defaults are a calibrated cold start, so use R2 only as a sanity cap and fallback when the model state is missing or corrupt. Keep it 🔵.
- **R3 (extension):** On a lapse, reduce S per FSRS's post-lapse stability formula rather than resetting to 1 day, consistent with memory_science.md's "reduced but not zeroed." Keep the same-session re-test.
- **Q1 (extension):** The tagging scheme becomes the Q-matrix: target KC(s) plus incidental KCs, built from feature components, never per-word difficulty IDs alone (HLR's overfitting lesson).
- **Q3:** The 75–90% P(correct) band should read from the Elo/IRT layer, not the memory layer. FSRS R is only valid for review of already-learned KCs.
- **Q5:** "Recall probability ≥ 90%" should read from FSRS R at a *future* horizon (for example R at +7 days ≥ 0.9, which effectively requires S above a threshold). Otherwise a just-reviewed item trivially shows R ≈ 1.

**Day-1 event log [inference, informed by HLR, SLAM and EdNet]**

Store one append-only `attempt` event per answer, server-side:
- **Identity:** `event_id`, `learner_id`, `session_id`, client `ts` and server `ts`, timezone.
- **Item:** `item_id`, `item_version`, exercise `format` (MCQ, tap, typed, speech, listen), `direction` (ar→de or de→ar), `modality`.
- **KC tags:** full Q-matrix row (target KCs and incidental KCs).
- **Response:** the learner's raw answer (text, or ASR transcript plus confidence), `correct` (binary) plus a graded score, error type (gender, case, spelling, word order, wrong lexeme), latency in ms, hints used, retries, skipped or abandoned.
- **Context:** whether it was a review or new item, the scheduler's reason for selecting it.
- **Model snapshot:** predicted P(correct) and predicted R **at serve time**. This enables shadow evaluation and calibration later, as Duolingo did.
- **Gender:** if the app is gender-separated, record only the cohort needed for policy. Gender is not a model feature.

Also log:
- non-attempt events (lesson start, finish and abandon; tutor turns; notification sent and opened; settings changes) in EdNet KT4 style;
- the item catalog with versions;
- the KC and prerequisite graph with versions.

Without serve-time predictions and item versions, later model comparisons are not possible.

- **[inference]** Compute is trivial in phases 0–1: FSRS and Elo updates are O(1) per answer and can run inside the Laravel request path. Offline fitting is a nightly or weekly batch job. Deep models (phase 2) need streaming infrastructure like Birdbrain v2, so defer them.

### Gaps
- I found no published threshold for when deep KT starts to beat logistic regression in learner counts. Gervet gives only qualitative "moderate vs large."
- I found no evidence on FSRS for productive language skills (speaking or writing) as opposed to flashcard recall. Using DSR per modality is inference.

---

## 5. Open benchmarks and what they show

### Takeaway
On the open benchmarks:
- For memory (srs-benchmark), DSR models (FSRS) are the best interpretable option, sequence models trained on pooled data are best overall, and HLR is weak.
- For KT (pyKT, EdNet, ASSIST), attention models edge out the rest by small margins that replications sometimes reverse.
- For language error prediction (SLAM), sequence models and tree ensembles beat logistic regression by about 12%.

### Cited Findings
- **[strong]** **srs-benchmark:** about 10k collections, about 350M reviews; FSRS-6 log loss 0.346, HLR 0.469, LSTM 0.333, RWKV 0.277. — [GitHub](https://github.com/open-spaced-repetition/srs-benchmark)
- **[medium]** Secondary summaries say FSRS beats SM-2 on log loss in about 97–99% of collections. I could not verify this against the repo. — [Expertium benchmark](https://expertium.github.io/Benchmark.html)
- **[medium]** SuperMemo disputes log loss and AUC as metrics for schedulers. This is a vendor source with a commercial interest. — [SuperMemo blog](https://supermemo.com/en/blog/supermemo-is-better-than-fsrs-by-far)
- **[strong]** **SLAM 2018:**
  - Data: more than 7M tokens, more than 6k learners.
  - The best system (SanaLabs, RNN plus GBDT) reached AUC of about 0.861 (English), 0.838 (Spanish), 0.857 (French); stacking reached about 0.867.
  - The oracle upper bound was above 0.99, suggesting much headroom.
  - The dataset is public at doi:10.7910/DVN/8SWHNO.
  - Source: [Settles et al. 2018](https://aclanthology.org/W18-0506.pdf)
- **[medium]** **pyKT:** AKT tends to lead; differences are small (≈0.02 AUC); SAKT vs DKT ordering is not robust. — [pyKT](https://arxiv.org/abs/2206.11460); [arXiv 2112.15072](https://arxiv.org/pdf/2112.15072)
- **[medium]** **EdNet:** 131M interactions from 784k students; hierarchical KT1–KT4; CC BY-NC 4.0, research only; timestamps shifted. — [arXiv 1912.03072](https://arxiv.org/abs/1912.03072); [GitHub](https://github.com/riiid/ednet)
- **[strong]** **Gervet et al.** found no universal winner across 9 KT datasets: dataset size and timing information decide. — [JEDM 2020](https://jedm.educationaldatamining.org/index.php/JEDM/article/view/451)

### Inferences
- **[inference]** Papo can use srs-benchmark's open FSRS code and default parameters immediately (MIT-licensed implementations exist in several languages). It can later use SLAM data (Duolingo, public) to pre-test error-prediction features, but not German or Arabic specifics. EdNet's non-commercial license rules it out for production training.
- **[inference]** Benchmarks measure prediction, not learning. Each model switch at Papo still needs its own A/B test on retention and level progress.

### Gaps
- I found no benchmark with German as the target language or Arabic as L1.
- I did not confirm the license of each FSRS port (fsrs-rs, py-fsrs, ts-fsrs) in this session.

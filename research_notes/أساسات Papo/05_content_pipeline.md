# Content production and quality assurance for language-learning apps (human + AI), for Papo (German for Arabic speakers)

Evidence labels: **[strong]** = primary source or peer-reviewed with data; **[medium]** = primary company blog with no metrics, or credible secondary reporting; **[inference]** = my reasoning from the cited findings, not stated by any source.

## 1. How Duolingo, Babbel, Busuu and Memrise produce content

### Takeaway
Duolingo moved in steps: humans wrote the content and algorithms built the exercises (2022), then experts curated LLM output from template prompts (2023), then a generate, AI-evaluate, select pipeline produced 148 courses in about a year (2025). This came with public quality complaints and at least one reported coverage failure. Babbel publicly stays fully human, with a 150+ person didactics team. For a small team, the defensible model is LLM generation inside strict templates, automated evaluators, and a mandatory human expert sign-off.

### Cited Findings
- **Duolingo 2022 workflow [medium]:** Four stages. Humans design the curriculum (CEFR alignment, tailoring to the learner's L1, scenarios). Humans write the raw sentences and translations with AI assistance. Algorithms mostly build exercises from that raw content (fill-in-the-blank, word bank, listening discrimination with auto-chosen similar-sounding distractors). AI generates audio and selects exercises (Birdbrain). Humans still write the comprehension questions. The post describes no formal human review step for AI output and gives no metrics. — [Duolingo blog, "How Duolingo experts work with AI", 14 Sep 2022](https://blog.duolingo.com/how-duolingo-experts-work-with-ai)
- **Duolingo 2023 LLM authoring [medium]:** A Learning Designer plans theme, grammar, vocabulary and exercise type. The prompt is a "Mad Lib" template: fixed rules per exercise type (e.g., two answer options, fewer than 75 characters) plus variable slots (target word, CEFR level, grammar focus). Engineers auto-fill some slots. The model returns about 10 candidates. The designer picks about 3 and edits them for naturalness, learning value and vocabulary, and subject-matter experts "have the final say". The team constantly adjusts prompts and supplies examples of existing content. No quality metrics are given. — [Duolingo blog, "large language model duolingo lessons"](https://blog.duolingo.com/large-language-model-duolingo-lessons)
- **Birdbrain [medium]:** Estimates both exercise difficulty and learner ability and updates both after every answer: a wrong answer lowers the ability estimate and raises the difficulty estimate. — [IEEE Spectrum](https://spectrum.ieee.org/duolingo). Duolingo reports A/B tests showing right-difficulty lessons help learners learn more. — [Duolingo blog, introducing Birdbrain](https://blog.duolingo.com/learning-how-to-help-you-learn-introducing-birdbrain)
- **2025 scale-up [medium, secondary]:** 148 new AI-built courses roughly doubled the catalog. The CEO said the first 100 courses took about 12 years and the new ~150 took about one year. The courses target mostly A1–A2. — [TechCrunch, 30 Apr 2025](https://techcrunch.com/2025/04/30/duolingo-launches-148-courses-created-with-ai-after-sharing-plans-to-replace-contractors-with-ai); [Entrepreneur](https://entrepreneur.com/business-news/duolingo-will-replace-contract-workers-with-ai-ceo-says/490812)
- **2025 pipeline shape [medium, secondary; primary post not reached]:** Three stages: Generation (sentence candidates from pedagogical plans), Evaluation (AI evaluators tag sentences, e.g. "logically coherent", "grammatically correct"), and Selection. Reported lesson learned: AI is better at checking output than at generating it, so the evaluators matter, and human-curated data is still needed to steer the models. — [Neowin](https://www.neowin.net/news/duolingos-ai-content-push-backfires-an-entire-course-loses-key-words/) (summarizing a Duolingo write-up); [ZenML LLMOps database summary](https://www.zenml.io/llmops-database/scaling-ai-powered-language-learning-through-personalization-assessment-and-content-generation)
- **Reported failure [medium, secondary]:** One AI-built French course reportedly never used the French words for "and" or "or". Every sentence can be individually correct while the course still has a curriculum-level coverage hole. — [Neowin](https://www.neowin.net/amp/duolingos-ai-content-push-backfires-an-entire-course-loses-key-words/)
- **Contractors and roles [medium]:** Staff were redirected to generating training data for AI instead of doing quality reviews. Duolingo's statement says it uses generative AI "to create and validate content". — [DeepLearning.AI The Batch](https://www.deeplearning.ai/the-batch/duolingo-turns-to-ai-translation-to-expand-its-most-popular-courses-to-all-28-user-languages). The "AI-first" memo said contractors would be replaced for work AI can do. — [Entrepreneur](https://entrepreneur.com/business-news/duolingo-will-replace-contract-workers-with-ai-ceo-says/490812)
- **User backlash [medium]:** Users complained about inaccurate or lower-quality content after the AI push. — [Fox Business](https://www.foxbusiness.com/lifestyle/duolingo-announces-148-courses-created-generative-artificial-intelligence-launching-soon-platform); [The 74](https://www.the74million.org/article/as-duolingo-turns-to-ai-some-users-say-language-app-has-joined-the-dark-side/)
- **Babbel [medium, self-reported]:** An in-house didactics department of 150+ linguists, teachers, editors, translators, instructional designers and project managers. The editor owns the text and the project manager owns the planning. One unit involved about 4–5 people for review, proofreading and images. Content is tailored to the learner's L1 and voiced by native speakers. Babbel says it does not rely on automated generation. — [Babbel magazine: how language experts create content](https://www.babbel.com/en/magazine/how-babbels-language-experts-create-content-for-diverse-users); [Babbel language experts](https://www.babbel.com/babbel-language-experts); [Babbel NLP research](https://babbel.com/en/magazine/natural-language-processing)
- **Duolingo English Test (high stakes) [strong]:** Items come from AIG item banks (GPT-4 multi-step generation following Attali et al. 2022). Review is multistage: automated checks for linguistic accuracy and social appropriateness first, then human expert copyediting, fact-checking and fairness/bias review. An internal review platform coordinates reviews, tracks reviewer performance and checks inter-rater consistency. — [AIME-Con 2025 paper (Duolingo authors)](https://aclanthology.org/2025.aimecon-main.7.pdf); [Duolingo blog, test creation with ML](https://blog.duolingo.com/test-creation-machine-learning/). The older GPT-3 flow generated a passage, test developers chose the most natural sentence to blank out, and wrong options came from other generated texts on similar topics. — same blog. A responsible-AI case study of the "Item Factory" says human oversight is essential QA. — [AIME-Con 2026](https://aclanthology.org/2026.aimecon-sessions.12/)

### Inferences
- [inference] Papo should copy the 2023 Duolingo pattern (template prompt, N candidates, a human picks and edits, an expert signs off) and the DET pattern (automated checks first, then human review on a platform that logs reviewer agreement). It should not copy the 2025 "AI evaluates AI" pattern without human review, given the coverage failure and the backlash.
- [inference] Add a curriculum-level coverage check: every lemma and grammar point in the CEFR syllabus must appear in at least N items. This catches failures of the "missing 'and'/'or'" kind, which per-item review cannot.
- [inference] For Arabic L1, keep L1-specific didactics human-authored (Babbel's point that a rule which works in your native language may not apply in the target). Examples include the German article/gender system, word order (V2, verb-final), and p/b and f/v contrasts.

### Gaps
- Busuu and Memrise content workflows: I found no primary source in this pass. Memrise's shift to AI conversation and Busuu's community-correction model are not verified here.
- Duolingo's own 2025 engineering post on the 148-course pipeline was not reached. Pipeline details come from secondary summaries.
- Exact numbers of Duolingo contractors cut (the ~10% early-2024 cut widely reported) were not verified with a URL in this pass.

## 2. Research on LLM-generated exercises, distractors and automatic difficulty estimation

### Takeaway
LLMs produce usable but imperfect items, and every study found keeps a human in the loop. Distractors are the weakest part, because LLMs miss real learner misconceptions. Text-only difficulty prediction barely beats a mean baseline, so difficulty has to be calibrated from learner responses, as Q1 already says.

### Cited Findings
- **Vocabulary test distractors [medium]:** ChatGPT-generated multiple-choice distractors for an English vocabulary test cannot yet be used operationally without human moderation. — [Malec, SCITEPRESS 2024](https://scitepress.org/publishedPapers/2024/127624/pdf/index.html)
- **Overgenerate-and-rank [strong]:** A ranking model that predicts which distractors real students would pick improves alignment with human-authored distractors, but humans still prefer human-written ones. — [Scarlatos et al., BEA 2024](https://aclanthology.org/2024.bea-1.19.pdf)
- **Misconceptions [strong]:** LLMs generate valid distractors but are poor at anticipating real students' common errors (math domain). — [Feng et al.](https://arxiv.org/pdf/2404.02124)
- **Evaluation methods survey [strong]:** Automated distractor evaluation falls into comparative, similarity-based and learned methods. Distractors that are too easy fail to assess. Language learning needs different guidelines from math. — [Benedetto et al., BEA 2025 survey](https://preview.aclanthology.org/acl25-workshop-ingestion/2025.bea-1.5.pdf)
- **German explanations [strong]:** Two German teachers judged 93.9% of GPT-4's German grammar-error explanations correct, which leaves about 6% wrong. — [Song et al., GEE, NAACL Findings 2024](https://aclanthology.org/2024.findings-naacl.49.pdf)
- **LLM as grammar checker, German [medium]:** In one study an LLM detected ungrammatical German sentences with only 55% recall, lower than for French or Spanish. — reported in search results for [arXiv 2501.16078](https://export.arxiv.org/pdf/2501.16078) (not opened in full; verify)
- **English MC cloze generation [medium]:** Proposes an automatic quality metric validated against expert judgments. — [CLiC-it 2024](https://aclanthology.org/2024.clicit-1.39.pdf)
- **BEA 2024 shared task, difficulty and response time [strong]:** 667 retired USMLE MCQs; 48 teams enrolled, 17 submitted, 12 papers. Best difficulty RMSE was 0.299 against a DummyRegressor baseline of 0.311, "only a small margin". Response time was more predictable (23.93 vs 31.68). Using LLM answers as features (e.g., whether the LLM answers correctly, robustness under temperature changes or a masked stem) ranked #2. Multi-task learning of difficulty and response time won Track 1. — [Yaneva et al., BEA 2024 overview](https://aclanthology.org/2024.bea-1.39.pdf); [UnibucLLM](https://arxiv.org/pdf/2404.13343)
- **Earlier USMLE work [strong]:** Best RMSE 0.225 vs baseline 0.237 using 113 linguistic features plus embeddings. — cited in [Yaneva et al. 2024](https://aclanthology.org/2024.bea-1.39.pdf)
- **LLM-generated lessons from the student's view [medium]:** A CHI 2026 workshop paper on student evaluation of LLM lessons exists; I did not read it. — [HEAL workshop](https://heal-workshop.github.io/chi2026_papers/Evaluating%20LLM-Generated%20Lessons%20from%20the%20Language%20Learning%20Students%20Perspective.pdf)

### Inferences
- [inference] Use text-based or LLM-based difficulty estimates only as a cold-start prior, for example a CEFR band plus "LLM solved it at T=0 only". Replace the prior with empirical p-values after about 100–200 responses per item. This is consistent with Birdbrain's online updating.
- [inference] Generate distractors from real Arabic-speaker error data where possible, for example wrong article (der/die/das), wrong case ending, Arabic-like word order, or false friends via English. Pure LLM distractors miss misconceptions.
- [inference] Treat about 5–10% residual LLM error as the working assumption for German grammar content (from the 93.9% figure). One human expert pass is therefore mandatory, and an LLM second-checker alone is insufficient (55% recall).

### Gaps
- I found no study giving error rates specifically for LLM-generated German exercises for learners. The BEA difficulty results come from the medical domain and may transfer only partly to language items.
- The Duolingo English Test technical manual's AIG and IRT calibration details were not retrieved.

## 3. Content-as-data: schemas, versioning, localization and tagging

### Takeaway
The standards exist (QTI 3.0 items with LOM-based metadata, plus item-bank lifecycle status), but the apps' internal schemas are not public. Papo should define its own item schema with immutable versioned IDs, lifecycle status, and tags for CEFR, skill, knowledge component (KC) and L1 notes.

### Cited Findings
- **QTI metadata [strong]:** QTI 3.0 metadata extends IEEE LOM, because LOM does not describe assessment resources in enough detail. The current spec version is 3.0.1 (Oct 2024). — [1EdTech QTI 3.0 metadata binding](https://www.imsglobal.org/spec/qti/v3p0/md-bind); [QTI best practices](https://www.imsglobal.org/node/196951)
- **Item banks [medium]:** Item bank metadata tracks which content is retired and which is available for reuse. — [1EdTech webinar, QTI 3 Why and How (Smarter Balanced)](https://www.1edtech.org/sites/default/files/media/docs/2025/WBR_QTI%203%20Why%20and%20How.pdf)
- **Duolingo's structure [medium]:** Raw content (sentences and translations) is kept separate from exercises generated from it, and exercises are selected per learner. Multiple valid translations are stored so that alternative correct answers are accepted. — [Duolingo 2022](https://blog.duolingo.com/how-duolingo-experts-work-with-ai)
- **Prompt slots [medium]:** Language, CEFR level, theme, target word, grammar focus and exercise type are the variable slots, which implies these fields exist on every item. — [Duolingo 2023](https://blog.duolingo.com/large-language-model-duolingo-lessons)
- **DET review platform [strong]:** Review status and reviewer performance are tracked per item. — [AIME-Con 2025](https://aclanthology.org/2025.aimecon-main.7.pdf)

### Inferences (proposed extension of rule Q1, `papo-brain/rules/4-question-bank/Q1-item-tagging.md`)
Current Q1 tags: skill, level, rule or word tested, type (comprehension/production), empirical difficulty, and held-out items reserved for mock exams. Proposed additions [inference]:
- `item_id` (immutable) plus `version`. Any edit to the stem, key or distractors creates a new version and resets difficulty statistics. Typo fixes may keep the statistics but are logged.
- `status`: draft → auto_checked → expert_approved → live → flagged → retired. Only `expert_approved` or `live` items are ever served, mirroring the DET staged review and the bank's "retired" metadata.
- `provenance`: human | llm(model, prompt_template_id, prompt_version) | llm+human_edit, plus reviewer IDs and timestamps.
- `kc_ids`: knowledge components, e.g. `grammar.akkusativ.masc_article`, `lexeme:Haus(n)`. This enables a syllabus coverage report (the "missing and/or" check).
- `cefr` (A1.1…B1) and `goethe_topic` / `skill` (Lesen/Hören/Schreiben/Sprechen/Wortschatz/Grammatik).
- `l1_note_ar`: Arabic-speaker-specific pitfall the item targets (optional), plus `distractor_rationale` per distractor (which misconception each one represents).
- `accepted_answers[]`: multiple valid answers, as Duolingo stores multiple translations.
- `audio_ref` + `audio_source` (native | tts:vendor:voice:version) + `audio_qc_status`.
- `exposure_pool`: practice | mock_exam_holdout (already in Q1) + `exposure_count`.
- `stats`: n_responses, p_value, point_biserial, distractor pick rates, report_count, median response time.
- Localization: Arabic UI strings and explanations live in separate translatable fields keyed by item_id+version and are never baked into the stem. Each translation carries its own review status.

### Gaps
- No public schema from Duolingo, Babbel or Busuu was found. The fields above are design inference.

## 4. Audio: native recordings vs neural TTS for German

### Takeaway
No independent 2025–2026 study compares the major commercial German TTS voices on MOS or pronunciation. Vendor MOS numbers are not comparable across experiments. Papo needs its own blind AB listening test on its own German item text. Duolingo itself uses generated audio and custom character voices; Babbel markets native-speaker voicing.

### Cited Findings
- **Duolingo [medium]:** AI generates audio for exercises, including custom character voices. — [Duolingo 2022](https://blog.duolingo.com/how-duolingo-experts-work-with-ai)
- **Babbel [medium]:** Lessons are voiced by native speakers. — [Babbel magazine](https://www.babbel.com/en/magazine/how-babbels-language-experts-create-content-for-diverse-users)
- **MOS comparability [medium]:** Per ITU-T P.800.2, MOS values from separate experiments are not meaningfully comparable. AB tests have less variance between systems of similar quality. — [Deepgram guide](https://deepgram.com/learn/how-to-evaluate-voice-quality-claims-text-to-speech-providers)
- **Automated metrics vs humans [strong]:** Automated metrics did not indicate final perceived quality in a German-dialect (Swiss German) TTS comparison. — [arXiv 2305.19750](https://arxiv.org/pdf/2305.19750)
- **Human fooling rates [medium]:** A 2025 case study measures how often listeners mistake TTS for human speech. — [arXiv 2508.04179](https://arxiv.org/pdf/2508.04179) (not read in full)
- **Prices and controls [weak/anecdotal blog]:** ElevenLabs is about $300 per 1M characters (standard plan), rated strong for German, with limited phoneme control. Google Cloud TTS is $16–160 per 1M with full SSML `<phoneme>` (IPA). Azure neural is about $16 per 1M with full SSML `<phoneme>` (IPA and X-SAMPA). OpenAI TTS is $15–30 per 1M with no SSML or phoneme control. Kokoro is free self-hosted but weak beyond some languages. — [DEV Community, TTS in 2026](https://dev.to/pocket_linguist/text-to-speech-in-2026-comparing-5-tts-apis-for-language-apps-606) (verify on vendor pricing pages)

### Inferences
- [inference] Hybrid: native recordings for the core A1 sound inventory (vowel length, ü/ö, ich/ach-Laut, final devoicing), for minimal pairs, and for exam-style Hören dialogues. Use neural TTS with phoneme/IPA control (Azure or Google) for the long tail of sentences, with a TTS lexicon for names, numbers and abbreviations.
- [inference] Audio QC gate: ASR round-trip (synthesize, transcribe, compare with the text; any mismatch goes to a human), plus a human spot-check sample per batch. Tag every file with vendor, voice and version so a whole batch can be regenerated when the voice changes.
- [inference] Cost scale: 10,000 items × about 80 characters ≈ 0.8M characters, which is roughly $13–$240 per full regeneration depending on vendor. TTS cost is negligible next to human review cost.

### Gaps
- No peer-reviewed study of German neural TTS pronunciation accuracy for L2 learners was found. No independent German MOS comparison of ElevenLabs, Azure and Google was found.
- Whether learning outcomes differ between native and TTS audio was not found in this pass.

## 5. Quality metrics: item analysis, report-a-problem loops, thresholds

### Takeaway
Classical item analysis gives concrete, widely agreed flags: point-biserial below 0.20 means review, negative means a likely mis-key, and p-values outside about 0.20–0.90 need a look. Combine these with learner "report a problem" counts and the reviewer-agreement tracking used by DET.

### Cited Findings
- **Discrimination floor [strong, institutional guidance]:** Point-biserial (PBS) ideally above 0.20. Items at 0.00–0.20 should be examined. — [Penn State Schreyer Institute](https://www.schreyerinstitute.psu.edu/scanning/UnderstandingExamAnalysisReport)
- **Prometric tiers [strong]:** 0.29–0.20 acceptable but may need review. 0.19–0.10 marginal (review text and distractors). 0.09–0.00 weak (flag for removal or revision). Negative values are unacceptable and must go to SMEs. — [Prometric CTT guidelines](https://prometric.com/test-owners/resources/internal-psychometric-guidelines-for-classical-test-theory)
- **Sample size [strong]:** PBS of .29 or more for about 50 test-takers, or more than .20 for about 100, for items of moderate difficulty. Negative PBS means high scorers did worse on the item. — [University of Minnesota item analysis guide](https://survey.umn.edu/exams/additional-resources/report-options-and-interpretation-guide/item-analysis-report)
- **Difficulty target [medium]:** Aim for p = 0.50–0.70 and flag PBS below 0.20. — [HKU workshop](https://bimhse.med.hku.hk/wp-content/uploads/2026/05/Item_Analysis_Workshop_PDF_BIMHSE.pdf). Maximum discrimination occurs at moderate difficulty. — [Illinois CITL](https://citl.illinois.edu/node/166)
- **Reviewer consistency [strong]:** DET tracks reviewer performance and inter-rater consistency. — [AIME-Con 2025](https://aclanthology.org/2025.aimecon-main.7.pdf)

### Inferences
- [inference] Proposed Papo thresholds:
  - Auto-flag a live item when n ≥ 100 and (PBS < 0.15, PBS < 0, p < 0.20, or p > 0.95 on a non-warm-up item).
  - Flag when one distractor is chosen more often than the key by high scorers.
  - Flag when report rate exceeds 1% of attempts, or after 3 or more reports of "my answer should be accepted".
  - A flagged item leaves the mock-exam pool immediately and stays in practice only after an expert re-check.
- [inference] Release gates per batch: 100% automated checks (schema, length, CEFR vocabulary list, duplicate detection, LLM grammar check), then a 100% expert pass for new items. Track the expert edit/reject rate per prompt template, and retire a template if its reject rate stays high. Duolingo (pick about 3 of 10) implies a high discard rate is normal.
- [inference] Practice adaptivity can tolerate noisier items than the held-out mock exam. Apply the stricter PBS ≥ 0.20 only to the `mock_exam_holdout` pool.

### Gaps
- No public figures on report-a-problem volumes or acceptable error rates at Duolingo or Babbel were found.
- The thresholds above come from classroom and certification CTT guidance. They have not been validated for adaptive app practice, where learners see different item sets and IRT or Elo-style estimates (as in Birdbrain) are more appropriate.

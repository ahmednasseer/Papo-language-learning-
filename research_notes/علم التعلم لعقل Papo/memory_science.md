# Memory and Learning Science for a German-for-Arabic-Speakers App (target B2/C1)

> Verification note for the report writer: the web search quota ran out partway through this task. Findings tagged **[V]** were checked against a live source this session. Findings tagged **[K]** are well-known peer-reviewed papers cited by DOI from prior knowledge. They were not re-fetched, so exact figures marked "approx." should be checked before publishing. No citation here is invented. Where I was unsure of a number, I say so or move it to Gaps.

## 1. Spacing effect and optimal review intervals (Cepeda; expanding vs uniform; SM-2, FSRS, HLR)

### Takeaway
Spacing is one of the two most robust findings in learning science. The best gap between reviews grows with how long you need to remember the item, roughly 20–40% of the retention interval for a 1-week goal and 5–10% for a 1-year goal. Whether intervals expand or stay equal matters much less than spacing at all. Adaptive, per-item, data-fitted schedulers (FSRS, HLR) predict recall better than fixed rules like SM-2.

### Cited Findings
- **[V]** Cepeda, Vul, Rohrer, Wixted & Pashler (2008), *Psychological Science* 19(11):1095–1102. More than 1,350 people learned facts, reviewed them after a gap of up to 3.5 months, and were tested up to 1 year later. At any test delay, performance first rose and then slowly fell as the gap grew, and the best gap grew with the test delay. Measured as a share of the test delay, the best gap shrank from about 20–40% (1-week test) to about 5–10% (1-year test). Too long a gap costs less than too short a gap. — [PubMed 19076480](https://pubmed.ncbi.nlm.nih.gov/19076480/); [PDF](https://www.evullab.org/pdf/CepedaVulRohrerWixtedPashler-PS-2008.pdf)
- **[K]** Cepeda, Pashler, Vul, Wixted & Rohrer (2006), *Psychological Bulletin* 132(3):354–380. A meta-analysis of verbal recall: 839 assessments from 317 experiments in 184 articles. Spaced study beat massed study, and the best gap grew as the retention interval grew. — [doi:10.1037/0033-2909.132.3.354](https://doi.org/10.1037/0033-2909.132.3.354)
- **[K]** Bahrick, Bahrick, Bahrick & Bahrick (1993), *Psychological Science*. This is foreign-language vocabulary over 5 years: 13 or 26 sessions spaced 56 days apart gave better long-term retention than 14- or 28-day spacing, though learning during training was slower. — [doi:10.1111/j.1467-9280.1993.tb00571.x](https://doi.org/10.1111/j.1467-9280.1993.tb00571.x)
- **[V]** Latimier, Peyre & Ramus (2021), *Educational Psychology Review*. A meta-analysis comparing expanding and uniform spacing. To my knowledge it found no reliable advantage for expanding schedules, with a non-significant trend favouring uniform schedules at long delays. The link was found this session but the full text was not read; exact g values are not verified. — [doi:10.1007/s10648-020-09572-8](https://link.springer.com/10.1007/s10648-020-09572-8)
- **[K]** Karpicke & Roediger (2007), *JEP: LMC* 33(4):704–719. Expanding retrieval helped at short delays. At longer delays, equal intervals were as good or better, and the key factor was a delay before the first retrieval. — [doi:10.1037/0278-7393.33.4.704](https://doi.org/10.1037/0278-7393.33.4.704)
- **[K]** Kim & Webb (2022), *Language Learning* 72(1). A meta-analysis of spaced practice in L2 learning: spaced practice beat massed practice for L2 vocabulary and grammar, and longer gaps helped more at longer delays. Exact pooled g not verified. — [doi:10.1111/lang.12479](https://doi.org/10.1111/lang.12479)
- **[K]** Settles & Meeder (2016), "A Trainable Spaced Repetition Model for Language Learning," ACL. The paper introduces half-life regression (HLR), where p(recall) = 2^(−Δ/h) and h is fitted from features such as lexeme and correct/incorrect history. It was trained on about 13 million Duolingo practice traces. HLR cut recall-prediction error by about 45% compared with Leitner, Pimsleur and logistic-regression baselines. In a live Duolingo test it raised daily practice-session retention by about 12%. Both figures are from memory, so verify them. **Correction (2026-11-23, verified against the paper):** the ~45% is a reduction in calibration error (MAE) only; on AUC Leitner was slightly higher (0.542 vs 0.538), and the +12% is next-day engagement, not a measured learning gain. See `research_notes/أساسات Papo/02_learner_model.md`. Data and code are open (github.com/duolingo/halflife-regression). — [doi:10.18653/v1/P16-1174](https://doi.org/10.18653/v1/P16-1174)
- **[K]** Ye, Su & Cao (2022), KDD. This is the MaiMemo stochastic-shortest-path scheduler (DHP memory model), the academic origin of FSRS. — [doi:10.1145/3534678.3539081](https://doi.org/10.1145/3534678.3539081)
- **[V]** The open-spaced-repetition benchmark evaluates schedulers on about 10k Anki collections and about 350M reviews, using log loss as the main metric. SM-2 is the only algorithm there not designed to output probabilities, so the benchmark adds formulas to it. FSRS beats SM-2 on log loss in the large majority of collections. Secondary summaries put this at about 97–99.6%, which I could not verify against the repository. — [Expertium benchmark](https://expertium.github.io/Benchmark.html); [History of FSRS (LessWrong)](https://www.lesswrong.com/posts/G7fpGCi8r7nCKXsQk/the-history-of-fsrs-for-anki)
- **[V] Contested:** SuperMemo argues that log loss and AUC are the wrong metrics for scheduler calibration and that early comparisons used an approximation of SM-17, not its real predictions. This is a vendor source with a commercial interest. — [SuperMemo blog](https://supermemo.com/en/blog/supermemo-is-better-than-fsrs-by-far)
- **[K]** FSRS models each card with Difficulty, Stability (days until recall falls to 90%) and Retrievability, using the DSR model. Users set a "desired retention" (default 0.9), and intervals follow from it. — [FSRS wiki (open-spaced-repetition)](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm)
- **[K]** Tabibian et al. (2019), *PNAS*, "Enhancing human learning via spaced repetition optimization" (MEMORIZE). The paper derives that the best review timing is when recall probability has fallen, and validates it on Duolingo data. — [doi:10.1073/pnas.1815156116](https://doi.org/10.1073/pnas.1815156116)

### Inferences
- **Design rule:** use a per-item, per-learner probabilistic model, not fixed SM-2 steps. FSRS is open-source and benchmarked, and HLR is simpler and built for language features. Schedule a review when predicted recall drops to about 85–90%. Expose a target retention only as a "pace" setting, if at all.
- For B2/C1, the retention goal is years, so mature items should reach gaps of months, consistent with Bahrick's 56-day gaps. Too-short gaps waste time more than too-long gaps hurt.
- Don't spend effort hand-tuning expanding or uniform schedules. Make sure the first review is delayed past the same session (at least the next day) and that later reviews adapt to performance.
- For Arabic speakers, seed the initial difficulty with features: cognates are rare, while gender/article (der/die/das), plural class, separable verbs and case endings are hard. HLR's feature-based approach lets lexeme-level and L1-level difficulty enter the model.

### Gaps
- I did not verify the exact FSRS-6 log-loss figures or the Latimier pooled g.
- No head-to-head RCT compares FSRS and HLR on learning outcomes (as opposed to prediction accuracy). The benchmark measures prediction, not learning gains.

## 2. Retrieval practice / testing effect (Roediger & Karpicke 2006; Rowland 2014; Adesope 2017)

### Takeaway
Retrieving from memory beats re-studying by a moderate-to-large margin (g ≈ 0.5–0.6). The effect grows with delay, with recall formats, and with corrective feedback. It is the single highest-value activity type for the app.

### Cited Findings
- **[K]** Roediger & Karpicke (2006), *Psychological Science* 17(3):249–255. Restudying won at a 5-minute test, but testing won at 2-day and 1-week tests. In Experiment 2, repeated testing (STTT) gave about 61% recall after 1 week versus about 40% for repeated study (SSSS). Yet the SSSS group predicted they would do better. — [doi:10.1111/j.1467-9280.2006.01693.x](https://doi.org/10.1111/j.1467-9280.2006.01693.x)
- **[K]** Karpicke & Roediger (2008), *Science* 319:966–968. With Swahili–English word pairs, continuing to test already-recalled items gave about 80% recall at 1 week. Dropping them from testing (but still restudying) gave about 33–36%. Further study after recall added nothing. Learners' predictions did not reflect this. — [doi:10.1126/science.1152408](https://doi.org/10.1126/science.1152408)
- **[K]** Rowland (2014), *Psychological Bulletin* 140(6):1432–1463. Meta-analysis of 159 effect sizes, mean g ≈ 0.50 for testing versus restudy. The effect was larger with recall-type initial tests than with recognition tests, and larger with feedback. The approximate figures I recall are g ≈ 0.73 with feedback versus 0.39 without; verify these. — [doi:10.1037/a0037559](https://doi.org/10.1037/a0037559)
- **[V]** Adesope, Trevisan & Sundararajan (2017), *Review of Educational Research* 87(3):659–701. Covers 118 articles, 272 effect sizes and about 15k participants. Practice tests beat restudying and all other comparison conditions. Some included studies found feedback did not significantly add to the testing effect. The commonly cited overall g is about 0.61, about 0.51 versus restudy and larger versus other comparisons. A later review cites 0.70, so treat the exact number as unverified. — [WSU PDF](https://education.wsu.edu/documents/2018/01/rethinking-use-tests.pdf/); [record](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Rethinking-the-Use-of-Tests-A/99900601154801842)
- **[K]** Dunlosky, Rawson, Marsh, Nathan & Willingham (2013), *Psychological Science in the Public Interest* 14(1):4–58. They rated **practice testing** and **distributed practice** as the only two "high utility" techniques. Interleaving, elaborative interrogation and self-explanation were rated moderate. Highlighting, rereading, summarization, the keyword mnemonic and imagery were rated low. — [doi:10.1177/1529100612453266](https://doi.org/10.1177/1529100612453266)
- **[K]** Pyc & Rawson (2009), *JML*, "retrieval effort hypothesis": more difficult but successful retrievals produce larger benefits. — [doi:10.1016/j.jml.2009.01.004](https://doi.org/10.1016/j.jml.2009.01.004)
- **[K]** Butler & Roediger (2008), *Memory & Cognition*. Feedback after multiple-choice tests prevented learners from keeping the lures they had picked, and delayed feedback could beat immediate feedback. — [doi:10.3758/MC.36.3.604](https://doi.org/10.3758/MC.36.3.604)
- **[K]** Pashler, Cepeda, Wixted & Rohrer (2005), *JEP: LMC*. In foreign-vocabulary learning, feedback mattered mainly for incorrect responses. Without it, errors persisted. — [doi:10.1037/0278-7393.31.1.3](https://doi.org/10.1037/0278-7393.31.1.3)
- **[K]** Butterfield & Metcalfe (2001), *JEP: LMC*. **Hypercorrection:** errors made with high confidence are the most likely to be corrected after feedback. — [doi:10.1037/0278-7393.27.6.1491](https://doi.org/10.1037/0278-7393.27.6.1491)

### Inferences
- **Design rule:** make production the default (typed or spoken recall: Arabic→German, cloze, "say it"). Use recognition (multiple choice, tap-the-word) only for brand-new items or as scaffolding, and phase it out as stability grows.
- Always give correct-answer feedback after errors, and show the full form (e.g. *die Entscheidung, -en*). Brief feedback after correct answers is fine. Ask learners how confident they were, which supports hypercorrection and gives the scheduler better data.
- Keep testing items after the first success. Don't retire items on one correct answer (Karpicke & Roediger 2008).
- For C1 skills, retrieval should extend beyond single words to collocations, case government (*warten auf + Akk*), and sentence production.

### Gaps
- Rowland's moderator figures (feedback g, recall vs recognition g) and Adesope's pooled g were not re-verified this session.

## 3. Forgetting curve (Ebbinghaus; Murre & Dros 2015) and its interaction with review

### Takeaway
Forgetting is fast at first and then slows, close to a power or exponential decay. A modern replication reproduced Ebbinghaus's curve and also found a bump after sleep. Each successful, effortful retrieval flattens the curve (raises "stability" or "half-life"), and that is the mechanism every SRS scheduler models.

### Cited Findings
- **[K]** Ebbinghaus (1885/1913), *Memory: A Contribution to Experimental Psychology*, using nonsense syllables and the savings method. — [Classics in the History of Psychology](https://psychclassics.yorku.ca/Ebbinghaus/index.htm)
- **[K]** Murre & Dros (2015), *PLOS ONE* 10(7):e0120644, "Replication and Analysis of Ebbinghaus' Forgetting Curve." A single subject spent about 70 hours on the replication. The curve closely matched Ebbinghaus's, and both showed a rise in savings at the 24-hour point, which the authors link to sleep consolidation. Single-subject design, so generalisability is limited. — [doi:10.1371/journal.pone.0120644](https://doi.org/10.1371/journal.pone.0120644)
- **[K]** Wixted & Ebbesen (1991), *Psychological Science*: forgetting is well described by a power function. — [doi:10.1111/j.1467-9280.1991.tb00175.x](https://doi.org/10.1111/j.1467-9280.1991.tb00175.x)
- **[K]** HLR (Settles & Meeder 2016) and FSRS both model recall as decaying with elapsed time, with a half-life or stability that grows after successful reviews. FSRS's current versions use a power-law forgetting curve. — [doi:10.18653/v1/P16-1174](https://doi.org/10.18653/v1/P16-1174); [FSRS wiki](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm)
- **[K]** Bjork & Bjork's "new theory of disuse" distinguishes storage strength from retrieval strength. Retrieving when retrieval strength is low gives larger gains in storage strength, which is why reviewing when an item is partly forgotten works best. — Bjork & Bjork (1992), in *From Learning Processes to Cognitive Processes* (Erlbaum). No DOI; standard citation.

### Inferences
- Forgetting is not failure. A review that is somewhat hard (recall ≈ 80–90%) is where gains are largest, so the UI should frame lapses as normal ("this one was due").
- Expect the steepest loss within the first 1–2 days after learning. The first review should fall in that window, ideally after a night's sleep.
- Lapsed items need relearning steps (a short-interval re-test within the session) and a reduced but not zeroed stability. Savings make relearning faster than first learning.

### Gaps
- Murre & Dros is n = 1. I found no large-sample replication for meaningful L2 material in this session.

## 4. Interleaving vs blocking (Rohrer; Kornell & Bjork; Brunmair & Richter 2019)

### Takeaway
Interleaving gives a moderate benefit overall (g = 0.42) but depends on the material. It helps most when categories are easily confused, as with similar grammar patterns. It can hurt for word lists and expository text. Blocking first, then interleaving, is a sensible hybrid.

### Cited Findings
- **[V]** Brunmair & Richter (2019), *Psychological Bulletin* 145(11):1029–1052, "Similarity matters." Covers 59 studies, 238 effect sizes and 158 samples, with overall g = 0.42. Effects were stronger when categories were more similar to each other, when items within a category were less similar, and when the material was more complex. The authors advise caution for expository texts and **words**. A preprint fragment shows a negative effect (about g = −0.39) for word-based studies, unverified. Heterogeneity was high (I² ≈ 77%). — [PubMed 31556629](https://pubmed.ncbi.nlm.nih.gov/31556629/); [PDF](https://www.psychologie.uni-wuerzburg.de/fileadmin/06020400/2019/Brunmair_Richter_in_press__2019_META-ANALYSIS_OF_INTERLEAVED_LEARNING.pdf)
- **[K]** Kornell & Bjork (2008), *Psychological Science* 19(6):585–592. Interleaving painters' styles improved classification of new paintings. Most participants still believed massing (blocking) had worked as well or better. — [doi:10.1111/j.1467-9280.2008.02127.x](https://doi.org/10.1111/j.1467-9280.2008.02127.x)
- **[K]** Rohrer & Taylor (2007), *Instructional Science* 35:481–498. Interleaved math practice was worse during practice but much better on a 1-week test (about 63% vs 20%). — [doi:10.1007/s11251-007-9015-8](https://doi.org/10.1007/s11251-007-9015-8)
- **[K]** Carvalho & Goldstone (2014), *Memory & Cognition*. Interleaving helps when categories are highly similar (it highlights between-category differences). Blocking can help when categories are dissimilar (it highlights within-category commonalities). — [doi:10.3758/s13421-013-0371-0](https://doi.org/10.3758/s13421-013-0371-0)
- **[K]** Nakata & Suzuki (2019), *Modern Language Journal* 103(3). With L2 English tense/grammar exercises, interleaved practice gave better delayed retention than blocked practice. — [doi:10.1111/modl.12581](https://doi.org/10.1111/modl.12581)
- **[K]** Pan, Tajran, Lovelett, Osuna & Rickard (2019), *Journal of Educational Psychology*, Spanish verb conjugation. Interleaving benefits were found, especially when combined with spacing, though not in every condition. Details from memory; verify. — [doi:10.1037/edu0000336](https://doi.org/10.1037/edu0000336)

### Inferences
- **Design rule:** introduce a new grammar category in a short blocked micro-lesson. Then interleave it with its confusable neighbours in practice and review: Akkusativ vs Dativ prepositions, Wechselpräpositionen, *seit/vor/für*, Perfekt with *haben* vs *sein*, adjective-ending tables, *wenn/als/ob*, Konjunktiv II vs Präteritum forms.
- Don't add "category interleaving" to plain vocabulary decks. The SRS already mixes items, and the word-level evidence is null or negative.
- Interleaved review exercises should make the learner choose the category (which case? which auxiliary?), not just fill in a form whose rule the page heading has already given away.
- Expect learners to rate interleaved sessions as harder and less effective. Explain this up front (see Section 9).

### Gaps
- Few L2 German-specific interleaving studies exist. Evidence for grammar comes mostly from English and Spanish L2.

## 5. Desirable difficulties, generation effect, productive failure, and the "85% rule"

### Takeaway
Difficulties that require effortful retrieval or generation (spacing, testing, interleaving, generation) improve long-term retention even as they lower in-session performance. But difficulty only helps if the learner can eventually succeed. The "85% rule" is a computational result for simple learners and is only a loose heuristic for humans.

### Cited Findings
- **[K]** Bjork & Bjork (2011), "Making things hard on yourself, but in a good way: Creating desirable difficulties to enhance learning," in *Psychology and the Real World* (Worth). It distinguishes performance during learning from durable learning. — [PDF (UCLA Bjork Lab)](https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf)
- **[K]** Slamecka & Graf (1978), *JEP: HLM*, generation effect: generated words are remembered better than read ones. — [doi:10.1037/0278-7393.4.6.592](https://doi.org/10.1037/0278-7393.4.6.592)
- **[K]** Bertsch, Pesta, Wiscott & McDaniel (2007), *Memory & Cognition* 35:201–210. Generation-effect meta-analysis with mean d ≈ 0.40, larger at longer delays (approx.; verify). — [doi:10.3758/BF03193441](https://doi.org/10.3758/BF03193441)
- **[K]** Kornell, Hays & Bjork (2009), *JEP: LMC*. Unsuccessful retrieval attempts (guessing before seeing the answer) improved later learning compared with study-only, even when the guess was wrong. — [doi:10.1037/a0015729](https://doi.org/10.1037/a0015729)
- **[K]** Sinha & Kapur (2021), *Review of Educational Research* 91(5). Productive-failure meta-analysis: problem solving before instruction beat instruction-first on conceptual knowledge, d ≈ 0.36, and higher (≈ 0.58) under high-fidelity implementation. There was no advantage on procedural knowledge. Figures approx.; verify. Evidence is mostly from STEM. — [doi:10.3102/00346543211019105](https://doi.org/10.3102/00346543211019105)
- **[V]** Wilson, Shenhav, Straccia & Cohen (2019), *Nature Communications* 10:4646. For gradient-descent learners on binary classification with Gaussian noise, learning is fastest at about 15.87% error (≈ 85% accuracy). It was tested on artificial neural networks and a perceptual-learning model. The lead author suggests it applies mainly to perceptual learning, and press coverage notes it does not directly justify grading targets for students. — [PMC6831579](https://pmc.ncbi.nlm.nih.gov/articles/PMC6831579); [UA news release](https://news.arizona.edu/news/learning-optimized-when-we-fail-15-time)
- **[V]** The FSRS default desired retention of 0.9 (≈ 10% failure on due reviews) is an engineering choice that trades workload against retention, not a learning-optimality proof. — [Expertium benchmark](https://expertium.github.io/Benchmark.html)

### Inferences
- **Design rule:** aim for roughly 80–90% success on reviews and new-item practice. Raise difficulty (move from recognition to recall, remove hints) when success is above about 90%, and add scaffolding when it is below about 70%. Present this as a pedagogical heuristic consistent with Wilson et al. and with SRS practice, not as a proven law for language learning.
- **Pre-question/guess first:** before teaching a grammar rule or a new word, ask the learner to guess (e.g. "What do you think the plural of *Haus* is?"), then give immediate feedback.
- Productive-failure-style "discover the rule" tasks suit conceptual grammar (why the dative here?). Use them sparingly, always with consolidation instruction afterwards.
- Undesirable difficulty: anything the learner can't resolve (no feedback, unclear UI, items far beyond their level). Difficulty must be in the retrieval, not in the interface.

### Gaps
- No study I know of directly tests an 85%-accuracy target in L2 vocabulary or grammar apps.

## 6. Cognitive load theory (Sweller) and screen/lesson design

### Takeaway
Working memory is very limited for new information. Cut extraneous load (split attention, redundant text, decoration). Manage intrinsic load by segmenting and building on prior knowledge, and use worked examples for novices that fade as expertise grows (expertise reversal). This is critical for German morphology, where intrinsic load is high (gender × case × number × adjective ending).

### Cited Findings
- **[K]** Sweller (1988), *Cognitive Science* 12:257–285, the original CLT paper. — [doi:10.1207/s15516709cog1202_4](https://doi.org/10.1207/s15516709cog1202_4)
- **[K]** Sweller, van Merriënboer & Paas (2019), *Educational Psychology Review* 31:261–292, "Cognitive architecture and instructional design: 20 years later." Covers intrinsic and extraneous load (germane load now treated as resources devoted to intrinsic load) and the effects: worked example, split attention, redundancy, modality, element interactivity, expertise reversal. — [doi:10.1007/s10648-019-09465-5](https://doi.org/10.1007/s10648-019-09465-5)
- **[K]** Kalyuga, Ayres, Chandler & Sweller (2003), *Educational Psychologist* 38(1):23–31. **Expertise reversal:** techniques that help novices (detailed worked examples, integrated explanations) become redundant or harmful for more knowledgeable learners. — [doi:10.1207/S15326985EP3801_4](https://doi.org/10.1207/S15326985EP3801_4)
- **[K]** Renkl & Atkinson (2003), *Educational Psychologist*. Fading worked examples (step by step to full problem) beat abrupt switching. — [doi:10.1207/S15326985EP3801_3](https://doi.org/10.1207/S15326985EP3801_3)
- **[K]** Cowan (2001), *Behavioral and Brain Sciences*: working-memory capacity is about 4 chunks. — [doi:10.1017/S0140525X01003922](https://doi.org/10.1017/S0140525X01003922)

### Inferences
- **Design rules:**
  - One new concept per screen. Introduce about 3–5 new lexical items or one grammar contrast per micro-lesson (consistent with the ~4-chunk limit; not tested as an app parameter).
  - Put glosses, articles and case tags right next to the word (no split attention). No separate legend screens. Colour-code gender consistently, but use colour only where it carries meaning.
  - Worked example → completion problem → full production, with fading driven by measured accuracy (expertise reversal). At B2/C1, drop scaffolds and explanations by default; offer them on demand.
  - Mixed directions (RTL Arabic and LTR German) on one screen add extraneous load. Keep Arabic support in a consistent, separate zone, reduce it as level rises, and avoid mixed-direction strings inside one line.
  - Teach adjective-ending tables as patterns built across lessons (segmented, element interactivity), not as one 48-cell table.

### Gaps
- CLT effect sizes are mostly from STEM-domain lab studies. Evidence that "germane load" can be measured is contested, and the 2019 revision reframes it.

## 7. Sleep, consolidation, and session distribution / length

### Takeaway
Sleep after learning stabilises new memories, including new vocabulary, and sleep between study sessions speeds relearning. Short, distributed daily sessions beat equal-time massed sessions. Hard evidence for an "ideal app session length" does not exist; 10–20 minutes is a defensible design choice, not an empirical optimum.

### Cited Findings
- **[K]** Diekelmann & Born (2010), *Nature Reviews Neuroscience* 11:114–126, review of sleep's memory function (active systems consolidation). — [doi:10.1038/nrn2762](https://doi.org/10.1038/nrn2762)
- **[K]** Gais, Lucas & Born (2006), *Learning & Memory* 13:259–262. English–German vocabulary learned shortly before sleep was retained better than vocabulary learned earlier in the day. — [doi:10.1101/lm.132106](https://doi.org/10.1101/lm.132106)
- **[K]** Mazza et al. (2016), *Psychological Science* 27(10):1321–1330. Learning (Swahili–French word pairs) with sleep between sessions needed about half as many relearning trials and gave better retention at 1 week and 6 months than same-day learning. — [doi:10.1177/0956797616659930](https://doi.org/10.1177/0956797616659930)
- **[K]** Murre & Dros (2015) found a savings bump at 24 hours, linked to sleep (see Section 3). — [doi:10.1371/journal.pone.0120644](https://doi.org/10.1371/journal.pone.0120644)
- **[K]** Cepeda et al. (2006, 2008): spreading the same amount of study across sessions beats massing it (see Section 1). — [doi:10.1037/0033-2909.132.3.354](https://doi.org/10.1037/0033-2909.132.3.354)

### Inferences
- **Design rule:** default to one daily session of about 10–20 minutes (reviews first, then new material), with optional micro-sessions. Learning new items in the evening plus a review the next morning is a sleep-aware pattern the app can suggest. Keep it a suggestion, not a requirement.
- Cap new items per day so review load stays sustainable. SRS workload grows with new items added, so overload leads to dropout.
- Streak mechanics should reward distributed practice (a little every day) rather than long binges.

### Gaps
- I found no controlled study that identifies an optimal minutes-per-day for app-based L2 learning. Duolingo internal data on session length was not located in this session.

## 8. Dual coding, multimedia principles (Mayer), audio + text

### Takeaway
Words plus relevant pictures beat words alone (multimedia principle). Narration plus graphics usually beats on-screen text plus graphics (modality). Adding identical text to narration usually hurts (redundancy). **L2 is an important exception:** for second-language listening, seeing the written L2 text (captions) alongside L2 audio usually helps, because decoding is the bottleneck.

### Cited Findings
- **[K]** Paivio (1971/1986), dual coding theory: verbal and imagery systems are separate, and items coded in both are recalled better. Clark & Paivio (1991), *Educational Psychology Review* 3:149–210. — [doi:10.1007/BF01320076](https://doi.org/10.1007/BF01320076)
- **[K]** Mayer (2009/2021), *Multimedia Learning* (Cambridge UP). Gives principles with median effect sizes from his own experiments, approximately: multimedia d ≈ 1.4, coherence ≈ 0.9, signaling ≈ 0.4–0.7, redundancy ≈ 0.9, spatial contiguity ≈ 0.8–1.1, temporal contiguity ≈ 1.2, segmenting ≈ 0.8, pre-training ≈ 0.8, modality ≈ 0.7–1.0, personalization ≈ 0.8. These are approx. recollections; Mayer's lab-based effects are large and likely inflated compared with field settings. — [doi:10.1017/9781316941355](https://doi.org/10.1017/9781316941355)
- **[K]** Montero Perez, Van Den Noortgate & Desmet (2013), *System* 41(3):720–739. Meta-analysis: captioned L2 video improved listening comprehension and vocabulary learning compared with no captions, with large effects (exact g not verified). — [doi:10.1016/j.system.2013.07.013](https://doi.org/10.1016/j.system.2013.07.013)
- **[K]** Kalyuga et al. (2003): the redundancy principle depends on expertise (see Section 6). — [doi:10.1207/S15326985EP3801_4](https://doi.org/10.1207/S15326985EP3801_4)

### Inferences
- **Design rules:**
  - Every new word gets native-speaker audio plus written form. Use a picture only where it is unambiguous (concrete nouns and verbs), never as decoration. Abstract C1 vocabulary should use example sentences, not stock images.
  - Show German captions with German audio for novices and intermediates, and fade captions as an option at B2+ to train pure listening.
  - Avoid playing an Arabic translation as audio over German text. If Arabic support is used, keep it written and on demand.
  - Highlight the critical form (signaling), for example the case ending or verb-final position, rather than colouring whole sentences.

### Gaps
- Mayer's effect sizes come mostly from short lab lessons with immediate tests. Long-term retention effects are less documented.

## 9. Metacognition: illusions of fluency, judgments of learning, why learners prefer what works worse

### Takeaway
Learners systematically misjudge what works. They rate rereading, massing and blocking as more effective than testing, spacing and interleaving because ease during practice feels like learning. Left to choose, they pick the worse strategies. Apps should make the better choices the default and show learners evidence of their own durable gains.

### Cited Findings
- **[K]** Bjork, Dunlosky & Kornell (2013), *Annual Review of Psychology* 64:417–444. Covers self-regulated learning beliefs, illusions of competence, and stability bias. — [doi:10.1146/annurev-psych-113011-143823](https://doi.org/10.1146/annurev-psych-113011-143823)
- **[K]** Kornell & Bjork (2008): most learners judged blocking as better despite interleaving outperforming it (see Section 4). — [doi:10.1111/j.1467-9280.2008.02127.x](https://doi.org/10.1111/j.1467-9280.2008.02127.x)
- **[K]** Roediger & Karpicke (2006); Karpicke & Roediger (2008): restudy groups predicted better recall than they achieved, and predictions were insensitive to retrieval practice (see Section 2). — [doi:10.1126/science.1152408](https://doi.org/10.1126/science.1152408)
- **[K]** Koriat & Bjork (2005), *JEP: LMC*. Learners overestimate how well they'll recall a target when the answer is present during study (foresight bias). — [doi:10.1037/0278-7393.31.2.187](https://doi.org/10.1037/0278-7393.31.2.187)
- **[K]** Rhodes & Castel (2008), *JEP: General*. Large-font words received higher judgments of learning but were not better remembered (perceptual fluency illusion). — [doi:10.1037/a0013684](https://doi.org/10.1037/a0013684)
- **[K]** Kirk-Johnson, Galla & Fraundorf (2019), *Cognitive Psychology* 115:101237. Learners perceive retrieval practice as effortful, read effort as poor learning, and so choose restudy. — [doi:10.1016/j.cogpsych.2019.101237](https://doi.org/10.1016/j.cogpsych.2019.101237)
- **[K]** Deslauriers, McCarty, Miller, Callaghan & Kestin (2019), *PNAS* 116(39). Students in active-learning physics classes learned more but felt they learned less than in lectures. — [doi:10.1073/pnas.1821936116](https://doi.org/10.1073/pnas.1821936116)
- **[K]** Dunlosky & Rawson (2012), *Learning and Instruction*. Overconfident self-scoring led to early termination of study and lower retention. Self-grading of recall is unreliable when learners are lenient. — [doi:10.1016/j.learninstruc.2011.08.003](https://doi.org/10.1016/j.learninstruc.2011.08.003)

### Inferences
- **Design rules:**
  - Don't rely on learner self-grading ("Again/Hard/Good/Easy" in Anki) as the main signal. Auto-grade typed or spoken answers, and use self-ratings only as a confidence signal.
  - Show delayed-retention evidence: "You remembered 87% of words learned 30 days ago." That counters the fluency illusion better than in-session accuracy.
  - Briefly explain the effortful defaults (interleaved grammar, recall prompts) once, in Arabic: "harder now = remembered longer."
  - Don't let learners turn off spacing or switch to "recognition only" without friction. The defaults carry the pedagogy.
  - Avoid rereading-style "review" screens (flipping through cards). Every review should be a retrieval.

### Gaps
- There is little direct evidence on how well in-app metacognitive messages ("this is supposed to feel hard") change long-term strategy choice or retention. This is promising but unproven.

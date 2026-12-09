# AI Tutoring, Conversation-Practice UX and Competitive Analysis (for Papo: German for Arabic speakers)

Research date: 2026-11-23. Evidence labels used throughout: **[INDEPENDENT]** = peer-reviewed or third-party; **[COMPANY]** = published by the vendor or a study it commissioned; **[USER REVIEWS]** = app-store/Trustpilot/blog anecdotes (directional only).

---

## 1. Evidence on AI/LLM tutors for speaking practice (2023–2026)

### Takeaway
Independent evidence consistently finds that dialogue-based AI practice **lowers speaking anxiety and raises willingness to communicate**. Most studies are small, single-group or quasi-experimental, so the size of gains in speaking is uncertain. Explicit corrective feedback, including on pronunciation, produces larger effects than implicit feedback. LLM corrections carry documented **over-correction and hallucination** risks, and ASR agreement with human listeners varies by speaker.

### Cited Findings
- **[INDEPENDENT] Meta-analysis (ReCALL, published online Dec 2025, DOI 10.1017/S0958344025100268):** "Dialogue-based computer-assisted language learning systems for second language speaking development: A three-level meta-analysis" (Zhejiang University authors). It concludes that a low-stakes, non-judgmental practice setting with a virtual interlocutor reduces L2 speaking anxiety and increases willingness to communicate. I could not extract the pooled effect size or moderators because the PDF did not parse; the writer should check the paper before quoting numbers. — [Cambridge/ReCALL PDF](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/31847710516602398819C5E594038E7B/S0958344025100268a.pdf/dialogue-based-computer-assisted-language-learning-systems-for-second-language-speaking-development-a-three-level-meta-analysis.pdf)
- **[INDEPENDENT] ChatGPT as a speaking partner (Obaid, 2026):** one-group pretest–posttest, 42 intermediate EFL learners, 6 weeks. Mean speaking anxiety fell from 3.71 to 2.84 on a 5-point scale, reported as significant. There was no control group. — [BCCHJ, Univ. of Babylon](https://bcchj.uobabylon.edu.iq/index.php/bcchj/en/article/view/3341)
- **[INDEPENDENT] ChatGPT and speaking anxiety (Noe, Yusuf & Wirza, JL3T, Dec 2025):** ChatGPT practice reduced communication apprehension, fear of negative evaluation and test anxiety. After the intervention, 60% of students still reported moderate anxiety, 26.67% high and 13.33% low, so anxiety was reduced but not eliminated. — [DOAJ record](https://doaj.org/article/795a8beda7374b28a05752a4a3f74774)
- **[INDEPENDENT] Chatbot-supported collaborative learning (ReCALL, Wu et al., 2026):** reported positive effects on engagement and speaking skills (from the search summary). — [Cambridge ReCALL](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/9FEAEDC80D66DE59EFF8C1DA27890AC8)
- **[INDEPENDENT] Chatbot vs. human practice (Univ. Ouargla thesis):** chatbots are useful as a complement to teacher-assisted instruction. Human teachers provide authentic interaction and emotional support that chatbots lack. — [Ouargla repository](https://dspace.univ-ouargla.dz/jspui/bitstream/123456789/40871/1/boussaid%20aisha.pdf)
- **[INDEPENDENT] AI-facilitated vs. human-facilitated speaking exams (Frontiers in Psychology, 2025):** a mixed-methods study measuring anxiety before each exam type, testing whether AI facilitation lowers anxiety and improves performance. — [Frontiers](https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2025.1745942/full)
- **[INDEPENDENT] ELSA Speak, confidence vs. competence:** one study found that learners can feel more confident without equivalent gains in fluency or grammatical accuracy. This is a warning against using self-reported confidence as the success metric. — [riset.unisma.ac.id](https://riset.unisma.ac.id/index.php/JREALL/article/download/24221/17297/81462) (via search summary)

**ASR accuracy for L2 speech**
- **[INDEPENDENT, preprint] McGuire (arXiv 2503.06924, 2025):** tested five ASR systems on the L2-ARCTIC corpus (six L1 backgrounds, which include **Arabic**). On read speech, Whisper and AssemblyAI had the best mean Match Error Rates (0.054 and 0.056), close to human accuracy. On spontaneous speech, RevAI was best (0.063). Handling of disfluencies such as fillers and repetitions varied significantly between systems. This is not peer-reviewed. — [arXiv](https://arxiv.org/abs/2503.06924v2)
- **[INDEPENDENT] Inceoglu, Chen & Lim (ReCALL, 2023):** ASR recognition scores were similar to those of L1 listeners, but ASR output correlated with human intelligibility judgments for only **one** speaker on the word and sentence tasks. Agreement with human listeners therefore depends on the individual speaker and the type of speech task. — [Cambridge ReCALL](https://www.cambridge.org/core/journals/recall/article/assessment-of-l2-intelligibility-comparing-l1-listeners-and-automatic-speech-recognition/7E499AD990383AC65A9688BB5BE17887)
- **[INDEPENDENT, secondary citation] Ngo et al. (2024) meta-analysis of ASR-based pronunciation training:** g = 0.69 across 15 studies, and g = 0.86 in the 8 studies with explicit corrective feedback (as cited in McGuire). This needs checking against the original. — [arXiv McGuire](https://arxiv.org/abs/2503.06924v2)

**Accuracy and hallucination of LLM corrections**
- **[INDEPENDENT] Lin (PLOS ONE, Oct 2024), "Evaluating LLMs' GEC performance in learner Chinese":** ChatGPT, Ernie-4 and Llama3 under-corrected and hallucinated in situations that required reasoning. — [PMC11524451](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11524451/)
- **[INDEPENDENT] Fang et al. / Qu et al. (arXiv 2023):** LLMs tend to make unnecessary fluency edits (over-correction) that can change the meaning of the original text. — [arXiv 2307.03972](https://arxiv.org/html/2307.03972v2)
- **[INDEPENDENT] Davis et al. (ACL Findings 2024), prompting strategies for GEC:** benchmarked LLMs by error type. Zero-shot prompting was competitive with few-shot prompting in some settings. — [arXiv 2401.07702](https://www.arxiv.org/abs/2401.07702) / [PSU record](https://pure.psu.edu/en/publications/evaluating-prompting-strategies-for-grammatical-error-correction-/)
- **[INDEPENDENT] Zeng et al. (LREC-COLING 2024):** reduced over-correction by conditioning LLM correction on the learner's proficiency level. — [arXiv 2403.05493](https://arxiv.org/abs/2403.05493v2)

**Correction timing and type (classic SLA evidence that applies to AI tutors)**
- **[INDEPENDENT] Lyster & Saito (2010), SSLA meta-analysis:** 15 classroom studies, 827 learners. **Prompts** (elicitation, metalinguistic clues that push the learner to self-repair) were more effective than **recasts** (the teacher reformulates the sentence correctly), with large vs. medium effects. Younger learners benefited more. — [Cambridge SSLA](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1)
- **[INDEPENDENT] Li (2010), Language Learning 60(2):** overall medium effect for corrective feedback. **Explicit feedback had larger immediate effects, and implicit feedback had more durable effects.** Lab studies showed larger effects than classroom studies. — [McGill eScholarship](https://escholarship.mcgill.ca/downloads/6w924g64b) (summary via search)

### Inferences
- AI conversation is strongest as an **anxiety-reducing rehearsal space** before human contact. This fits Arabic-speaking learners preparing for high-stakes Goethe speaking modules.
- Because explicit feedback works best in the short term and implicit feedback lasts longer, a **mixed policy** is evidence-aligned: recasts in the flow of conversation, then explicit, prompt-style review after the conversation.
- Self-reported confidence diverges from measured competence. Papo should measure speaking with rubric-scored tasks, not only "I feel more confident" surveys.
- ASR is not reliable enough to judge pronunciation on its own for every speaker. Pronunciation scores should be presented as estimates with confidence levels, and low-confidence transcriptions should not trigger corrections.

### Gaps
- I could not extract the pooled effect size or moderators (voice vs. text, LLM vs. rule-based, proficiency level, duration) from the 2025 ReCALL meta-analysis because the PDF did not parse.
- I found no study of LLM correction accuracy specifically for **learner German**, nor of ASR accuracy for **Arabic-L1 German** speech. Papo will need its own evaluation.
- I found no rigorous study on **level-adapted speech rate** for AI voices. The recommendation is based on general SLA comprehensible-input principles, not a cited AI study.

---

## 2. Product UX of leading AI conversation apps

### Takeaway
Duolingo Max (Video Call with Lily, Roleplay) is short-form and tied to lessons. Speak and Praktika lead on immersive speaking but are criticized for repetitive scenarios at higher levels, thin grammar explanations, billing and cancellation problems, ASR and voice errors, and no memory between sessions. Independent outcome data is almost nonexistent for Speak and Praktika. Duolingo's speaking evidence is company-produced.

### Cited Findings
- **[COMPANY] Duolingo Max launched March 2023** with Explain My Answer and Roleplay (GPT-4). The Video Call prototype grew out of that work. — [Duolingo blog: Duolingo Max](https://blog.duolingo.com/duolingo-max)
- **[COMPANY] Video Call with Lily:** calls last about 1 minute for early learners and up to 3 minutes for more advanced learners, usually on a topic from recent lessons. It rolled out on Android in January 2025. — [Duolingo blog: Video Call](https://blog.duolingo.com/video-call); [Duolingo press release, Jan 2025](https://investors.duolingo.com/news-releases/news-release-details/duolingo-launches-ai-powered-video-call-android)
- **Explain My Answer became free for all learners on 1 Jan 2026** in most Spanish, French, German, Japanese, Portuguese, Italian and Korean courses. The Max page now lists only Video Call and Roleplay. This comes from a third-party summary and should be verified. — [dev.to / aitoolspot](https://dev.to/incubadora_6c1fc80706dda7/duolingo-max-gpt-4-worth-paying-for-in-2026-2o71)
- **[COMPANY] Video Call research report:** (1) Japanese learners of intermediate English (Duolingo Score 60–71) who used Video Call at least twice a day for one month improved more on a standardized speaking test than learners who only did lessons. (2) Early-intermediate Spanish learners (Score 45–55) showed more speaking improvement and higher self-reported confidence. **The report gives no sample sizes, test name, effect sizes or significance.** — [Duolingo blog: Video Call research](https://blog.duolingo.com/video-call-research-report)
- **[COMPANY] Duolingo 2021 speaking study:** 66% of Spanish and 53% of French beginner-course completers reached A2 speaking or higher on Versant. — [Duolingo blog](https://blog.duolingo.com/how-well-does-duolingo-teach-speaking-skills)
- **[INDEPENDENT] Critique of that study:** the Versant items elicited scripted responses, not natural conversation, so they have limited ability to measure conversational skill. — [Cambridge Core review](https://www.cambridge.org/core/product/68C0E7E296669798089C84CDC7F3BB9E/core-reader)
- **[USER REVIEWS] Speak:** content becomes repetitive at higher levels, and roleplay scenarios do not get more complex as learners advance. Grammar explanations are short and weak. Price is about $17.99/month or $83.99/year on the US App Store (Aug 2026), with only a 7-day trial. — [LanguaTalk Speak review](https://languatalk.com/blog/speak-app-review/); [Headway Speak review](https://makeheadway.com/blog/speak-app-review/)
- **[INDEPENDENT/press] Speak:** Android Authority (Jan 2026) found its speak-first approach effective (anecdotal). — [Android Authority](https://www.androidauthority.com/duolingo-speak-langugage-learning-3627905)
- **[USER REVIEWS] Praktika (Trustpilot, about 3.7/5 from about 1,000 reviews):** the most common complaints are billing and cancellation (no warning before the trial converted, charges after cancelling, a paid plan that unlocked only a trial lesson) and a support bot that promised escalation repeatedly. Tutor-quality complaints include the avatar mispronouncing words, repeated ASR problems, and **no memory of what happened 10 minutes earlier**. Praise focuses on conversation practice and on the tutor recovering gracefully when a learner gets lost. — [Trustpilot Praktika p.3](https://www.trustpilot.com/review/praktika.ai?page=3); [p.5](https://www.trustpilot.com/review/praktika.ai?page=5); [p.7](https://www.trustpilot.com/review/praktika.ai?page=7)
- **[USER REVIEWS] AI English apps in general (Speak, ELSA, TalkPal, Loora):** 1–3 star reviews cluster around billing surprises, repetitive AI conversations and paywalled lessons. — [unstar.app aggregation](https://unstar.app/blog/is-speak-elsa-talkpal-loora-learna-ai-english-apps-legit-2026)
- **[COMPANY] ELSA Speak:** cites internal studies and real-world outcomes, including a comparison of about 2,000 users in the US and Japan. Both are vendor-published. — [ELSA efficacy page](https://elsaspeak.com/en/efficacy); [ELSA blog](https://blog.elsaspeak.com/en/ai-powered-english-speaking-app-elsa)
- **[INDEPENDENT] ELSA Speak classroom study (Indonesia, 2025):** a quasi-experiment with 20 learners over 6 weeks. — [JEASP](https://ejournal.uin-malang.ac.id/index.php/jeasp/article/download/43354/14089)
- **[COMPANY-commissioned] Busuu:** beginners on Premium were 20% more likely to improve speaking proficiency than free learners. — [Busuu blog](https://blog.busuu.com/?p=28081)

### Inferences
- Users who complain about Speak and Praktika are pointing to gaps Papo can fill: **scenario difficulty that grows with level, persistent memory, transparent billing, and strong grammar explanations** (in Arabic for Papo).
- Duolingo's 1–3 minute calls make for an easy first call but give limited speaking time. Papo can offer longer, goal-based calls (for example, a 5–10 minute Goethe "Sprechen Teil 2" simulation) and still start beginners with micro-calls.
- No AI-conversation competitor publishes independent, controlled outcome data. Papo can differentiate by publishing transparent pre/post speaking results with independent raters.

### Gaps
- I found no verified published results from Speak (Speakeasy Labs), Praktika, TalkPal or Babbel Speak. Babbel's AI speaking features were not covered in this search.
- I found no detailed official documentation of Duolingo's adaptive features (speech-rate control, hints, transcripts) on the Video Call research page.

---

## 3. Live classes and human tutoring at scale; blended learning

### Takeaway
Group-class products use very small groups (Lingoda 3–5, Babbel Live at most 6) and roughly 55–60 minute sessions. Preply's commissioned study claims fast CEFR progress with 1:1 tutoring, but it was not controlled. Blended-learning meta-analyses show positive, moderate effects over traditional instruction, with large differences depending on context.

### Cited Findings
- **[COMPANY] Babbel Live:** at most 6 participants per group, 55-minute classes including 10–20 minutes of speaking practice with the teacher, no placement test, certified native-level teachers. Private classes are 45 minutes. — [Babbel Live](https://babbel.com/live); [Babbel for Business Virtual Classes](https://www.babbelforbusiness.com/products/live); [Babbel private classes press release](https://www.babbel.com/press/en-us/releases/your-personal-language-teacher-babbel-live-private-classes)
- **Conflict:** a 2024 Babbel press release reportedly says Babbel Live is now only available to Babbel for Business customers, which conflicts with the consumer pages. This should be verified. — [heise](https://heise.de/-9767514)
- **[COMPANY] Lingoda:** groups of 3–5 learners (an older page says 6), 60-minute live online classes. — [Lingoda pricing](https://www.lingoda.com/en/pricing/?language=german); [Lingoda learner stories](https://www.lingoda.com/en/cms-en-learner-stories-lp-rebrand/)
- **[Press] Pricing:** Lingoda group classes cost about $11–23 per class (five-class package $79.99 for English, French and Spanish). Babbel Live cost $17.95/month for all languages at the time of the review, which is better value above about 10 classes a month. — [Yahoo Tech review](https://tech.yahoo.com/articles/lingoda-145831490.html)
- **[COMPANY-commissioned, Leanlab Education] Preply 2025 efficiency study:** 67 native Spanish speakers in spring 2025. One in three learners who completed 24 or more lessons gained a full CEFR level in 24–48 hours of tutoring (average 32) over 12 weeks, compared with a typical benchmark of 160–240 hours per level. Preply's own comparison document says the study was not a controlled experiment. — [Preply study page](https://preply.com/en/learning-research/1-on-1-tutoring-study-2025); [Leanlab report PDF](https://avatars.preply.com/inbound/media/20251017/leanlab-preply-efficiency-study-report-2025.pdf); [Platform comparison PDF](https://avatars.preply.com/inbound/media/20260109/Preply_Efficiency_Research_Platform_Comparison_2025.pdf)
- **[COMPANY-commissioned] Preply vs. self-learning apps:** one-third of Preply learners improved by a full CEFR level, compared with fewer than one-fifth of self-learning app users. Learners also reported more speaking confidence. Preply says the design does not support causal inference. — [Preply self-learning app study](https://preply.com/en/learning-research/self-learning-app-study-2025)
- **[INDEPENDENT] Blended learning meta-analysis, EFL (Journal of Computer Assisted Learning, 2022, DOI 10.1111/jcal.12697):** 43 effect sizes. Overall moderate positive effect on language performance. Educational level, intervention duration, region and software type were significant moderators. — [Infona record](https://www.infona.pl/resource/bwmeta1.element.wiley-jcal-v-38-i-5-jcal12697)
- **[INDEPENDENT] Blended learning, general (Frontiers in Psychology, 2022):** 30 articles, 70 effect sizes. Blended learning outcomes were significantly higher than traditional learning, with a medium effect size. — [Frontiers](https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2022.926947/epub)
- **[INDEPENDENT] Technology in language-related blended learning (59 samples):** overall positive, but effect sizes varied widely and some were negative, so effectiveness depends on how the technology is implemented. — [Emerald ITSE](https://www.emerald.com/insight/content/doi/10.1108/ITSE-01-2021-0021/full/html)
- **[INDEPENDENT, flagged] Indonesian EFL blended-learning meta-analysis (2025):** cumulative effect size 1.938 across 50 studies. This is implausibly high and probably reflects small-sample or design bias, so it should not be relied on. — [PEJLAC](https://ojs3.unpatti.ac.id/index.php/pejlac/article/download/21872/12274)

### Inferences
- A group of at most 6 is the industry norm and leaves about 10–20 minutes of individual speaking per hour. AI practice before and after class can multiply speaking time, and the class can focus on interaction that AI cannot provide.
- Blended designs work when the online and live parts are deliberately integrated (moderators matter). Papo should connect them: AI pre-tasks, then class, then AI follow-up based on the teacher's notes.

### Gaps
- I did not collect current Cambly or italki pricing, class formats or outcome data.
- I found no independent retention figures for live-class products, and no independent controlled outcome studies for Lingoda or Babbel Live.

---

## 4. Progress transparency and learner dashboards

### Takeaway
CEFR "can-do" descriptors support self-monitoring and goal-setting, and the Council of Europe recommends them to refocus motivation. Direct experimental evidence that they raise motivation is thin. Duolingo now shows a CEFR-aligned Duolingo Score (0–160, the same scale as the DET) next to the course flag.

### Cited Findings
- **[INDEPENDENT/official] Council of Europe:** self-directed learning works only if learners know roughly where they are, based on reasonably accurate self-assessment. Self-assessment is more accurate when learners are trained to use descriptors. The suggested uses include refocusing learners' attention and motivation halfway through a course. — [CoE CEFR document](https://rm.coe.int/16802fc1bf)
- **[INDEPENDENT/official] CEFR self-assessment tools** are "I can" checklists organized by activity and level, used in the European Language Portfolio. — [Council of Europe CEFR portal](https://www.coe.int/web/portfolio/the-common-european-framework-of-reference-for-languages-learning-teaching-assessment-cefr-)
- **[INDEPENDENT] Can-do statements as metacognitive tools** for self-monitoring and goal-setting (2026 study). — [IDEAS journal](https://ejournal.iainpalopo.ac.id/index.php/ideas/article/download/10954/6862/46819)
- **[INDEPENDENT] Can-do descriptors and reflection:** learners who used can-do statements over a term wrote longer, more detailed and more critical descriptions of their speaking skills. — [Language Awareness, T&F](https://informahealthcare.com/doi/full/10.1080/09658416.2011.555556)
- **[Practitioner] Design caution:** binary "I can / I can't" items can produce negative self-assessments and lower motivation. Graded choices are better. — [Onestopenglish](https://onestopenglish.com/assessing-learning/assessment-matters-self-assessment-and-can-do-statements/157720.article)
- **[COMPANY] Duolingo Score:** shown next to the course flag in CEFR-aligned courses, on a 160-point scale shared with the DET. The most advanced course content currently reaches 120 (end of B2). — [Duolingo blog: Duolingo Score](https://blog.duolingo.com/duolingo-score/)
- **[COMPANY] DET CEFR alignment** included an external validation in 2023. — [DET blog](https://blog.englishtest.duolingo.com/duolingo-test-aligned-with-cefr); [CIOL-validated alignment PDF](https://www.ciol.org.uk/sites/default/files/DET-CEFR-Alignment-CIOL-Validated.pdf)
- **[USER REVIEWS] Accessibility issue with progress displays:** in older Duolingo builds, skill strength was shown only by colour, which a screen reader cannot convey. — [AppleVis](https://applevis.com/comment/80254)

### Inferences
- Papo should show a CEFR estimate for each skill (Hören, Lesen, Schreiben, Sprechen), not a single number, because Goethe modules are scored separately (see section 5). It should pair this with graded can-do items (for example, "with difficulty / with help / independently"), written in Arabic and German.

### Gaps
- I found no randomized evidence that CEFR dashboards increase retention or motivation in apps.
- I found no public validation of Duolingo Score accuracy against external tests for German courses.

---

## 5. Exam-prep apps, mock exams and readiness scores

### Takeaway
Leading exam-prep products combine full-length timed mocks, a predicted score range calibrated against past students, and conditional guarantees. The Goethe-Institut publishes free official Modellsätze that mirror the real exam. **I found no published Goethe pass-rate statistics.**

### Cited Findings
- **[OFFICIAL] Goethe-Zertifikat B1:** the official Modellsatz mirrors the real exam's task types, item counts and time limits. The pass mark is 60 points (60%). — [Goethe B1 Modellsatz Erwachsene](https://www.goethe.de/pro/relaunch/prf/materialien/B1/b1_modellsatz_erwachsene.pdf); [Übungssatz](https://www.goethe.de/pro/relaunch/prf/materialien/B1/B1_Uebungssatz_Erwachsene.pdf); [Durchführungsbestimmungen B1](https://goethe.de/pro/relaunch/prf/no/Durchfuehrungsbestimmungen_B1.pdf)
- **[OFFICIAL] Goethe offers online practice sets**, including accessible interactive versions. — [Goethe-Zertifikat B1 page](https://www.goethe.de/ins/si/de/m/spr/prf/gzb1.html)
- **[COMMERCIAL] Klett Modellprüfung Goethe/ÖSD B1:** PDF with audio for EUR 7.50, test book EUR 22.50. — [Klett](https://www.klett-sprachen.de/modellpruefung-1-goethe-oesd-zertifikat-b1/t-1/NP00810000030)
- **[COMMERCIAL] Third-party app "Goethe German Exam Prep A1-B2"** (not made by the Goethe-Institut) claims its questions and audio replicate the real exam. — [App Store](https://apps.apple.com/app/id6776348982)
- **[COMPANY] Magoosh IELTS:** 10 full-length practice tests and a predicted band range based on comparison with past students' actual scores. The score guarantee requires submitting a target band beforehand, watching all lessons, completing two mock tests and finishing the practice questions. Terms differ between pages. — [Magoosh score guarantee](https://ielts.magoosh.com/score-guarantee); [Magoosh features](https://ielts.magoosh.com/features); [Predicting your IELTS score](https://magoosh.com/ielts/predicting-ielts-score)
- **[Third party] Magoosh's tests are generated from the learner's pool of unanswered questions**, and the accuracy of its predicted ranges against real results is not published. — [BestMyTest comparison](https://www.bestmytest.com/ielts/bestmytest-vs-magoosh)

### Inferences
- A Papo readiness score should be reported **per Goethe module** against the 60% pass mark, with an uncertainty range ("B1 Sprechen: likely 58–68%"), and should be calibrated as real exam results come in.
- Guarantees tied to completing activities (the Magoosh model) drive engagement. For Papo, a guarantee such as a "free retake class package" would need clear, achievable conditions.
- Papo should use the official Goethe Modellsätze format and timing faithfully, and should not claim official endorsement.

### Gaps
- I found no published Goethe-Zertifikat pass rates (overall, by level, or for Arabic-speaking candidates), and no independent validation of any app's readiness score.
- E2 IELTS readiness features were not found.

---

## 6. Accessibility, inclusivity and offline mode

### Takeaway
Evidence is thin. Duolingo's screen-reader accessibility has been inconsistent across releases according to blind users, and I found no data on offline demand.

### Cited Findings
- **[USER REVIEWS] AppleVis (blind and low-vision users):** Duolingo's accessibility varies widely from release to release. Reported problems include unlabeled buttons, being unable to reread typed answers, colour-only skill strength, and ads that trap VoiceOver users. A 2025 iOS 18.5 entry says one version was unusable and a later one was fixed. — [AppleVis 150456](https://applevis.com/comment/150456); [AppleVis 80254](https://applevis.com/comment/80254); [AppleVis 88510](https://www.applevis.com/comment/88510)
- **[OFFICIAL] Goethe-Institut provides accessible interactive practice sets**, which signals that exam candidates with disabilities are an expected group. — [Goethe B1](https://www.goethe.de/ins/si/de/m/spr/prf/gzb1.html)

### Inferences
- Papo needs RTL (Arabic) and LTR (German) mixed layouts that work with VoiceOver and TalkBack, labelled controls, progress shown by text as well as colour, captions and transcripts on every AI voice turn, adjustable speech rate, and downloadable lessons and mock-exam audio for low-bandwidth regions.

### Gaps
- I found no quantitative data on offline-mode demand among language-app users or in MENA markets, no official Duolingo accessibility statement, and no dyslexia-specific evidence.

---

## 7. Duolingo weaknesses competitors exploit, and positioning lessons

### Takeaway
Duolingo's evidence for real conversation is weak and company-produced. Its 2025 "AI-first" announcement caused a public backlash, and its free tier is constrained by the energy system. Competitors position on **real speaking, human teachers and measurable proficiency gains**. Duolingo nonetheless remains the largest language app.

### Cited Findings
- **[INDEPENDENT] Thin evidence for conversation:** Duolingo's speaking study used scripted Versant items. Syntheses describe the app as a supplement, not a standalone path to conversation. — [Cambridge Core](https://www.cambridge.org/core/product/68C0E7E296669798089C84CDC7F3BB9E/core-reader); [Consensus synthesis](https://consensus.app/questions/duolingo-effectiveness-for-language-learning/); [CALL-EJ review of in-house reports](https://callej.org/index.php/journal/article/download/419/347/1013)
- **[Press] AI-first backlash (spring 2025):** CEO Luis von Ahn's "AI-first" memo led users to pledge to quit and abandon streaks. Von Ahn called the reaction a "misunderstanding" but confirmed the company would rely on AI for content previously made by contractors. — [The 74](https://www.the74million.org/article/as-duolingo-turns-to-ai-some-users-say-language-app-has-joined-the-dark-side/); [Fast Company](https://www.fastcompany.com/91338068); [Latin Times](https://www.latintimes.com/duolingo-flooded-pledges-quit-app-following-decision-replace-contractors-ai-that-owl-dead-582106)
- **[Press, low-authority] Energy system (July 2025):** free users reportedly get 25 energy points that deplete with every exercise, even correct ones. Reported DAU growth slowed to 40% year over year in Q2 2025. These are unverified claims. — [unanswered.io](https://unanswered.io/guide/why-are-people-leaving-duolingo)
- **[Press] Counterpoint:** a year after the backlash, Duolingo remains the number one language app, with over 50 million daily active users. Its stock was down about 80% from its May 2025 peak ($540) as of April 2026. — [GH Falcon](https://ghfalcon.com/21674/showcase/how-duolingo-is-doing-after-its-ai-first-backlash-and-what-it-tells-us/); [WebProNews](https://www.webpronews.com/duolingos-ai-shift-sparks-backlash-user-exodus-despite-revenue-growth)
- **[Press] Users leaving for practical reasons.** — [BGR](https://www.bgr.com/2201827/reasons-why-people-ditch-duolingo/)
- **[COMPANY-commissioned] Preply positions directly against "self-learning apps"** on confidence and CEFR progress. — [Preply vs self-learning apps](https://preply.com/en/blog/preply-vs-self-learning-apps)

### Inferences
- Positioning for Papo: **"Real German for real life and the Goethe exam: AI practice + human teachers + measurable progress, explained in Arabic."** The human-teacher element also answers the backlash against replacing people with AI. AI should be framed as giving more speaking time, not as a replacement for teachers.
- Avoid the patterns users resent: practice limited by energy or hearts, surprise billing, and opaque cancellation (both Duolingo and Praktika are criticized for these).

### Gaps
- I did not verify the energy-system details or DAU figures against Duolingo's shareholder letters.
- I did not verify whether Duolingo currently offers a German course taught from Arabic. This matters for positioning and should be checked against Duolingo's course list.

---

## 8. Concrete rules for Papo (synthesis)

### Takeaway
These rules translate the evidence above into design rules. Each rule traces back to the findings in sections 1–7. Where a rule rests on inference rather than direct evidence, it is marked (inference).

### Cited Findings (evidence basis for the rules)
- Anxiety reduction from non-judgmental virtual interlocutors — [ReCALL 2025 meta-analysis](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/31847710516602398819C5E594038E7B/S0958344025100268a.pdf/dialogue-based-computer-assisted-language-learning-systems-for-second-language-speaking-development-a-three-level-meta-analysis.pdf)
- Prompts outperform recasts; explicit feedback has larger immediate effects, implicit feedback more durable ones — [Lyster & Saito 2010](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1); [Li 2010](https://escholarship.mcgill.ca/downloads/6w924g64b)
- LLM over-correction and hallucination — [Lin 2024](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11524451/); [arXiv 2307.03972](https://arxiv.org/html/2307.03972v2); proficiency-conditioned correction reduces over-correction — [Zeng et al. 2024](https://arxiv.org/abs/2403.05493v2)
- ASR may diverge from human judgment for individual speakers — [Inceoglu et al. 2023](https://www.cambridge.org/core/journals/recall/article/assessment-of-l2-intelligibility-comparing-l1-listeners-and-automatic-speech-recognition/7E499AD990383AC65A9688BB5BE17887); disfluency handling varies — [McGuire 2025](https://arxiv.org/abs/2503.06924v2)
- Competitor complaints: repetitive scenarios, no memory, billing — [LanguaTalk](https://languatalk.com/blog/speak-app-review/); [Trustpilot Praktika](https://www.trustpilot.com/review/praktika.ai?page=5)
- Group class norm at most 6; blended learning works when integrated — [Babbel Live](https://babbel.com/live); [JCAL 2022](https://www.infona.pl/resource/bwmeta1.element.wiley-jcal-v-38-i-5-jcal12697)
- Goethe pass mark of 60%, Modellsatz format — [Goethe Modellsatz](https://www.goethe.de/pro/relaunch/prf/materialien/B1/b1_modellsatz_erwachsene.pdf); predicted-range approach — [Magoosh](https://magoosh.com/ielts/predicting-ielts-score)

### Inferences (the rules)

**A. AI tutor persona**
1. One consistent, warm, patient German-speaking persona (with optional Arabic-speaking "coach" explanations), clearly labelled as AI. It never claims to be human.
2. **Persistent learner memory:** level, mistakes that keep recurring, interests, exam date, and goals from the last class. It opens each call by referring to them (this addresses the Praktika "no memory" complaint).
3. Level-adapted speech: slower speech rate and simpler vocabulary at A1–A2, natural speed at B2+. The learner can always use a "slower / repeat / show text / translate to Arabic" control (inference, from comprehensible-input principles).
4. Explicit low-stakes framing: "mistakes are expected here; nothing is graded in free practice." This is meant to capture the anxiety-reduction effect.

**B. Correction policy**
5. **During conversation:** do not interrupt for small errors. Use brief recasts at most once per turn, and only for errors that block meaning or match the learner's current target structure.
6. **After conversation:** an explicit review of the top 3 errors, using **prompts first** (ask the learner to self-correct), then the correct form, a short rule explanation in Arabic, and one example. Errors are tagged and scheduled for spaced review.
7. **Calibrate correction to level** (Zeng et al.): A1 learners get only high-impact errors such as verb position and articles in fixed phrases. B1+ learners get case, word order in subordinate clauses and register.
8. **Explicit mode for exam prep:** in Goethe simulations, corrections are explicit and scored against the official criteria (task completion, coherence, vocabulary, grammar, pronunciation).

**C. Safety and accuracy guardrails**
9. **Minimal-edit rule:** only correct what is wrong. Never rewrite for style (this prevents over-correction and changed meaning). Show the original and the correction side by side, with the difference highlighted.
10. **Verification layer:** run every correction through a second check (a rule-based German grammar checker or a second LLM pass). If the two disagree, show "possible issue" rather than asserting an error.
11. **ASR confidence gating:** if transcription confidence is low, ask the learner to confirm or repeat. Do not correct grammar or pronunciation on a low-confidence transcript. Treat fillers and disfluencies as normal, not as errors.
12. Pronunciation scores are labelled as estimates. Periodically spot-check them with human teachers, and evaluate ASR specifically on Arabic-L1 German speech before launch (no published data exists).
13. Grammar explanations come from a vetted, teacher-reviewed reference bank (in Arabic and German), not freely generated text. Generated explanations must cite the bank's rule.
14. Content safety: age-appropriate filters, no sensitive personal data in prompts, refuse off-topic harmful requests, and a "report a wrong correction" button feeding a teacher review queue.

**D. Scenario design**
15. Scenarios come from real Arabic-speaker migration and study contexts: Ausländerbehörde, Jobcenter, WG viewing, doctor's appointment, job interview, university enrolment, Goethe Sprechen tasks.
16. Each scenario has a CEFR level, a communicative goal, 3–5 success criteria (shown before the call), optional hints, and **difficulty that increases within the scenario family** (A2 "book a doctor's appointment", then B1 "describe symptoms and negotiate a time", then B2 "complain about a billing error"). This addresses Speak's "scenarios don't grow" complaint.
17. Call length scales with level: micro-calls of 1–2 minutes at A1 (similar to Duolingo), 5–10 minutes at B1+, and exam-length simulations for Goethe.

**E. Live-class integration (blended)**
18. Groups of at most 6 learners (industry norm), with each class having **AI pre-work** (vocabulary and scenario rehearsal the day before) and **AI follow-up** (the teacher tags 2–3 focus errors that the AI tutor then drills).
19. Teachers get a dashboard with each learner's recurring AI-practice errors, so class time goes to interaction, pragmatics and pronunciation that the AI handles poorly.
20. Frame AI as giving more speaking time between classes, not as a replacement for teachers (positioning against the Duolingo backlash).

**F. Progress dashboard**
21. Show a separate CEFR estimate for each skill (Hören, Lesen, Schreiben, Sprechen) with a range, plus graded can-do statements in Arabic and German ("with help / independently").
22. Show speaking-specific metrics: minutes spoken, words per minute, recurring errors resolved, scenarios mastered. Never show progress by colour alone (accessibility).
23. Validate the estimates periodically with rubric-scored speaking tasks rated by teachers, and do not rely on self-reported confidence (ELSA finding).

**G. Exam-readiness UX**
24. Offer full timed mock exams in the official Goethe Modellsatz format (task types, item counts, timings), with per-module scores compared against the 60% pass mark.
25. Show a readiness range per module ("Sprechen: 55–65%, ~2 weeks of practice to safe zone"), a countdown to the exam date, and a weakest-module plan. Calibrate the readiness model against users' self-reported real results, and disclose that it is an estimate.
26. Never claim Goethe-Institut endorsement. Publish pass-rate claims only when they are based on verified results and state the sample size.

**H. Trust and accessibility**
27. Transparent billing: a reminder before a trial converts, one-tap cancel, no energy or hearts that limit speaking practice.
28. Mixed RTL/LTR layouts that work with screen readers, captions and transcripts on every voice turn, and offline download of lessons and mock-exam audio.

### Gaps
- The rules are not validated for Papo's population. Papo should A/B test correction timing and run a pre/post speaking study with independent raters to produce its own outcome evidence.

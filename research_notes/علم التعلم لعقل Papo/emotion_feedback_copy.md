# Emotion, Feedback Tone, Microcopy and Notifications in a Language-Learning App

Evidence labels used throughout:
- **[PR-verified]**: peer-reviewed; key figure confirmed this session from the abstract or a summary page (linked).
- **[PR-biblio]**: peer-reviewed and real (DOI given), but the figure comes from the researcher's bibliographic knowledge and was **not re-fetched this session**. The writer should spot-check these before quoting exact numbers.
- **[Industry]**: company research blog, vendor survey or practitioner guidance (e.g., NN/g, Braze, Localytics). Not peer-reviewed.

---

## 1. Foreign language anxiety, enjoyment, willingness to communicate, and design for speaking (AI and live classes)

### Takeaway
Anxiety has a reliable, medium-sized negative link to L2 achievement (r = -.36, about 13% of variance). Enjoyment is a separate positive emotion that is more teacher- and context-dependent, so it is what design can move most. AI speaking practice reliably lowers *fear of negative evaluation*. Evidence that it lowers anxiety overall is mixed. The design goal is "reduce evaluation threat, raise enjoyment," not "remove all difficulty."

### Cited Findings
- **[PR-verified]** Teimouri, Goetze & Plonsky (2019), *Studies in Second Language Acquisition* 41(2), 363–387. Mean r = -.36 between L2 anxiety and achievement, from 97 reports, 105 samples, N = 19,933, 23 countries, 216 effect sizes. Effects varied by achievement measure, educational level, target language and anxiety type. An erratum added one missing reference and did not change the results. — [NAU record](https://experts.nau.edu/en/publications/second-language-anxiety-and-achievement/); [Erratum](https://core-prod.cambridgecore.org/core/services/aop-cambridge-core/content/view/1726B408D549071AC135A1FE53AFA918/S0272263119000445a.pdf/second_language_anxiety_and_achievement_a_metaanalysis_erratum.pdf)
- **[PR-verified]** Botes, Dewaele & Greiff (2020) meta-analysis. Foreign language classroom anxiety correlates with general academic achievement at r = -.39, consistent with Teimouri et al. — [Botes et al. 2020 PDF](https://orbilu.uni.lu/bitstream/10993/64129/1/FLCA_Meta_Analysis_Botes_Dewaele_Greiff_2020.pdf)
- **[PR-biblio]** Horwitz, Horwitz & Cope (1986), "Foreign Language Classroom Anxiety," *Modern Language Journal* 70(2), 125–132 (DOI 10.2307/327317). They framed FLCA as three related components: communication apprehension, test anxiety and fear of negative evaluation, and introduced the 33-item FLCAS. — [DOI](https://doi.org/10.2307/327317)
- **[PR-verified]** Dewaele & MacIntyre (2014), "The two faces of Janus? Anxiety and enjoyment in the foreign language classroom," *SSLLT* 4(2), 237–274. N = 1,746 learners worldwide. Enjoyment (FLE) was significantly higher than anxiety (FLCA). Learners' accounts of enjoyable episodes pointed to teachers' professional and emotional skills and a supportive peer group. Female participants reported both more FLE and more FLCA. — [AMU repository](https://repozytorium.amu.edu.pl/items/c1817395-173d-4a21-b9aa-d1f20da61a33); [DOAJ](https://doaj.org/article/6d2fcff17ef14c5693196abe533f9860)
- **[PR-verified, secondary note]** Later work by Dewaele reports that FLE is more teacher-dependent and FLCA more stable across teachers. This is a separate paper, not the 2014 one. — [summary in search of AMU/UCL records](https://discovery-pp.ucl.ac.uk/10066029/1/18216.pdf)
- **[PR-biblio]** MacIntyre, Clément, Dörnyei & Noels (1998), "Conceptualizing willingness to communicate in a L2," *MLJ* 82(4), 545–562. The pyramid model makes WTC the immediate antecedent of L2 use, driven by situational self-confidence: low anxiety plus perceived competence. — [DOI](https://doi.org/10.1111/j.1540-4781.1998.tb05543.x)
- **[PR-verified, 2021 case study, Egypt]** El Shazly (2021): AI chatbot practice with 48 Egyptian EFL students improved linguistic output, but "learners' speech-related anxieties were not reduced." — [El Shazly 2021 PDF](https://researchgate.net/profile/Reham-El-Shazly/publication/348624294_Effects_of_artificial_intelligence_on_English_speaking_anxiety_and_speaking_performance_A_case_study/links/6229c2cf84ce8e5b4d15167d/Effects-of-artificial-intelligence-on-English-speaking-anxiety-and-speaking-performance-A-case-study.pdf)
- **[Thesis, 2025, Taiwan]** Ong (NCCU): chatbot interaction reduced speaking anxiety, most of all *fear of negative evaluation*. More anthropomorphic chatbots raised trust, which raised WTC, but trust did not directly lower anxiety. — [NCCU record](https://nccur.lib.nccu.edu.tw/handle/140.119/158726)
- **[PR-verified, 2026]** In an SEM study of 350 Chinese undergraduates practising speaking with GenAI, grit had the strongest effect on WTC with GenAI. Speaking enjoyment and anxiety had "comparatively modest" effects. — [PMC12883774](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12883774/)
- **[PR, metadata only]** Kim & Su (2024, *System*) studied a chatbot's effect on Korean learners' WTC. I did not read the full text. — (surfaced in search; no figures verified)

### Inferences
- An AI conversation partner's biggest affective advantage is that it is non-judging. Copy should make this explicit: "No one is listening but you and Papo. Mistakes here are private." The risk sits in live classes and any feature where peers or teachers hear the learner.
- Anxiety is partly a stable trait, while enjoyment is situational, and from the evidence above more teacher/context-dependent. So investing in enjoyment (humour, choice, personally relevant topics, warm tutor persona) is likely to pay off more than trying to "fix" anxiety.
- The El Shazly null result suggests chatbots don't lower anxiety automatically. Explicit safety signalling and graduated exposure are probably needed: listen, then repeat, then guided reply, then free reply, then live class.
- For live classes: let learners rehearse with AI before a live slot, allow camera-off and text-chat fallback, avoid public cold-calling, and offer a warm-up turn. These are inferences from the components of WTC and FLCA, not tested app features.

### Gaps
- No meta-analysis yet quantifies the effect of AI speaking practice on FLSA. The primary studies are small and mixed.
- I did not verify FLE–achievement meta-analytic correlations this session. Botes, Dewaele & Greiff have a 2022 FLE meta-analysis, but its figures were not checked.

---

## 2. Feedback tone and error framing

### Takeaway
Feedback helps on average (d ≈ .41), but it *hurts* performance in roughly a third of cases, especially when it pulls attention toward the self ("you're bad / smart") and away from the task. Praise and correction should target the process and the next step. Growth-mindset messaging has tiny average effects and should be treated as seasoning, not a strategy. Treating errors as normal and informative (error-management training) improves transfer.

### Cited Findings
- **[PR-verified]** Kluger & DeNisi (1996), *Psychological Bulletin* 119(2), 254–284. Mean d = .41 across 607 effect sizes (23,663 observations). Feedback interventions *reduced* performance in more than one third of cases (one secondary reading puts it at over 38% negative). Effectiveness drops "as attention moves up the hierarchy closer to the self and away from the task." — [HUJI record](https://cris.huji.ac.il/en/publications/the-effects-of-feedback-interventions-on-performance-a-historical/); [OU blog summary](https://www.open.ac.uk/blogs/SallyJordan/?p=267)
- **[PR-biblio]** Hattie & Timperley (2007), "The Power of Feedback," *Review of Educational Research* 77(1), 81–112. Effective feedback answers three questions: Where am I going? (feed up), How am I going? (feed back), Where to next? (feed forward). It works at four levels (task, process, self-regulation, self). Self-level praise ("good girl") is the least effective. — [DOI](https://doi.org/10.3102/003465430298487)
- **[PR-biblio]** Mueller & Dweck (1998), *JPSP* 75(1), 33–52. Across six studies, children praised for intelligence after success chose easier tasks, persisted less, enjoyed tasks less and performed worse after a failure than children praised for effort. Some later replications are weaker. — [DOI](https://doi.org/10.1037/0022-3514.75.1.33)
- **[PR-verified]** Sisk, Burgoyne, Sun, Butler & Macnamara (2018), *Psychological Science*. Meta-analysis 1 (273 studies, N = 365,915): mindset–achievement link d ≈ .08 ("tiny"). Meta-analysis 2 (43 studies, N = 57,155): intervention effects were weak overall, with some benefit for low-SES or high-risk students. — [PubMed 29505339](https://pubmed.ncbi.nlm.nih.gov/29505339/); [EdSurge summary](https://edsurge.com/news/2018-05-29-believe-and-you-can-achieve-researchers-find-limited-gains-from-growth-mindset-interventions)
- **[PR-verified]** A 2023 *Psychological Bulletin* meta-analysis of mindset interventions found d̄ = 0.05 [0.02, 0.09], non-significant after correcting for publication bias. — [PubMed 36326645](https://pubmed.ncbi.nlm.nih.gov/36326645/)
- **[PR-biblio]** Yeager et al. (2019), *Nature* 573, 364–369. A US national RCT with about 12,000 9th graders found a short online growth-mindset intervention raised GPA among lower-achieving students by about 0.10 grade points, with effects depending on school peer norms. — [DOI](https://doi.org/10.1038/s41586-019-1466-y)
- **[PR-verified]** Keith & Frese (2008), *Journal of Applied Psychology* 93, 59–69. Error-management training vs. error-avoidant training across 24 studies (N = 2,183): overall d = 0.44, transfer performance d = 0.56. Active exploration and explicit *error encouragement* were the effective ingredients. — [TU Darmstadt preprint](https://www.humanw.tu-darmstadt.de/media/orgpsy/preversioneffectivenessoferrormanagement.pdf); [Leuphana record](https://fis.leuphana.de/de/publications/effectiveness-of-error-management-training-a-meta-analysis/)
- **[PR-verified]** Li (2010), *Language Learning* 60(2), 309–365. Corrective feedback in SLA, 33 studies: medium overall effect, maintained over time. Implicit CF held up better at delayed posttest than explicit CF. Lab effects were larger than classroom effects. (I could not verify the exact d this session.) — [Auckland record](https://researchspace.auckland.ac.nz/handle/2292/24985?show=full)
- **[PR-verified]** Lyster & Saito (2010), *SSLA* 32, 265–302. Meta-analysis of 15 classroom CF studies (N = 827) comparing recasts, prompts and explicit correction. Per the published abstract (figures not re-checked here), prompts tended to outperform recasts, and younger learners benefited more. — [McGill eScholarship](https://escholarship.mcgill.ca/downloads/6w924g64b)

### Inferences
- **Wording rule:** describe the task, not the person. Write "The verb goes at the end here," not "You're wrong." Write "You used the past tense correctly three times," not "You're a natural."
- **Correction structure** (Hattie & Timperley plus prompts-over-recasts): (1) acknowledge what worked; (2) give a prompt or hint first so the learner can self-repair; (3) model the answer only if the self-repair fails; (4) give one next step. Avoid stacking several corrections on a single speaking turn, since the self-focus and overload risk is the Kluger & DeNisi warning.
- **Error framing:** "Mistakes are how Papo learns what to teach you next" fits the error-encouragement element of EMT. Use it once, at onboarding and before speaking tasks. Don't repeat it as a slogan.
- Don't build a "growth mindset module." The effects are near zero on average. Process praise in moment-to-moment feedback carries the useful part of the idea.

### Gaps
- No study found that directly A/B-tests correction wording inside a language app on retention or learning.
- Exact CF effect sizes for prompts vs. recasts were not verified this session.

---

## 3. Microcopy and UX writing: autonomy-supportive language, framing, social proof, cognitive load, RTL/Arabic, dialect

### Takeaway
Self-determination research supports autonomy-supportive wording ("you can," "when you're ready," with reasons given) over controlling wording ("you must," "should," guilt). Rewards experienced as controlling undermine intrinsic motivation, while informational positive feedback supports it. The direct evidence for Egyptian Arabic vs. MSA in UI is thin: one banking-chatbot study found dialect changed what drove adoption. Warmth in chatbots predicts trust.

### Cited Findings
- **[PR-biblio]** Deci, Koestner & Ryan (1999), *Psychological Bulletin* 125(6), 627–668. Meta-analysis of 128 experiments: expected, tangible, engagement- or performance-contingent rewards *undermine* free-choice intrinsic motivation. Positive verbal feedback *enhances* it, unless it is delivered in a controlling way. — [DOI](https://doi.org/10.1037/0033-2909.125.6.627)
- **[PR-biblio]** Vansteenkiste, Simons, Lens, Sheldon & Deci (2004), *JPSP* 87(2), 246–260. The same learning text framed with autonomy-supportive language ("you can," "you might") vs. controlling language ("you should," "you have to") produced deeper processing, better test performance and more persistence in the autonomy-supportive condition. — [DOI](https://doi.org/10.1037/0022-3514.87.2.246)
- **[PR-biblio]** Sailer & Homner (2020), *Educational Psychology Review* 32, 77–112. Gamification in education had small positive effects: cognitive g ≈ .49, motivational g ≈ .36, behavioural g ≈ .25. The motivational and behavioural effects were less stable across study quality, and game fiction and social interaction acted as moderators. — [DOI](https://doi.org/10.1007/s10648-019-09498-w)
- **[PR-verified]** Bank-chatbot study, *Heliyon* (Oct 2023), N = 429: adoption differed significantly between MSA and Arabic-dialect conditions, and effort expectancy predicted adoption *only* in the dialect condition. The abstract does not say which dialect was tested. **Correction (2026-11-23, full text read):** the authors concluded that users preferred MSA (Fusha) for the bank chatbot; dialect only lowered perceived effort. See `research_notes/أساسات Papo/09_arabic_dialect.md`. — [DOAJ](https://doaj.org/article/36b34ddb1e77478892f3053d7d050d02)
- **[PR-verified]** A review of Arabic educational chatbots found almost all use MSA, with one supporting Classical Arabic and one a Saudi dialect. Dialect-speaking tutors are a gap in the market. — [arXiv 2509.04066](https://arxiv.org/pdf/2509.04066)
- **[PR-verified]** Chatbot warmth, competence and social presence each positively predict consumer trust (N = 303). Warmth is conveyed partly through linguistic style and sensitivity to user emotion. — [Frontiers in Social Psychology 2024](https://www.frontiersin.org/journals/social-psychology/articles/10.3389/frsps.2024.1396533/full)
- **[PR-verified, 2026]** In human–AI interaction, warmth is linked to affective trust and competence to performance trust. Perceived human-likeness depends more on clarity, consistency and precision than on warmth. — [arXiv 2602.17850](https://arxiv.org/html/2602.17850v1)
- **[Industry, NN/g]** NN/g's push-notification guidance: notifications should be timely, relevant and actionable, and users should be able to control them. — [NN/g push notifications](https://www.nngroup.com/articles/push-notification/)

### Inferences
- **For an Egyptian audience:** use Egyptian colloquial for the tutor's voice, encouragement and small talk (warmth, lower effort). Keep MSA or clear neutral Arabic for instructional and legal text and for anything that must read as authoritative (competence). Pair dialect warmth with very clear, consistent wording, since the 2026 study links clarity to human-likeness and trust. This is an inference. Nobody has tested Egyptian vs. MSA in an education app.
- **Loss vs. gain framing:** loss framing ("You'll lose your streak!") is the mechanism behind streak anxiety. Use it at most as neutral information ("Your streak is at 12 days; a 2-minute lesson keeps it"), never as a threat. This is an inference from SDT's controlling-language findings. I did not verify a direct loss-framing study in edtech.
- **Social proof:** I did not verify any edtech-specific evidence this session. Use it sparingly and truthfully ("Most learners at your level find this hard"), which also normalises difficulty and lowers evaluation threat.
- **Cognitive load:** one message, one idea, one action. Put the action first. Write in short Arabic sentences. In RTL, mirror directional icons and progress bars, and keep embedded Latin-script L2 text left-to-right inside the bubble.

### Gaps
- I found no peer-reviewed study on Egyptian Arabic vs. MSA UI copy for trust or warmth, or on RTL microcopy readability specifically.
- I didn't fetch Fogg's Behaviour Model (Fogg 2009, Persuasive 2009) this session. It is commonly cited as B = MAP: behaviour happens when motivation, ability and a prompt converge.

---

## 4. Push notifications: frequency, timing, personalisation, tone, fatigue

### Takeaway
Notifications work at the margin. Duolingo's best-in-class bandit system produced about +0.5% DAU and +2% new-user retention over a strong baseline. Novelty wears off, so repeating the same message decays. More notifications raise annoyance and opt-out, especially for new users.

### Cited Findings
- **[PR-verified]** Yancey & Settles (2020), "A Sleeping, Recovering Bandit Algorithm for Optimizing Recurring Notifications," KDD '20. The Recovering Difference Softmax algorithm optimised millions of daily Duolingo reminders. It handles the *novelty effect* (new templates convert better at first, then decay) and *conditional eligibility* (e.g., streak templates only for users with a 3+ day streak). It uses a recency penalty that decays exponentially, like memory. Duolingo released 200M notification examples over 35 days. — [Paper PDF](https://research.duolingo.com/papers/yancey.kdd20.pdf); [Papers with Code](https://paperswithcode.com/paper/a-sleeping-recovering-bandit-algorithm-for); [Duolingo Research](https://research.duolingo.com/)
- **[Secondary, figure from abstract/third parties]** Reported gains: **+0.5% total DAU and +2% new-user retention** vs. a strong baseline. I could not verify this against the full PDF text this session. — [Eugene Yan summary](https://eugeneyan.com/writing/push/); [Vicki Boykis newsletter](https://vicki.substack.com/p/duo-the-push-and-the-bandits)
- **[Industry]** Duolingo's own blog: brand-new notifications are "especially convincing," but the novelty wears off, and a standard bandit would overuse the winner. — [Duolingo blog](https://blog.duolingo.com/hi-its-duo-the-ai-behind-the-meme/)
- **[PR-verified]** Pielot et al. (MobileHCI 2018) analysed 794,525 notifications from 278 users, modelling a "seen time" and a "decision time." Engagement depends on context. — [Pielot MobileHCI18 PDF](https://www.interruptions.net/literature/Pielot-MobileHCI18.pdf)
- **[PR-verified, cited]** Mehrotra et al. (2016, CHI): users react positively to notifications, but the more they receive the more annoying they find them. Users receive up to about 100 notifications a day. — cited in [Wohllebe 2021, Innovative Marketing](https://businessperspectives.org/images/pdf/applications/publishing/templates/article/assets/15070/IM_2021_02_Wohllebe.pdf)
- **[PR, arXiv]** Pielot & Rello, "Productive, Anxious, Lonely – 24 Hours Without Push Notifications": users rarely change notification settings, and removing notifications raised productivity but also anxiety and feelings of disconnection. — [arXiv 1612.02314](https://arxiv.org/pdf/1612.02314)
- **[PR-biblio]** Kushlev, Proulx & Dunn (2016), CHI, "'Silence Your Phones'": in a two-week within-subjects field experiment, more phone notifications led to more inattention and hyperactivity symptoms. — [DOI](https://doi.org/10.1145/2858036.2858359)
- **[Industry, self-report]** Localytics 2017 survey (N = 1,000 US): 10% would disable an app's notifications at 1 per week, and 37% at 2–5 per week. — [MarketingProfs chart](https://www.marketingprofs.com/charts/2018/33486/how-many-mobile-push-notifications-are-too-many)
- **[Industry]** SmartNews: higher push frequency lifts short-term engagement but raises churn, uninstalls and push opt-outs. The effect is strongest for new users. — [SmartNews Medium](https://medium.com/smartnews-inc/optimizing-push-frequency-for-new-users-5db5e04d76df); [Braze on opt-outs](https://www.braze.com/resources/articles/opt-out-of-push-notifications-why-users-do-it)

### Inferences
- Rotate many templates and penalise recently used ones. Personalise the time to the learner's usual study time. The marginal gain from clever copy is small (about 0.5% DAU), so don't trade trust for it.
- Guilt and "sad owl" tones may pass short-term A/B tests but carry hidden costs: opt-outs, uninstalls, brand resentment and controlling-language motivation effects. I found no peer-reviewed data that isolates guilt-tone effects, so this is an inference from SDT plus the opt-out data.

### Gaps
- No peer-reviewed study found that compares guilt vs. encouraging reminder wording on uninstall rates.
- The Mehrotra 2016 CHI original was not fetched. Its finding is cited via a secondary paper.

---

## 5. Mascots, pedagogical agents and emotional design

### Takeaway
Pedagogical agents give a small positive learning benefit, larger for K-12, and agents that communicate via on-screen text did better than those using narration. Emotional design (faces, pleasant colours) improves retention (d ≈ .39) and comprehension (d ≈ .32). Mascots help when they carry the feedback and the warmth, and hurt when they add animation unrelated to the task.

### Cited Findings
- **[PR-verified]** Schroeder, Adesope & Gilbert (2013), *Journal of Educational Computing Research* 49(1), 1–39. 43 studies, N = 3,088: small but significant positive effect on learning. Larger for K-12 than post-secondary. On-screen-text agents beat narration agents. (Overall g ≈ 0.19 from bibliographic memory, not confirmed this session.) — [WSU record](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/How-Effective-are-Pedagogical-Agents-for/99900601056901842)
- **[PR-verified]** Brom, Stárková & D'Mello (2018), *Educational Research Review*. 33 samples, N = 2,924. Anthropomorphic faces and pleasant colours in multimedia: retention d+ = .387 (k = 18), comprehension d+ = .317 (k = 14). Results differed for children vs. older learners. — [Authors' manuscript](https://artemis.ms.mff.cuni.cz/main/papers/emodesign_manuscript_1rev_180928_FINAL_norev.pdf)
- **[PR-verified]** Wong & Adesope (2021) replicated and extended Brom et al. with newer studies, with outcomes including intrinsic motivation and liking/enjoyment. — [IFP NYU abstract](https://ifp.nyu.edu/2020/journal-article-abstracts/s10648-020-09545-x/)
- **[PR-biblio]** Plass, Heidig, Hayward, Homer & Um (2014), *Learning and Instruction* 29, 128–140. Round, face-like shapes and warm colours induced positive emotion and improved comprehension and transfer. — [DOI](https://doi.org/10.1016/j.learninstruc.2013.02.006)
- **[Thesis, 2025]** More anthropomorphic chatbots raised learner trust, and through it WTC. — [NCCU](https://nccur.lib.nccu.edu.tw/handle/140.119/158726)

### Inferences
- The mascot should be the *voice* of feedback (warm, brief, process-focused), not a separate entertainment layer.
- Animations should be short and skippable, and should never compete with content shown at the same time (seductive-detail and split-attention logic).
- Adults (Papo's likely audience) benefit less than children, so tone the mascot down for adult learners and offer a "minimal" mode.

### Gaps
- No data found on mascot *guilt* behaviour (e.g., "sad Duo") and its effect on learning or affect.

---

## 6. Celebrations, rewards and "too much game"

### Takeaway
Gamification has small-to-moderate positive effects on average, and expected tangible rewards can undermine intrinsic motivation. Celebrations should be informational ("You can now order food in Arabic"), occasional and fast. Constant confetti is a cost in time and attention.

### Cited Findings
- **[PR-biblio]** Sailer & Homner (2020): see §3 for figures. The behavioural and motivational effects were less robust in high-rigour studies. — [DOI](https://doi.org/10.1007/s10648-019-09498-w)
- **[PR-biblio]** Deci, Koestner & Ryan (1999): see §3. Performance-contingent expected rewards undermine intrinsic motivation, while informational positive feedback supports it. — [DOI](https://doi.org/10.1037/0033-2909.125.6.627)
- **[PR-verified]** Kluger & DeNisi (1996): feedback that shifts attention to the self lowers effectiveness. Over-the-top person-focused celebration ("You're a genius!") fits this risk. — [HUJI](https://cris.huji.ac.il/en/publications/the-effects-of-feedback-interventions-on-performance-a-historical/)

### Inferences
- Tie celebrations to real competence milestones (can-do statements). Keep routine lesson-complete feedback to 1.5 seconds or less, and allow tap-to-skip.
- Escalate the celebration only for rare events (first real conversation, a level completed).

### Gaps
- No peer-reviewed measurement found of celebration duration vs. retention or annoyance in language apps. User complaints about "too much game" are anecdotal, and I did not collect them this session.

---

## 7. Ethical persuasion and dark patterns

### Takeaway
Guilt-tripping, confirmshaming, false urgency and nagging are catalogued dark patterns. Streak-loss threats and "your mascot is sad" messages fall in the nagging and confirmshaming families.

### Cited Findings
- **[PR-biblio]** Gray, Kou, Battles, Hoggatt & Toombs (2018), "The Dark (Patterns) Side of UX Design," CHI '18. Their taxonomy includes *nagging*, *obstruction*, *sneaking*, *interface interference* and *forced action*. — [DOI](https://doi.org/10.1145/3173574.3174108)
- **[PR-biblio]** Mathur et al. (2019), "Dark Patterns at Scale," CSCW. They found dark patterns, including confirmshaming, urgency and scarcity, on about 11% of about 11K shopping sites. — [DOI](https://doi.org/10.1145/3359183)
- **[Industry, NN/g]** Users should be able to control notification types and frequency. — [NN/g](https://www.nngroup.com/articles/push-notification/)

### Inferences
- Opt-out copy must be neutral: "Turn off reminders" / "Keep reminders," never "No, I don't want to learn."
- Offer a streak freeze or "rest day" by default. Describe it neutrally, never as a punishment.

### Gaps
- No study found on how dark-pattern notifications specifically affect learning outcomes.

---

## 8. Concrete policies for Papo (derived; each rule cites the evidence above)

### A. Feedback message principles and templates
1. **Task or process, never person** (Kluger & DeNisi; Hattie & Timperley; Mueller & Dweck).
   Correct: «برافو، رتبت الجملة صح المرة دي 👌» (Bravo, you ordered the sentence correctly this time). Banned: "You're so smart" / «إنت عبقري».
2. **Hint first, then the answer** (Lyster & Saito prompts; EMT active exploration). Template: «قريب جدًا! بص على الفعل… تحب تجرب تاني؟» (Very close! Look at the verb… want to try again?) → on the second miss, show the model answer and one short reason.
3. **One correction per speaking turn**, at most two. Batch the rest into an optional end-of-session review (to avoid overload and self-focus).
4. **Normalise errors once, at the moment of risk** (EMT error encouragement): before speaking tasks, «الغلط هنا طبيعي ومفيد — محدش سامعك غيري» (Mistakes here are normal and useful; nobody is listening except me).
5. **Feed forward:** every correction ends with the next step («المرة الجاية جرّب…», "Next time, try…").
6. No red X plus buzzer for speaking. Use a neutral colour and "Let's polish this" framing. Keep red and green for objective drill answers only.
7. **Autonomy-supportive verbs:** "you can / want to try / when you're ready," never "you must / you have to" (Vansteenkiste 2004).

### B. Notification policy
- **Maximum 1 learning reminder per day.** Add at most one transactional notification (live-class start, AI reply) the user opted into. Weekly cap for new users in their first 14 days: 5 (Localytics self-report; SmartNews new-user sensitivity).
- **Timing:** at the learner's habitual study time (learned), default 1 hour before. **Quiet hours 22:00–09:00 local**, and respect Friday prayer time and the Ramadan schedule (inference from context).
- **Back off when ignored:** after 3 ignored reminders, drop to every other day. After 7 days inactive, send one warm "we're here when you're ready" message, then weekly, then stop at 30 days unless the user re-engages.
- **Tone:** encouraging, specific and novel. Rotate at least 15 templates with a recency penalty (Yancey & Settles). Banned: guilt, sad-mascot imagery, loss threats, fake urgency, "last chance," shaming opt-outs (Gray et al. 2018).
- **Content beats nagging:** prefer value-bearing pushes, e.g., «كلمة النهارده: …» (Today's word: …) or "Your AI partner has a new scenario: ordering at a café."
- **Controls:** per-category toggles and a frequency slider in settings, plus a one-tap "snooze a week."

### C. Celebration policy
- Routine lesson complete: 1.5 s or less, skippable, plus one informational line ("+12 new words you can use").
- Mid-level (streak milestones 7/30/100, unit done): 3 s or less, skippable.
- Big moments (first full AI conversation, level/CEFR band, first live class): a full animation is fine, framed as a *competence* statement ("You held a 3-minute conversation in English").
- Never interrupt a flow state mid-lesson to celebrate. Respect reduce-motion settings and offer a global "minimal celebrations" toggle.

### D. Mascot behaviour policy
- The mascot is the **feedback voice**: warm, brief, process-focused, in Egyptian colloquial. Instructional text stays clear and neutral (warmth vs. competence split).
- **Never** sad, angry, guilt-tripping or "disappointed." No mascot in opt-out dialogs.
- Animation must be short and must never compete with content shown at the same time. On-screen text is fine, and text agents beat narration in Schroeder 2013. Offer an adult "minimal mascot" mode (agents help adults less).
- In speaking tasks, the mascot signals safety ("just us here") and celebrates attempts, not only accuracy, to support WTC.

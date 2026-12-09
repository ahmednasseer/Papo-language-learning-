# Motivation, Habit Formation & Gamification Psychology for Long-Term Language Learning Apps

> **Provenance note for the report writer.** Web tools hit a rate limit early in this session. Items marked **[V]** were verified against a search result or snippet this session. Items marked **[K]** are well-known, peer-reviewed citations given from prior knowledge. They link to the DOI or publisher page but were NOT re-fetched this session, so spot-check exact numbers before quoting them as precise. Anything uncertain says so explicitly. No citations were invented. Where I was unsure a paper or number exists, I put it in Gaps instead.

---

## 1. Self-Determination Theory (SDT) and the overjustification effect

### Takeaway
Long-term persistence is predicted by *autonomous* motivation (intrinsic or identified/"I value this"), not by controlled motivation (rewards, pressure, guilt). Expected, tangible, task-contingent rewards reliably undermine intrinsic motivation for interesting tasks. Informational positive feedback (competence feedback) does the opposite. This distinction should govern every reward in the app.

### Cited Findings
- SDT holds that motivation is sustained when three basic needs are met: **autonomy** (volition/choice), **competence** (effectance, optimal challenge, informational feedback) and **relatedness** (connection). Rewards perceived as *controlling* shift the perceived locus of causality outward and undermine intrinsic motivation; rewards perceived as *informational* can support it (Cognitive Evaluation Theory). [K] — [Ryan & Deci 2000, *American Psychologist* 55(1):68–78](https://doi.org/10.1037/0003-066X.55.1.68)
- **Deci, Koestner & Ryan (1999) meta-analysis (128 experiments):** tangible rewards undermined free-choice intrinsic motivation (d ≈ −0.34). Engagement-contingent (d ≈ −0.40) and completion-contingent (d ≈ −0.44) rewards were the most harmful. Performance-contingent rewards were also negative (d ≈ −0.28). **Unexpected** tangible rewards and task-noncontingent rewards did *not* undermine. **Verbal rewards/positive feedback enhanced** intrinsic motivation (d ≈ +0.33 free-choice), although the effect was weaker or negative for children and when the feedback was delivered in a controlling way. [K] — [Deci, Koestner & Ryan 1999, *Psychological Bulletin* 125(6):627–668](https://doi.org/10.1037/0033-2909.125.6.627)
- **Contested:** Cameron & Pierce argued that reward effects on intrinsic motivation are minimal and limited to narrow conditions (e.g., expected, tangible, loosely tied to performance). The debate is unresolved in tone, but both camps agree that *expected tangible rewards for merely doing an interesting task* are the risky case. [K] — [Cameron & Pierce 1994, *Review of Educational Research* 64(3):363–423](https://doi.org/10.3102/00346543064003363); [Cameron, Banko & Pierce 2001, *The Behavior Analyst* 24(1):1–44](https://doi.org/10.1007/BF03392017)
- **Incentives vs intrinsic motivation predict different things:** intrinsic motivation better predicts *quality* of performance, while incentives better predict *quantity*. Intrinsic motivation stays a moderate-to-strong predictor even when incentives are present. [K] — [Cerasoli, Nicklin & Ford 2014, *Psychological Bulletin* 140(4):980–1008](https://doi.org/10.1037/a0035661)
- **SDT in education at scale:** a meta-analysis of ~344 samples (~223k students) found intrinsic motivation and identified regulation positively associated with performance, persistence and well-being. External regulation and amotivation were unrelated or negatively related to persistence and well-being. [K] — [Howard, Bureau, Guay, Chong & Ryan 2021, *Perspectives on Psychological Science* 16(6):1300–1323](https://doi.org/10.1177/1745691620966789)
- **SDT and games:** need satisfaction (competence, autonomy, and relatedness in multiplayer) predicted enjoyment and future play across several game studies. This is the theoretical basis for "need-satisfying" gamification. [K] — [Ryan, Rigby & Przybylski 2006, *Motivation and Emotion* 30:347–363](https://doi.org/10.1007/s11031-006-9051-8)
- **Element-to-need mapping (experiment):** badges, leaderboards and performance graphs increased *competence* need satisfaction and perceived task meaningfulness. Avatars, meaningful stories and teammates increased *relatedness*. No element tested increased *autonomy*. [K] — [Sailer, Hense, Mayr & Mandl 2017, *Computers in Human Behavior* 69:371–380](https://doi.org/10.1016/j.chb.2016.12.033)
- Points, levels and leaderboards increased *performance quantity* (more output) but **did not change intrinsic motivation**, compared with a non-gamified control. [K] — [Mekler, Brühlmann, Tuch & Opwis 2017, *Computers in Human Behavior* 71:525–534](https://doi.org/10.1016/j.chb.2015.08.048)

### Inferences
- XP, gems and chest rewards that are *expected* and *contingent on simply doing lessons* are exactly the reward profile Deci et al. found most undermining. They boost short-run volume (Mekler; Cerasoli) but should not be the main reason to continue over months.
- Informational feedback ("you can now understand 78% of this podcast") is the reward class with positive evidence. Make competence evidence the main "reward".
- Autonomy is the need that gamification serves worst (Sailer 2017), so it needs deliberate design: choice of content, goals, session length and topic.

### Gaps
- No meta-analysis specifically isolates overjustification effects *within language apps*.
- Children vs adults: verbal-reward benefits were weaker for children (Deci et al. 1999). If Papo targets kids, the review needs age-specific evidence.

---

## 2. L2 motivation: Dörnyei's L2 Motivational Self System (L2MSS), meta-analyses, trajectories

### Takeaway
The **ideal L2 self** (a vivid image of oneself as a competent L2 user) is the strongest L2MSS predictor of *intended effort*. Its link to *actual achievement* is much weaker and inconsistent, which is a contested point. L2 motivation fluctuates over time (process and dynamic-systems models), so an app should expect dips and design for them.

### Cited Findings
- L2MSS has three components: **Ideal L2 Self**, **Ought-to L2 Self** (obligations and others' expectations) and **L2 Learning Experience** (motivation from the immediate learning environment). [K] — [Dörnyei 2009, in Dörnyei & Ushioda (eds.), *Motivation, Language Identity and the L2 Self*, Multilingual Matters](https://doi.org/10.21832/9781847691293-003)
- **Al-Hoorie (2018) meta-analysis:** 32 reports, 39 samples, N = 32,078 learners, published in *Studies in Second Language Learning and Teaching* 8(4):721–754. [V] — [Al-Hoorie 2018, SSLLT (publisher page)](https://pressto.amu.edu.pl/index.php/ssllt/article/view/12295); [CEEOL record](https://ceeol.com/search/article-detail?id=727601)
  - One snippet reported the ideal L2 self correlating about **r ≈ .61 with intended effort**. I could not confirm in this session that this figure comes from the 2018 paper. [V, partial] Al-Hoorie's well-known conclusion is that the ideal L2 self and L2 learning experience predict *intended effort* well, but correlations with **actual achievement are weak** (roughly r ≈ .20 range). The ought-to self is weakly related to achievement. [K — verify exact pooled values at doi:10.14746/ssllt.2018.8.4.2]
  - **Contested:** critics note little evidence connecting the L2MSS to attainment. At least one study (Moskovsky et al. 2016) found the ideal L2 self *negatively* predicted achievement. [V] — [search snippet citing Al-Hoorie's later work](https://bibliotekanauki.pl/articles/2143607.pdf)
- Dörnyei & Chan (2013): ideal L2 self correlated with grades r = .42 (Mandarin) vs r = .24 (English). Vision and imagery capacity matter. [V] — [snippet via SSLLT/bibliotekanauki](https://bibliotekanauki.pl/articles/780731.pdf)
- The **Process Model** describes motivation in three phases: pre-actional (choice), actional (executive motivation while doing the task) and post-actional (evaluation). Different motives dominate each phase. [K] — [Dörnyei & Ottó 1998, *Working Papers in Applied Linguistics* 4:43–69 (Thames Valley Univ.)](https://eprints.nottingham.ac.uk/39/)
- **Dynamic and complex-systems view:** motivation fluctuates minute-to-minute and week-to-week in classrooms, and it is shaped by context and task. [K] — [Waninge, Dörnyei & de Bot 2014, *Modern Language Journal* 98(3):704–723](https://doi.org/10.1111/modl.12118)
- **Directed Motivational Currents (DMCs):** intense, sustained motivational surges anchored to a clear vision and goal, with a salient facilitative structure (routines, progress checkpoints) and positive affect. [K] — [Dörnyei, Henry & Muir 2016, *Motivational Currents in Language Learning*, Routledge](https://doi.org/10.4324/9781315772714)
- **MALL attrition:** a six-month longitudinal study of 601 beginners (Spanish/French) tested L2 grit and age as predictors of app attrition. [V] — [NAU Experts record: "L2 grit and age as predictors of attrition in mobile-assisted language learning"](https://experts.nau.edu/en/publications/l2-grit-and-age-as-predictors-of-attrition-in-mobile-assisted-lan/) (I did not retrieve its effect sizes.)

### Inferences
- Onboarding should elicit a concrete *ideal L2 self* scenario ("ordering food in Cairo", "a job interview in German") and revisit it periodically. It is evidence-backed for effort, though weaker for attainment.
- The **L2 Learning Experience** component is what the app directly controls. The quality of the day-to-day experience matters as much as vision.
- Do not lean on the ought-to self (guilt, obligation). It is weakly predictive and aligns with controlled motivation (Section 1).

### Gaps
- Exact pooled ideal-L2-self → achievement r from Al-Hoorie 2018 was not verified this session.
- I found no published longitudinal motivation trajectories spanning A1→B2/C1 in app users.

---

## 3. Flow theory: challenge/skill balance

### Takeaway
Flow occurs when perceived challenge and skill are both high and balanced, with clear goals and immediate feedback. Too-easy tasks drift toward boredom, and too-hard tasks toward anxiety. Language apps tend to fail on the boredom side at intermediate levels.

### Cited Findings
- Flow conditions are clear goals, immediate feedback and a challenge–skill balance. The channel model has anxiety (challenge > skill) and boredom (skill > challenge), and the later 8-channel model adds apathy (both low). [K] — [Csikszentmihalyi 1990, *Flow: The Psychology of Optimal Experience*, Harper & Row](https://www.harpercollins.com/products/flow-mihaly-csikszentmihalyi); [Nakamura & Csikszentmihalyi 2002, in *Handbook of Positive Psychology*](https://doi.org/10.1093/oso/9780195135336.003.0007)
- Flow occurs in foreign-language classrooms and is associated with tasks that have an appropriate challenge, interest, focused attention and perceived control. [K] — [Egbert 2003, *Modern Language Journal* 87(4):499–518](https://doi.org/10.1111/1540-4781.t01-1-00204)
- **Contested or generalised:** an "~85% accuracy" optimal training rate (error ≈ 15.87%) was derived for gradient-descent learners and some perceptual-learning tasks. It is a useful heuristic, but it has not been validated for vocabulary or grammar retention. [K] — [Wilson, Shenhav, Straccia & Cohen 2019, *Nature Communications* 10:4646](https://doi.org/10.1038/s41467-019-12552-4)

### Inferences
- Use adaptive difficulty targeting a high-but-not-perfect success rate (≈80–90% correct) with immediate, specific feedback. Let learners "level up" a session when it is too easy, which is autonomy plus a fix for boredom.
- The intermediate "plateau" (Section 8) is partly a flow failure: the content stays easy-and-repetitive while authentic material is still too hard. The app needs a bridge zone (graded authentic content).

### Gaps
- No meta-analysis of flow → persistence in language apps was found.

---

## 4. Habit formation

### Takeaway
Habits form through context-cued repetition. Automaticity rises asymptotically, with a median of about 66 days and a very wide range (18 to an extrapolated 254 days). A single missed day does not derail it, but inconsistency does. Implementation intentions ("If it's after breakfast, then I do one lesson") have a medium-to-large effect on goal attainment.

### Cited Findings
- **Lally et al. 2010:** 96 participants (82 completed) repeated a self-chosen daily health behaviour in a consistent context for 84 days. Automaticity followed an asymptotic curve. The often-quoted "66 days" is the median time to 95% of asymptote. It ranged from **18 to 254 days**, and the upper values are *model extrapolations* beyond the 84-day observation window. About half of participants had not reached high automaticity by day 84. **Missing one opportunity did not materially affect** habit formation, but highly inconsistent performers failed to form habits. Complex behaviours (e.g., exercise) took longer than simple ones (e.g., drinking water). [V] — [UCL news 2009](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit); [BPS Research Digest](https://bps.org.uk/research-digest/how-form-habit); original: [Lally, van Jaarsveld, Potts & Wardle 2010, *European Journal of Social Psychology* 40(6):998–1009](https://doi.org/10.1002/ejsp.674)
- A 2024 systematic review reported a median habit formation time of roughly 2–5 months, with very wide individual ranges. I could not verify the exact figures this session. [K, unverified] — treat as a Gap.
- **Habit–goal interface:** habits are cued by context (time, place, preceding action) and become partly independent of goals. Stable contexts strengthen them. About 43% of daily behaviours are performed while thinking about something else in the same context (diary study). [K] — [Wood & Neal 2007, *Psychological Review* 114(4):843–863](https://doi.org/10.1037/0033-295X.114.4.843); [Wood, Quinn & Kashy 2002, *JPSP* 83(6):1281–1297](https://doi.org/10.1037/0022-3514.83.6.1281)
- **Implementation intentions meta-analysis:** 94 independent tests, >8,000 participants, **d = 0.65** on goal attainment. Effects held for getting started, staying on track, and disengaging from bad habits. [K] — [Gollwitzer & Sheeran 2006, *Advances in Experimental Social Psychology* 38:69–119](https://doi.org/10.1016/S0065-2601(06)38002-1)
- **Tiny habits / anchoring:** start with a very small behaviour, anchor it to an existing routine ("After I pour coffee…") and celebrate immediately. This is popular and consistent with context-cue theory, but it is a practitioner book and has not been tested as a package in peer-reviewed RCTs. [K] — [Fogg 2019, *Tiny Habits*, Houghton Mifflin Harcourt](https://tinyhabits.com/book/)
- **Cue–routine–reward loop:** a popular framing (Duhigg 2012). The academic analogue is context-cued, reinforced repetition (Wood & Neal 2007, above). Treat Duhigg as non-academic.

### Inferences
- Have the learner pick an **anchor** (an existing daily routine) and a time window at onboarding, phrased as an if–then plan. Remind them at that anchor time rather than at random times.
- Promise realistic timelines ("most people take 2+ months for this to feel automatic"), never "21 days".
- Because one miss does not break habit formation (Lally), the app's streak logic should not treat one miss as catastrophic (Section 5).
- Keep the *minimum viable session* tiny (1–3 minutes) to protect repetition, and let it expand voluntarily.

### Gaps
- No direct evidence was found on *time-of-day consistency* in language apps specifically. Exact figures from the 2024 systematic review could not be verified.

---

## 5. Streaks, loss aversion, the "what-the-hell" effect, the fresh-start effect

### Takeaway
Streaks are among the most effective retention mechanics measured in industry A/B tests (Duolingo). They work through commitment and loss aversion, which is extrinsic and controlled-type pressure. Breaking a streak reliably *reduces* subsequent engagement, so forgiveness mechanics (freezes, repair) and fresh-start framing are essential to keep a break from turning into a lapse.

### Cited Findings
- **Duolingo (official):** separating the *daily goal* from the *streak* (so a streak needs only one lesson per day) raised Day-14 retention by **+3.3%**, overall daily active learners by **+1%**, and the share of new learners on a streak by **+19%**. [V] — [Duolingo Blog, "Improving the streak"](https://blog.duolingo.com/improving-the-streak)
- **Duolingo (official):** Streak Freezes keep learners engaged after a missed day or two, and Duolingo later allowed holding up to **two** freezes at once. [V] — [Duolingo Blog, "How the Duolingo streak builds habit"](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- **Duolingo (official):** the **Streak Wager** experiment (bet gems that you will keep your streak for N days) increased return visits and lessons completed. [V] — [Duolingo engineering blog](https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
- Duolingo has said learners who reach a 7-day streak are several times more likely to remain engaged long-term (a figure of ~3.6× circulates). [K, not verified this session — check the "How the Duolingo streak builds habit" post before quoting the number.]
- An interview with Duolingo's retention PM (Jackson Shuttleworth) gives detail on the streak team's many experiments. Users choosing their own streak goal was reported to help retention. [V, secondary] — [Lenny's Newsletter, "Behind the product: Duolingo streaks"](https://www.lennysnewsletter.com/p/duolingo-streaks)
- **Unverified claim:** "Streak Freeze reduced churn by 21% for at-risk users" appears only in a student portfolio and not in any official Duolingo source. **Do not cite.** [V] — [portfolio](https://jiwonvyoo.github.io/portfolio/case/duolingo/duo.html)
- **Broken streaks reduce engagement (academic):** across field and lab studies, consumers were less likely to re-engage after a streak broke. A broken streak lowers motivation more than the same missed activity without a streak frame. [K] — [Silverman & Barasch 2023, "On or Off Track: How (Broken) Streaks Affect Consumer Decisions," *Journal of Consumer Research* 49(6):1095–1117](https://doi.org/10.1093/jcr/ucac029)
- **"What-the-hell" effect:** after a goal violation, people abandon self-control entirely (originally dieters who "blew" their diet overate more). The term "abstinence-violation"/"what-the-hell" comes from Polivy & Herman's restraint research and Cochran & Tesser (1996). [K] — [Polivy & Herman 1985, *American Psychologist* 40(2):193–201](https://doi.org/10.1037/0003-066X.40.2.193); [Cochran & Tesser 1996, in *Striving and Feeling*, Erlbaum](https://psycnet.apa.org/record/1996-98089-005)
- **Fresh-start effect:** goal-pursuit behaviours (gym visits, Google searches for "diet", commitment-contract sign-ups) spike after temporal landmarks such as the new week, month, year, birthday or holiday. Landmarks create a "new mental accounting period" that distances people from past failures. [K] — [Dai, Milkman & Riis 2014, *Management Science* 60(10):2563–2582](https://doi.org/10.1287/mnsc.2014.1901)
- **Loss aversion:** losses loom roughly twice as large as equivalent gains, which is why "don't lose your 120-day streak" motivates. It is also why this is a controlled motivator. [K] — [Kahneman & Tversky 1979, *Econometrica* 47(2):263–291](https://doi.org/10.2307/1914185)

### Inferences
- Streaks are worth having, but their power comes from loss aversion, so the design must cushion the loss: freezes, repair windows, "weekly streak" options, and celebrating *total days practised* alongside current streak.
- Re-frame lapses with fresh-start landmarks ("New week, new streak. Your 143 total practice days still count.") to counteract the what-the-hell effect (Silverman & Barasch; Dai et al.).
- Do not let the streak become the *goal*. Learners optimising streak with a 30-second lesson is a known failure mode. Tie streak credit to a minimal but *real* learning action.

### Gaps
- No peer-reviewed RCT was found on streak freezes specifically. The evidence is company A/B tests, which are reported selectively and without CIs.
- I found no published data on long-term (multi-year) effects of streaks on proficiency rather than activity.

---

## 6. Gamification meta-analyses: what helps, what harms, novelty, leaderboards

### Takeaway
Gamification has small-to-medium positive average effects on learning (g ≈ .49 cognitive, .36 motivational, .25 behavioural per Sailer & Homner 2020). Motivational effects are less robust and sensitive to design. Benefits come mainly from **feedback, progress, narrative and social collaboration**. Points and leaderboards without meaning raise activity but not intrinsic motivation, and they can hurt low performers. Novelty effects decay.

### Cited Findings
- **Sailer & Homner 2020** (*Educational Psychology Review* 32:77–112): cognitive g = .49 [0.30, 0.69] (k = 19, N = 1,686); motivational g = .36 [0.18, 0.54] (k = 16, N = 2,246); behavioural g ≈ .25 (k = 9). The cognitive effect was stable in high-rigour studies, while motivational and behavioural effects were **less stable**. Some subgroup analyses were underpowered. Moderators included the inclusion of game fiction and social interaction (competition-*and*-collaboration designs were notably effective for behavioural outcomes). [V for main numbers; K for moderator detail] — [Springer](https://link.springer.com/article/10.1007/s10648-019-09498-w); [Augsburg OPUS full text](https://opus.bibliothek.uni-augsburg.de/opus4/files/109056/109056.pdf)
- A 2023 meta-analysis of gamification on **intrinsic motivation** (35 interventions, ~2,500 participants) found a small effect, g = 0.257, and called findings inconsistent. [V] — [*Educational Technology Research and Development* 2023, doi:10.1007/s11423-023-10337-7](https://link.springer.com/article/10.1007/s11423-023-10337-7)
- **Hamari, Koivisto & Sarsa 2014** (literature review, 24 empirical studies): the majority reported positive effects, but effects depended heavily on **context and user characteristics**. Several studies flagged novelty effects. [K] — [HICSS 2014, doi:10.1109/HICSS.2014.377](https://doi.org/10.1109/HICSS.2014.377)
- **Koivisto & Hamari 2019** (review of 819 papers): education is the most common domain. Results are mostly positive but mixed, with a weak methodological base (few RCTs, short durations). [K] — [*International Journal of Information Management* 45:191–210](https://doi.org/10.1016/j.ijinfomgt.2018.10.013)
- **Novelty decline:** perceived enjoyment and usefulness of gamification declined with continued use in an exercise-gamification service. [K] — [Koivisto & Hamari 2014, *Computers in Human Behavior* 35:179–188](https://doi.org/10.1016/j.chb.2014.03.007)
- **Harmful case:** in a semester-long course, a gamified condition with badges and leaderboards produced *lower* intrinsic motivation, satisfaction and empowerment over time, and **lower final exam scores**, than a non-gamified section. [K] — [Hanus & Fox 2015, *Computers & Education* 80:152–161](https://doi.org/10.1016/j.compedu.2014.08.019)
- **Leaderboards as goals:** leaderboards act like goal-setting, so they help when they imply a specific, attainable target and hurt or are neutral when the gap is unreachable. [K] — [Landers, Bauer & Callan 2017, *Computers in Human Behavior* 71:508–515](https://doi.org/10.1016/j.chb.2015.08.008)
- **Element-level:** points, levels and leaderboards increased output quantity but not intrinsic motivation or quality (Mekler et al. 2017). Badges, leaderboards and performance graphs → competence. Story, avatars and teammates → relatedness (Sailer et al. 2017). See Section 1 for citations.
- **Social comparison:** upward comparison with much-better others can demotivate when the gap seems unbridgeable. The classic basis is Festinger's theory. [K] — [Festinger 1954, *Human Relations* 7(2):117–140](https://doi.org/10.1177/001872675400700202)

### Inferences
- Prioritise **informational feedback, visible progress toward meaningful milestones, narrative/context, and collaborative social features** over raw points.
- Leaderboards should be small, matched-ability cohorts (Duolingo-style leagues of ~30 with promotion and demotion zones). They should be optional (opt-out without penalty) and framed around personal progress. A global leaderboard is a known harm for low performers.
- Plan for novelty decay. Rotate events and content, and shift the reward source over time from extrinsic mechanics to competence evidence (real comprehension, conversations).

### Gaps
- No public peer-reviewed evaluation of Duolingo's Leagues was found. Company statements about leagues boosting lesson counts were not verified this session.
- Long-duration (> 1 semester) gamification RCTs are rare, so evidence on 1–3-year horizons is thin.

---

## 7. Goal-setting, goal gradient, progress visualization, endowed progress

### Takeaway
Specific, challenging-but-attainable goals outperform "do your best". Proximal sub-goals build self-efficacy better than distant goals alone. Effort accelerates as people near a goal (goal gradient), and artificial "head-start" progress increases completion (endowed progress). A multi-year B2/C1 target therefore needs to be broken into near-term, visible milestones.

### Cited Findings
- **Goal-setting theory:** specific, difficult goals lead to higher performance than vague or easy goals, given commitment, feedback and ability. Effects are robust across hundreds of studies, and feedback is a key moderator. [K] — [Locke & Latham 2002, *American Psychologist* 57(9):705–717](https://doi.org/10.1037/0003-066X.57.9.705)
- **Proximal vs distal goals:** children given proximal sub-goals in arithmetic showed greater self-efficacy, intrinsic interest and achievement than those given distal goals only. [K] — [Bandura & Schunk 1981, *JPSP* 41(3):586–598](https://doi.org/10.1037/0022-3514.41.3.586)
- **Goal-gradient effect:** coffee-card members bought coffee more frequently as they approached a free reward, and users of a music-rating site increased effort near reward thresholds. After the reward, behaviour reset ("post-reward resetting"). [K] — [Kivetz, Urminsky & Zheng 2006, *Journal of Marketing Research* 43(1):39–58](https://doi.org/10.1509/jmkr.43.1.39)
- **Endowed progress:** a 10-stamp car-wash card with 2 pre-filled stamps (8 needed) had higher completion than a blank 8-stamp card (≈34% vs ≈19%) and was completed faster. [K] — [Nunes & Drèze 2006, *Journal of Consumer Research* 32(4):504–512](https://doi.org/10.1086/500480)
- **Progress monitoring meta-analysis:** prompting progress monitoring promoted goal attainment (d ≈ 0.40). Effects were larger when progress was physically recorded or made public. [K] — [Harkin et al. 2016, *Psychological Bulletin* 142(2):198–229](https://doi.org/10.1037/bul0000025)

### Inferences
- Structure B2/C1 as a ladder: **CEFR level → "can-do" units (2–4 weeks) → weekly goal → daily minimum**. Show the nearest milestone prominently, because the goal gradient works best when the end is visible.
- Give endowed progress honestly: credit placement-test knowledge and prior study ("You already know 600 of the 2,000 words for A2"). Do not fake it.
- Anticipate **post-reward resetting**. Immediately after a milestone, surface the next proximal goal so the slump does not become a lapse.
- Use "can-do" statements (CEFR-aligned) as progress units. They are informational, competence-supportive and meaningful, unlike XP.

### Gaps
- No direct evidence on CEFR can-do progress displays in apps.

---

## 8. Dropout and retention in MOOCs and language apps; the intermediate plateau

### Takeaway
Attrition in self-paced online learning is extreme. MOOC completion is in the single digits, and most registrants never truly start. Language-app quitting reasons include lost motivation, perceived lack of progress, monetisation limits (e.g., hearts/energy), content changes and the sense that the app does not lead to real-world ability. These map onto the intermediate plateau.

### Cited Findings
- **MOOCs:** in MIT/Harvard edX data, completion fell to about 3% of starters in 2017–18. Most learners never returned for a second year, and retention to subsequent courses was tiny. [K] — [Reich & Ruipérez-Valiente 2019, "The MOOC pivot," *Science* 363(6423):130–131](https://doi.org/10.1126/science.aav7958)
- Median MOOC completion around 12.6% across a large set of courses, with a wide range. [K] — [Jordan 2015, *IRRODL* 16(3)](https://doi.org/10.19173/irrodl.v16i3.2112)
- **Language app attrition (academic):** a master's thesis (n = 79, Turkish learners) proposes "app attrition" driven by reduced motivation, social isolation, anxiety, lack of success and technical issues. This is small-sample evidence. [V] — [Tilburg Univ. thesis](https://arno.uvt.nl/show.cgi?fid=156827)
- A six-month study of 601 app beginners examined L2 grit and age as attrition predictors. [V] — [NAU](https://experts.nau.edu/en/publications/l2-grit-and-age-as-predictors-of-attrition-in-mobile-assisted-lan/)
- Churn-prediction work used Duolingo's SLAM 2018 dataset (6,000+ users, 3 language tracks, 30 days). [V] — [McGill thesis](https://escholarship.mcgill.ca/downloads/k643b581s)
- **Duolingo on lapsed users:** Duolingo studies "resurrected" users. It treats roughly a month away as a major disruption and tests emails and notifications to bring them back. [V] — [Duolingo Blog, "Back from the brink"](https://blog.duolingo.com/back-from-the-brink-what-duolingo-learned-about-its-resurrected-users)
- **Quitting reasons (journalism, not systematic research):** the energy system limiting free practice and disruptive course updates (stranded progress, AI-generated content) are cited as reasons users quit. [V, anecdotal] — [Android Authority](https://androidauthority.com/duolingo-broken-updated-courses-why-i-quit-3686405); [Android Authority poll](https://androidauthority.com/duolingo-course-updates-poll-results-3690803); [BGR](https://www.bgr.com/2201827/reasons-why-people-ditch-duolingo/)
- **Effectiveness early on:** an independent Duolingo-commissioned study estimated that ~34 hours of Duolingo equalled one university semester of Spanish *for those who persisted*. Dropout in the study was high, and the study was company-funded. [K] — [Vesselinov & Grego 2012, CUNY report (PDF)](https://static.duolingo.com/s3/DuolingoReport_Final.pdf)
- **Intermediate plateau:** practitioner literature describes the intermediate plateau as a stage where progress becomes less perceptible and learners need more varied, authentic, output-focused practice. [K] — [Richards 2008, *Moving Beyond the Plateau*, Cambridge University Press](https://www.cambridge.org/elt/blog/wp-content/uploads/2019/10/Moving-Beyond-the-Plateau.pdf)

### Inferences
- The plateau is a *perceived-competence* problem. Visible weekly gains get smaller while the work gets harder, which undermines SDT competence and goal-gradient effects. Fixes include measuring finer-grained gains (listening speed, words understood in authentic text, fluency metrics), switching to authentic content, and adding output and speaking practice.
- The biggest retention cliff is early (days 1–14). The second is the plateau around A2/B1. Design both separately.
- Monetisation that throttles practice (energy/hearts) conflicts directly with habit formation. It is reported as a quitting reason, though the evidence is anecdotal.

### Gaps
- No peer-reviewed public Duolingo retention curves were found (company DAU/MAU is reported in investor filings, not as learner-level curves).
- No large systematic survey of *why* language-app users quit was found. The evidence is theses and journalism.

---

## 9. Variable rewards, dark patterns, ethics and regulation

### Takeaway
Variable-ratio rewards (loot chests, random gem drops) exploit the same reinforcement schedule as slot machines. Combined with loss-framed streak guilt, artificial scarcity (energy) and confirmshaming, they cross into manipulation. Regulators (EU DSA, FTC, UK ICO for children) now explicitly target dark patterns. An ethical line: a mechanic is manipulative if it works *against* the learner's reflective goals or relies on hidden or pressure tactics.

### Cited Findings
- Variable-ratio reinforcement produces high, persistent response rates that resist extinction (operant conditioning). [K] — [Ferster & Skinner 1957, *Schedules of Reinforcement*, Appleton-Century-Crofts](https://psycnet.apa.org/record/2004-21813-000)
- An ethnography of machine gambling describes how variable rewards and "machine zone" designs are engineered for continuous engagement. It is a standard reference for the ethics of engagement design. [K] — [Schüll 2012, *Addiction by Design*, Princeton UP](https://press.princeton.edu/books/paperback/9780691160887/addiction-by-design)
- **Dark-pattern taxonomy:** nagging, obstruction, sneaking, interface interference and forced action. [K] — [Gray, Kou, Battles, Hoggatt & Toombs 2018, CHI '18](https://doi.org/10.1145/3173574.3174108)
- Crawling about 11k shopping sites found 1,818 dark-pattern instances, including confirmshaming, false urgency and scarcity. [K] — [Mathur et al. 2019, *Proc. ACM HCI* 3(CSCW):81](https://doi.org/10.1145/3359183)
- **Regulation:**
  - EU Digital Services Act Art. 25 prohibits online platforms from interfaces that deceive, manipulate or materially distort users' free decisions. [K] — [Regulation (EU) 2022/2065](https://eur-lex.europa.eu/eli/reg/2022/2065/oj)
  - FTC staff report on dark patterns. [K] — [FTC 2022, "Bringing Dark Patterns to Light"](https://www.ftc.gov/reports/bringing-dark-patterns-light)
  - UK ICO Age Appropriate Design Code, Standard 13 ("Nudge techniques"): do not use nudges that lead children to weaken privacy or extend use. [K] — [ICO Children's Code](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/)

### Inferences
- **Red lines for Papo:** no paid loot boxes or randomised paid rewards, no guilt or shaming copy ("Duo is sad"), no artificial practice caps that push upsells, no streak-loss threats combined with paywalls (e.g., pay to restore a streak *only*), and no notification spam after the user signals disinterest.
- Randomness is acceptable when it is *cosmetic and free* (a surprise sticker) and when the core progress signal is deterministic.
- Apply a "regret test": would the learner, reflecting later, endorse the time spent? Track it through periodic check-ins and time-well-spent metrics, not only DAU.

### Gaps
- No regulation specifically targeting streak mechanics was found. Applicability of the DSA and ICO rules to a language app depends on jurisdiction and user age (legal review needed).

---

## 10. Social learning: peers, accountability, live classes

### Takeaway
Relatedness is a core SDT need, and social elements (teammates, collaboration) increase relatedness and engagement in gamification studies. Combined competition plus collaboration showed especially good behavioural outcomes in the Sailer & Homner moderators. Rigorous evidence on accountability partners specifically is thin, and some popular claims are poorly sourced.

### Cited Findings
- Teammates and story elements increased relatedness need satisfaction in a gamification experiment. [K] — [Sailer et al. 2017](https://doi.org/10.1016/j.chb.2016.12.033)
- Sailer & Homner 2020 found **social interaction moderated effects**, with competition combined with collaboration effective for behavioural outcomes. [K, verify in full text] — [Springer](https://link.springer.com/article/10.1007/s10648-019-09498-w)
- **Public commitment and progress reporting** increased goal attainment more than private monitoring (Harkin et al. 2016 moderator; see Section 7). [K] — [Harkin et al. 2016](https://doi.org/10.1037/bul0000025)
- Social presence (the sense of others "being there") in online learning correlates with satisfaction and perceived learning in meta-analyses. [K] — [Richardson, Maeda, Lv & Caskurlu 2017, *Computers in Human Behavior* 71:402–417](https://doi.org/10.1016/j.chb.2017.02.001)
- **Caution:** the widely quoted "accountability partner increases goal success to 95%" figure has no peer-reviewed source. **Do not cite.** The Matthews (Dominican University) written-goals study is an unpublished conference presentation and is often misquoted. [K]

### Inferences
- Offer optional, low-pressure social features: small study pods (3–5 people with similar goals and times), shared pod goals (collaboration rather than only competition), conversation partners or live classes at B1+ when speaking practice becomes critical.
- Use social features especially to bridge the plateau. Real interaction supplies both relatedness and authentic competence evidence.

### Gaps
- No RCT evidence was found on live-class add-ons improving app retention.
- I found no robust peer-reviewed effect sizes for accountability partners.

---

## Design rules for a long-term language app (synthesis)

**Rewards**
1. The primary reward is *competence evidence*: can-do statements, "% of this podcast you understand", words known, fluency metrics (Deci et al. 1999; Howard et al. 2021).
2. XP and gems are secondary. Keep them unexpected, varied and cosmetic, and never the only marker of progress (Deci et al. 1999; Mekler et al. 2017).
3. No paid random rewards and no throttling of learning behind energy or hearts (Section 9).

**Streaks**
4. One minimal *real* learning action counts toward the streak, and the daily goal is decoupled from the streak (Duolingo +3.3% D14).
5. Build in forgiveness: earnable freezes (up to 2), a 24–48 h repair window, and an optional "weekly streak" (e.g., 5 of 7 days) mode for people with irregular schedules (Lally: one miss doesn't matter).
6. Always show *total practice days* and *lifetime progress* next to the current streak, so a break never "zeroes" identity (Silverman & Barasch 2023).
7. Never sell streak restoration as the only route back, and never use guilt or shame copy.

**Leagues / social**
8. Leagues are optional and opt-out without penalty, with small, ability- and activity-matched cohorts, framed on personal improvement (Hanus & Fox 2015; Landers et al. 2017).
9. Prefer collaborative goals (pods, shared targets) over pure competition, and add speaking partners or live sessions from B1 (Sailer 2017; Richardson 2017).

**Goals**
10. Use a goal ladder: CEFR level → 2–4-week can-do unit → weekly target → daily minimum. Always display the nearest milestone (Locke & Latham; Bandura & Schunk; Kivetz 2006).
11. Use honest endowed progress from placement (Nunes & Drèze 2006). Surface the next goal immediately after a milestone to avoid post-reward slumps.
12. At onboarding, capture an ideal-L2-self vision and an if–then habit plan with an anchor routine and time (Al-Hoorie 2018; Gollwitzer & Sheeran 2006). Revisit both monthly.

**Session design**
13. Use adaptive difficulty targeting about 80–90% success with immediate, specific feedback, plus a learner-controlled "harder/easier" toggle (flow; autonomy).
14. Keep a tiny minimum session (1–3 min), let it expand optionally, and offer choice of topic and content (autonomy).
15. At A2/B1, shift progressively from drills to graded authentic input and output tasks to counter the plateau and novelty decay. Rotate events and content periodically.

**Re-engagement after a lapse**
16. Send reminders at the learner's chosen anchor time, cap their frequency, and back off after ignored nudges (ICO standard 13 spirit; DSA Art. 25).
17. Use fresh-start framing on returns, timed to landmarks such as Monday, the 1st of the month or a birthday (Dai et al. 2014). Copy example: "New week. Your 143 days of progress are still here."
18. Re-entry sessions should be short and *easy wins* that review known material first, to rebuild competence before new content. Offer a "reset goal" option rather than reinstating the old high target.
19. Measure success by weekly active learning and proficiency gains, plus learner-reported value ("time well spent"), not DAU alone.

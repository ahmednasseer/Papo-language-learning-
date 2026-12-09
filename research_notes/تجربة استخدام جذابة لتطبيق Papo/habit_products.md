# Habit-forming consumer apps: psychology, benchmarks, and the line into manipulation (research notes for Papo)

Note on evidence labels used throughout:
- **[PEER]**: peer-reviewed academic research.
- **[CO]**: company-reported data (Duolingo blog, investor letters, Spotify newsroom). Usually internal A/B tests with no independent check.
- **[IND]**: industry analytics or benchmark vendors (AppsFlyer, OneSignal, Apptopia). Methods vary.
- **[PRAC]**: practitioner frameworks or books with no formal validation.
- **[REG]**: regulatory documents.
- Items marked "(known literature, not re-fetched this session)" are standard citations I am confident of, but I did not open the page during this research run. The report writer should spot-check them.

---

## 1. Hook Model and Fogg Behavior Model: what is evidence-backed vs practitioner lore?

### Takeaway
Neither the Hook Model (Eyal, 2014) nor the Fogg Behavior Model (B=MAP, 2009, and *Tiny Habits*, 2019) has meaningful peer-reviewed validation as a whole model. Both are useful design vocabularies, not proven science. The parts that are well evidenced come from separate academic habit research: context-cued repetition (Wood & Neal), the time habits take to form (Lally et al.), and implementation intentions. Papo should design to that habit science and use Hook and Fogg only as checklists.

### Cited Findings
- **[PRAC] Hook Model.** A four-step loop (Trigger → Action → Variable Reward → Investment), formalized in Nir Eyal's 2014 book *Hooked*. It is widely adopted in product teams (reportedly at Pinterest and Slack), but adoption is not evidence of efficacy. My searches found no peer-reviewed study validating the Hook Model as a whole. — [Medium summary](https://medium.com/@omforux25/the-hook-model-explained-how-to-build-habit-forming-products-f261abb3fb03); critique from a competing framework author: [Yu-kai Chou](https://yukaichou.com/gamification-analysis/hook-model-octalysis-habit-addiction/)
- **[PRAC] Fogg Behavior Model.** Behavior happens when Motivation, Ability and a Prompt converge at the same moment (B=MAP). First published 2009, expanded in *Tiny Habits* (2019). — [Stanford Behavior Design Lab](https://behaviordesign.stanford.edu/resources/fogg-behavior-model); [behaviormodel.org references](https://www.behaviormodel.org/references)
- **[PRAC/secondary]** The Fogg model "has rarely been tested formally in health settings" despite its popularity. Reviews group it with COM-B (Michie et al.), which has a larger evidence base. — [The Decision Lab](https://thedecisionlab.com/reference-guide/psychology/fogg-behavior-model); [Thinking About Behavior: Fogg vs COM-B](https://thinkingaboutbehavior.substack.com/p/comparing-fogg-behavior-model-and)
- **[PEER] Habits are cued by context, not goals.** Wood & Neal (2007), "A new look at habits and the habit–goal interface," *Psychological Review* 114(4): 843–863. In their model, habits are triggered by context cues without a mediating goal. Habit associations form slowly and change little with current goals. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/17907866/); [PDF](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/wood.neal_.2007psychrev_a_new_look_at_habits_and_the_interface_between_habits_and_goals.pdf)
- **[PEER] How much behavior is habitual.** Wood, Quinn & Kashy (2002), "Habits in everyday life," *JPSP* 83(6), diary study. Roughly 43–45% of daily behaviors were repeated almost daily in the same context, often while people thought about something else. The 43% figure circulates in secondary sources, while Wood's own later papers cite about 45%, so cite the primary paper. — [Wood et al. 2002 PDF](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/Wood.Quinn_.Kashy_.2002_Habits_in_everyday_life.pdf); [Neal, Wood & Quinn 2006](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/Neal.Wood_.Quinn_.2006_Habits_a_repeat_performance.pdf); [APA Monitor 2020](https://apa.org/monitor/2020/11/career-lab-habits)
- **[PEER] How long habits take to form.** Lally, van Jaarsveld, Potts & Wardle (2010), *European Journal of Social Psychology*, DOI 10.1002/ejsp.674. In 96 participants who did one daily cued behavior for 84 days, the median time to plateau automaticity was 66 days, with a range of 18 to a projected 254 days. Missing a single day did not significantly derail habit formation, but highly inconsistent performers did not form habits. More complex behaviors took longer. About half of participants did not reach a high automaticity score within 84 days. — [UCL news](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit); [BPS Research Digest](https://bps.org.uk/research-digest/how-form-habit); [UCL science of habits](https://www.ucl.ac.uk/epidemiology-health-care/research/behavioural-science-health/research/healthy-habits/science-of-habits)
- **[PEER] "21 days" is a myth.** The figure traces to plastic-surgery adjustment anecdotes, not habit research. — [James Clear summary](https://jamesclear.com/new-habit)
- **[PEER] Implementation intentions** ("When X happens, I will do Y") have a medium-to-large average effect on goal attainment: d ≈ 0.65 across 94 studies in Gollwitzer & Sheeran (2006), *Advances in Experimental Social Psychology* 38: 69–119. (Known literature, not re-fetched this session.) — [DOI 10.1016/S0065-2601(06)38002-1](https://doi.org/10.1016/S0065-2601(06)38002-1)

### Inferences
- The best-supported parts of the Hook and Fogg models are those that overlap with Wood/Lally habit science: a stable cue, a tiny and easy action, and daily repetition in a consistent context. "Variable reward" is the most behaviorist and most ethically risky element, and the least needed for a learning habit.
- For Papo, the design goal is "same cue, same tiny action, every day, for about 2–3 months." The lesson should anchor to an existing routine, for example after Fajr or Maghrib prayer, on the commute, or after the evening meal. Asking Arabic-speaking users to choose an anchor routine at onboarding operationalizes implementation intentions.
- Lally's finding that one missed day does not hurt habit formation is the scientific argument for "streak repair/freeze" mechanics and against punishing a single lapse.

### Gaps
- No randomized test of the Hook Model as a whole was found. Nor was any formal test of B=MAP's predictive validity, beyond a UKE Hamburg dissertation whose contents could not be read.
- Fogg's own claims about Tiny Habits outcomes (for example, his participant data) were not located in a peer-reviewed form.

---

## 2. Internal vs external triggers; investment, stored value, switching costs; IKEA and endowment effects

### Takeaway
External triggers (notifications, widgets) start a habit. The durable goal is an internal or context trigger: a time, place or feeling that cues the app without a push. Investment mechanics work because of well-replicated biases: people overvalue what they built (IKEA effect) and what they own (endowment effect). They are legitimate when the stored value genuinely benefits the user, such as their vocabulary, progress and notes. They become manipulative when designed mainly to raise exit costs.

### Cited Findings
- **[PRAC]** Eyal's distinction: external triggers (notifications, emails, icons) versus internal triggers (emotions or routines such as boredom or loneliness). "Investment" (stored data, content, followers, reputation, learned skill) loads the next trigger and raises the value of staying. Source: Eyal, *Hooked* (2014); summarized in [Medium Hook Model explainer](https://medium.com/@omforux25/the-hook-model-explained-how-to-build-habit-forming-products-f261abb3fb03).
- **[PEER] Context cues.** Wood & Neal (2007) show that the strongest habit triggers are context cues (time, location, preceding action), not motivation. This is the scientifically grounded version of an "internal trigger." — [PubMed](https://pubmed.ncbi.nlm.nih.gov/17907866/)
- **[PEER] IKEA effect.** Norton, Mochon & Ariely (2012), "The IKEA effect: When labor leads to love," *Journal of Consumer Psychology* 22(3): 453–460. People valued self-assembled products more, but only when they completed them; the effect dissipated when the task was destroyed or not finished. (Known literature, not re-fetched.) — [DOI 10.1016/j.jcps.2011.08.002](https://doi.org/10.1016/j.jcps.2011.08.002)
- **[PEER] Endowment effect.** Kahneman, Knetsch & Thaler (1990), "Experimental tests of the endowment effect and the Coase theorem," *Journal of Political Economy* 98(6): 1325–1348. Owners demanded about twice what buyers would pay for the same mug. (Known literature, not re-fetched.) — [DOI 10.1086/261737](https://doi.org/10.1086/261737)
- **[CO] Duolingo's streak is explicitly framed by the company** as a habit device built on repeated actions in the same context and on loss aversion. Streak Freeze is justified by research showing a little "slack" can be more motivating than rigid rules. — [Duolingo blog: how the streak builds habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit); [Duolingo streak research](https://blog.duolingo.com/duolingo-streak-research/)
- **[PEER] Self-control and inattention to habit formation.** Allcott, Gentzkow & Song (2022), "Digital Addiction," *AER* 112(7): 2424–63. Temporary incentives to cut social media use had persistent effects, showing these apps are habit forming. Users were "inattentive to habit formation" and partially unaware of their self-control problems. Their model attributes **31% of social media use to self-control problems**. — [AER](https://www.aeaweb.org/doi/10.1257/aer.20210867); [NBER w28936](https://www.nber.org/papers/w28936)

### Inferences
- Ethical investment for Papo means things the user would want to take with them: their personal word bank, sentences they wrote, recordings of their own German speech, and a certificate or level map. A "download my progress/export my vocabulary" feature turns a switching cost into a trust signal.
- The IKEA effect works only when work is completed. Papo's creative tasks (writing a self-introduction, building a phrase book for their job or Ausbildung) should be small enough to finish in one session.
- Allcott et al. imply that users underestimate how habit-forming an app is. For a learning app, that is mostly good, but it argues for transparency and user-set limits rather than maximized time.

### Gaps
- No peer-reviewed study was found that quantifies the IKEA or endowment effect specifically inside mobile apps (for example, retention lift from user-generated content). Company claims exist but were not located with numbers.

---

## 3. Retention benchmarks and Duolingo's metrics (DAU/MAU, CURR)

### Takeaway
Education apps sit near the bottom of mobile retention. Benchmarks show D1 of about 14–28% and D30 of about 2–8%, depending on vendor and method. Duolingo is a large outlier: DAU/MAU rose to an implied ~40% by Q4 2025, and its growth story centers on CURR, the retention of already-active users. Raising CURR, by improving streak, leaderboard and notification mechanics, was the biggest DAU lever.

### Cited Findings
**Benchmarks [IND]:**
- **Education apps, low estimate.** AppsFlyer reports about 2% average D30 retention. Adjust estimates about 96% churn by D30 (about 4% retained). — [Business of Apps education app data](https://businessofapps.com/?p=98187)
- **Education apps, higher estimate.** OneSignal 2024 reports D1 27.5%, D7 17.76%, D30 8.02%. — [OneSignal Mobile App Benchmarks 2024](https://onesignal.com/mobile-app-benchmarks-2024)
- **Education apps, creator-blog estimate.** About 14–15% D1 and 2–3% D30. Not independent; it re-cites AppsFlyer and Business of Apps. — [Passion.io](https://passion.io/blog/mobile-app-retention-benchmarks-for-creators-course-coaching-apps)
- **AppsFlyer 2025 retention report (2024 data).** D1 fell 4% YoY and D3 fell 2%; D14 and D30 were stable. iOS retained 46% better than Android. — [AppsFlyer 2025 app retention benchmarks](https://appsflyer.com/?p=453529)
- **Method caveat.** The 2% vs 8% D30 gap reflects differences in "active" definitions, samples, and per-app averages vs cohort rates. Compare like with like.

**Duolingo [CO]:**
- **Q4 2025 DAU** was 52.7M, up 30% YoY. **Q1 2026 DAU** was 56.5M, up from 46.6M. The company guided about 20% DAU growth for 2026. — [Duolingo investor letter (static file)](https://investors.duolingo.com/static-files/961ce633-3cee-49d0-bd7a-2c63731d45fb); [Q1 FY26 letter via EDGAR](https://app.edgar.tools/filing/1562088/0001628280-26-029790/q1fy26duolingo3-31x26share.htm)
- **Q3 2025 DAU** passed 50M, up 36% YoY, with revenue up 41%. — [Duolingo press release, Q3 2025](https://duolingo.gcs-web.com/news-releases/news-release-details/duolingo-surpasses-50-million-daily-active-users-grows-dau-36) (the page returned 403 when fetched; headline only)
- **Implied DAU/MAU ratio (my calculation, unverified MAU).** Using a secondary-source MAU of about 133M for Q4 2025, DAU/MAU is about 40%, up from about 32% in Q1 2025. Verify MAU against the letter before quoting. — [SQ Magazine Duolingo statistics](https://sqmagazine.co.uk/duolingo-statistics/)
- **Growth model (Feb 2023).** Erin Gustafson's definitions: a Current user is active today and in the past week. At-risk WAU are inactive today but active in the past 7 days. At-risk MAU are inactive 7+ days but active within the month. Dormant users are inactive 30+ days. NURR is the share of day-1 new users who return on day 2. In simulations, 2% month-over-month growth in CURR had the largest impact on DAU. About 90% of DAU are Current users. About 80% of users were acquired organically and about 7% of MAU paid for Super. — [Duolingo blog: growth model](https://blog.duolingo.com/growth-model-duolingo/)
- **Jorge Mazal on Lenny's Newsletter (28 Feb 2023).**
  - **Retention results:** DAU grew 4.5x over four years from a mid-2018 single-digit growth rate. CURR rose 21% over four years, equivalent to more than a 40% reduction in daily churn of the best users.
  - **Model simulation:** CURR's impact on DAU was 5x the next-best lever, and 6x its own impact on MAU.
  - **Streak share:** The share of DAU on a 7+ day streak rose almost 3x, to more than half of DAU.
  - **Leaderboards:** Learning time rose 17%, and highly engaged learners (1+ hour/day, 5 days/week) tripled.
  - **Failures:** A Gardenscapes-style moves counter was "completely neutral," and a referral program added only 3% new users.
  - **Email frequency:** Sending more than one email per day (tests up to five per day) burned out the channel, per Mazal's Groupon experience.
  - Source: [Lenny's Newsletter: How Duolingo reignited user growth](https://lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Streak tests (Jan 2022, Osman Mansur).**
  - A milestone streak animation raised 7-day retention of brand-new learners by 1.7%.
  - Letting learners equip 2 Streak Freezes raised DAU by 0.38% relative.
  - Learners who reach a 7-day streak are 3.6x more likely to complete their course. This is correlational and subject to selection bias.
  - Over 6M people had a 7+ day streak at the time.
  - Source: [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- **Other company figures.** A separate Duolingo post says learners who hit a 7-day streak are 2.4x more likely to return the next day. Duolingo's engineering blog reports that learners who binge lessons were much more likely to abandon than those who pace themselves. — [Duolingo habit post](https://blog.duolingo.com/putting-in-work-the-habit-of-language-learning); [making.duolingo.com](https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)

### Inferences
- A realistic Papo target for an education app would be D1 around 30–40%, D7 around 15–20%, and D30 around 8–12%. That beats category benchmarks but stays far below Duolingo's mature base, which benefits from network effects and brand.
- Papo should adopt Duolingo's state model (New / Current / Reactivated / Resurrected / At-risk / Dormant) from day one and treat CURR as the north star for retention. It should pair it with an **outcome metric**, for example a measured A1/A2 Goethe-style skill gain or a speaking minutes milestone. That way the retention optimization cannot drift away from learning.
- Duolingo's own data, that bingeing predicts abandonment, supports a capped daily session target.

### Gaps
- No official Duolingo DAU/MAU figure was found stated directly. The ~40% figure is derived from secondary MAU numbers.
- No current CURR value has been published by Duolingo. Only relative changes (+21%) are public.
- No Sensor Tower or Amplitude education-specific retention numbers were retrieved within the tool budget. Amplitude's "Product Benchmark Report" is a known source to check.

---

## 4. Mechanics top apps use to earn a daily return, with evidence

### Takeaway
Only Duolingo and Spotify publish usable numbers. Duolingo's are internal A/B results on streaks and leaderboards. Spotify's are participation counts for Wrapped. BeReal is a cautionary case: a once-a-day scarcity prompt drove a spike, then a rapid decline. TikTok, Instagram, Headspace and Calm mechanics are widely described, but I found no verifiable effect sizes for them in this run.

### Cited Findings
- **[CO] Duolingo** (see section 3). Its retention levers were:
  - **Streaks:** streak-saver notifications, freezes and milestone animations.
  - **Leaderboards:** weekly leagues produced +17% learning time and 3x highly engaged learners.
  - **Push notifications:** "dozens of small- and medium-size wins," with no figures given.
  - Source: [Lenny's Newsletter](https://lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **[CO] Spotify Wrapped.**
  - 2023 engaged a record 227M MAUs.
  - 2024 reached about 200M engaged users in about 62 hours and finished at about 245–250M, 10% higher participation than the year before. Spotify counts a user as engaged if they viewed one or more story. The heavy AI content drew backlash.
  - 2025 reached 200M engaged users and 500M shares in the first 24 hours, +19% YoY.
  - Sources: [Music Business Worldwide](https://www.musicbusinessworldwide.com/spotify-wrapped-campaign-hit-200m-engaged-users-in-24-hours-a-19-yoy-increase); [WDEF](https://www.wdef.com/?p=2271401); [IBTimes](https://www.ibtimes.com/record-breaking-spotify-wrapped-2025-sees-200m-engage-500m-shares-day-3792059)
- **[IND] BeReal.**
  - In October 2022, Apptopia estimated about 53M installs but only about 9% opening the app daily. — [TechCrunch Oct 2022](https://techcrunch.com/2022/10/10/bereal-tops-53m-installs-but-only-9-open-the-app-daily-estimates-claim/)
  - DAU fell from about 20M (Oct 2022) to about 10.4M (Feb 2023, projected). — [PetaPixel](https://petapixel.com/2023/02/22/bereal-may-be-on-the-out-users-have-nearly-halved-since-peak)
  - An NYT-cited Apptopia figure showed a 61% drop to under 6M by March 2023.
  - BeReal disputed the estimates and claimed 25M DAU (Sept 2023). — [TechCrunch Sept 2023](https://techcrunch.com/2023/09/29/bereal-pushes-back-at-report-that-its-losing-steam-says-it-now-has-25m-daily-users)
  - Analysis of why it faded: [Platformer](https://platformer.news/how-bereal-missed-its-moment)

### Inferences
- **Wordle and BeReal both use a one-a-day scarcity design.** Wordle's one puzzle a day, and BeReal's single daily prompt, create a "today's thing" ritual with a natural stopping point and shareable results. BeReal shows that scarcity alone does not retain users when the core content (friends' photos) loses novelty. Papo's "daily thing" must carry real value: a personalized lesson plus one real-world German item, such as a phrase for the Jobcenter or Ausländerbehörde.
- **Wrapped-style annual or monthly recaps** ("Your German month: 412 new words, 38 min speaking, you can now order at a bakery") use the peak-end rule and invite organic sharing. Spotify shows these recaps reach enormous engagement even among non-daily users.
- **Infinite feeds and autoplay (TikTok, Instagram)** are exactly the features EU regulators list as "addictive design" (section 6). Papo should not copy them.

### Gaps
- TikTok, Instagram, Headspace and Calm: no verifiable, primary-source effect sizes for their daily-return mechanics were found within budget. Mechanics like Headspace's daily meditation or Calm's Daily Calm are well known, but uncited here.
- Wordle: its growth from tens of players to millions, and the NYT acquisition in January 2022, were not verified with a fetched source in this run.

---

## 5. Peak-end, Zeigarnik, goal-gradient, progress bars, small wins: application to session design

### Takeaway
- **Robust:** the goal-gradient and endowed-progress effects (field experiments with coffee cards), the peak-end rule, and progress as a motivator ("small wins").
- **Weak:** the Zeigarnik memory effect does not replicate reliably (2025 meta-analysis). The urge to resume interrupted tasks (the Ovsiankina effect) does hold. Don't build session design on "open loops = memory."

### Cited Findings
- **[PEER] Goal-gradient.** Kivetz, Urminsky & Zheng (2006), *Journal of Marketing Research* 43: 39–58.
  - In a coffee-card field experiment, a 12-stamp card with 2 pre-filled stamps was completed faster than a 10-stamp card (reported medians around 10 vs 15 days), even though both required 10 purchases. This is "illusionary goal progress."
  - Users accelerated as they neared the reward, and those who accelerated more showed greater retention and faster re-engagement.
  - Sources: [Columbia Business School](https://business.columbia.edu/faculty/research/goal-gradient-hypothesis-resurrected-purchase-acceleration-illusionary-goal); [PDF](https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf)
- **[PEER] Endowed progress effect.** Nunes & Drèze (2006), *Journal of Consumer Research* 32(4): 504–512, show the related endowed progress effect. (Known literature, not re-fetched.) — [DOI 10.1086/500480](https://doi.org/10.1086/500480)
- **[PEER] Peak-end rule.** Kahneman, Fredrickson, Schreiber & Redelmeier (1993), "When more pain is preferred to less: Adding a better end," *Psychological Science* 4(6): 401–405. People rated a longer cold-water trial with a milder ending as less unpleasant and chose to repeat it. Retrospective evaluations weight the peak and the end and neglect duration. (Known literature, not re-fetched.) — [DOI 10.1111/j.1467-9280.1993.tb00589.x](https://doi.org/10.1111/j.1467-9280.1993.tb00589.x)
- **[PEER] Zeigarnik and Ovsiankina effects.** Ghibellini & Meier (2025), "Interruption, recall and resumption: a meta-analysis of the Zeigarnik and Ovsiankina effects," *Humanities and Social Sciences Communications*, DOI 10.1057/s41599-025-05000-w.
  - The Ovsiankina effect (the tendency to resume interrupted tasks) "represents a general tendency, whereas the Zeigarnik effect lacks universal validity."
  - The Zeigarnik effect may depend on experimenter authority and task involvement, conditions that were more common in early studies.
  - Sources: [IDEAS/RePEc](https://ideas.repec.org/a/pal/palcom/v12y2025i1d10.1057_s41599-025-05000-w.html); [Univ. Bern PDF](https://www.kog.psy.unibe.ch/e48276/e1785865/s41599-025-05000-w1_ger.pdf)
- **[PEER/PRAC] Small wins.** Amabile & Kramer (2011), "The Power of Small Wins," *Harvard Business Review*. The analysis drew on about 12,000 diary entries from 238 knowledge workers. Making progress in meaningful work was the top factor in good inner work life days. The underlying diary research is peer-reviewed; the HBR piece is a practitioner synthesis. (Known literature, not re-fetched.) — [HBR](https://hbr.org/2011/05/the-power-of-small-wins)
- **[CO] Diminishing returns on streaks.** Duolingo notes that the marginal motivational value of a streak shrinks: going from day 2 to day 3 is a 50% increase, while going from day 200 to 201 is a 0.5% increase. That is why it adds milestones. — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit)

### Inferences (session design for Papo)
- **Start:** show endowed progress honestly, for example "Today's goal: 3 steps, step 1 done (you opened the app and reviewed yesterday's word)". Only use pre-filled progress that reflects something real.
- **Middle:** keep chunks short with visible progress, using a segmented bar where each segment is one exercise. The goal-gradient effect will speed completion near the end.
- **End:** design a positive end peak, such as successfully saying a full sentence aloud or a short "you can now..." can-do statement. Never end on a failed exercise or a paywall. The peak-end rule means the last 20 seconds shape the memory of the session.
- **Resume the next day:** use the Ovsiankina effect (resumption), not Zeigarnik. A soft "tomorrow: continue your story at the bakery" preview gives a reason to return. Do not leave artificial cliffhangers that create anxiety.
- **Small wins:** make every session produce a concrete, real-world can-do item. Small wins work best when the work feels meaningful, and German for real-life needs (work, papers, school) is highly meaningful for this audience.

### Gaps
- No peer-reviewed study was found on progress bars in learning apps specifically. There is a known literature showing progress bars can hurt completion when early progress is slow (Villar et al., 2013, web surveys), but it was not verified in this run.

---

## 6. Ethics: humane technology, digital wellbeing evidence, dark-pattern regulation, aligning engagement with user goals

### Takeaway
Regulators are moving from deceptive dark patterns to "addictive design." The FTC 2022 report and DSA Article 25 cover deceptive interfaces. The EU Digital Fairness Act consultation (2025) explicitly targets infinite scroll, autoplay and "penalties for disengagement," and floats off-by-default or bans for minors. Streak-loss penalties sit close to that line. The strongest evidence on harm (Allcott et al. 2022) shows self-control problems drive a large share of social media use, and users underestimate habit formation. The ethical test is whether the user, reflecting calmly, would endorse the time spent and how they were brought back.

### Cited Findings
- **[REG] FTC staff report "Bringing Dark Patterns to Light" (Sept 2022).** It followed an April 2021 workshop and was approved 5-0. It covers e-commerce, cookie banners, children's apps and subscriptions. It stresses that dark patterns cause more harm in combination, are common in mobile apps, and include hiding that free trials convert to paid. It signals an enforcement priority but is not a binding rule. — [FTC report PDF](https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf); [Venable analysis](https://www.venable.com/insights/blogs/2022/09/the-ftc-brings-more-light-to-dark-patterns-in-new); [Arnold & Porter](https://arnoldporter.com/en/perspectives/advisories/2022/09/ftc-shines-a-little-light-on-dark-patterns)
- **[REG] EU Digital Fairness Act.** The consultation ran July–October 2025.
  - "Addictive design" is described as features that make users spend more time and money than intended, such as infinite scrolling, autoplay, and penalties for disengagement.
  - Options floated include off-by-default addictive features, with opt-in, and bans for minors.
  - Dark-pattern examples include countdown timers, pre-selected options and misleading buttons.
  - Whether addictive design legally counts as a dark pattern is unresolved.
  - The Parliament legislative train lists the proposal for Q4 2026. Its status as of Nov 2026 was not verified.
  - Sources: [Osborne Clarke](https://www.osborneclarke.com/insights/digital-fairness-act-unpacked-addictive-design); [Lewis Silkin](https://www.lewissilkin.com/insights/2025/07/18/european-commission-consults-on-digital-fairness-act-102ku4t); [European Commission consultation](https://digital-strategy.ec.europa.eu/en/consultations/commission-launches-open-consultation-forthcoming-digital-fairness-act); [EP legislative train](https://www.europarl.europa.eu/legislative-train/theme-protecting-our-democracy-upholding-our-values/file-digital-fairness-act)
- **[REG] DSA Article 25.** Regulation (EU) 2022/2065, the Digital Services Act. Article 25 prohibits online platforms from designing interfaces that deceive, manipulate, or materially distort users' ability to make free and informed decisions. (Known literature, not re-fetched this session.) — [EUR-Lex 2022/2065](https://eur-lex.europa.eu/eli/reg/2022/2065/oj). Its scope covers "online platforms" as the DSA defines them; whether a learning app like Papo is one needs legal review. The UCPD and GDPR consent rules apply regardless.
- **[PEER] Harm evidence.** In Allcott, Gentzkow & Song (2022), a randomized trial showed that letting users set screen-time limits substantially reduced use. Their model attributes 31% of social media use to self-control problems. Users are inattentive to habit formation. — [AER](https://www.aeaweb.org/doi/10.1257/aer.20210867); [NBER](https://www.nber.org/papers/w28936); [Brookings/Hamilton Project 2026 policy brief](https://www.brookings.edu/wp-content/uploads/2026/06/20260602_THP_Song_SocialMedia_Paper.pdf)
- **[PRAC/critique] Streak loss.** Users report disappointment and anxiety when they lose a streak, and critics argue streaks trap users when "the streak becomes the point and the learning fades." — [UX Collective: reframing streaks](https://uxdesign.cc/3-reframing-streaks-on-duolingo-5-ideas-for-a-more-healthy-and-flexible-approach-to-language-8fd89545771e); [Yu-kai Chou on streak design](https://yukaichou.com/gamification-study/master-the-art-of-streak-design-for-short-term-engagement-and-long-term-success/); [Medium: 299-day streak](https://medium.com/more-remarkable/what-i-learnt-from-my-299-day-duolingo-streak-and-why-i-never-hit-300-ffa8dc71dc7e)
- **[PRAC] Center for Humane Technology / Time Well Spent.** Its principles: design for users' values rather than engagement time, respect attention, and minimize unintended harms. (Known org, not re-fetched.) — [humanetech.com](https://www.humanetech.com/)

### Inferences
- A clear dividing line follows: **engagement that serves the user's stated goal** (learn German to a level by a date) versus **engagement as an end in itself.** A practical test: would the feature still be kept if it raised DAU but did not raise measured learning outcomes?
- "Penalties for disengagement" in the DFA consultation language could plausibly be read to cover harsh streak resets, guilt-tripping notifications, or decaying rewards. Papo, which operates in Germany and the EU, should design so these mechanics are forgiving and user-controlled.
- Many Papo users may be newcomers to Germany under stress (migration, jobs, bureaucracy). Shame-based nudges are especially inappropriate for this audience.

### Gaps
- DSA Article 25's exact applicability to a non-platform learning app was not verified.
- No peer-reviewed evidence was found on harms from compulsive use of *educational* apps specifically. Harm evidence is from social media.
- Orben & Przybylski's (2019) work on small average wellbeing effects of screen time is relevant context, but was not fetched in this run.

---

## Synthesis: concrete ethical design rules for Papo (inferences built on the findings above)

### A. Daily return loop
1. **Anchor to a user-chosen routine** at onboarding: "After ___ I will do one Papo lesson," for example after Fajr, on the bus, or after dinner. This applies implementation intentions and Wood & Neal's context cues. Notifications go out at that time only.
2. **One daily "today's German" item.** One short lesson plus one real-life item (Amt, work, school, doctor), with a natural end. This is Wordle-style "done for today," not an endless feed.
3. **Forgiving streak.** Count weekly consistency (for example 5 of 7 days) as well as the daily streak. Give free streak repairs, and auto-freeze on declared holidays such as Ramadan nights or Eid if the user chooses. Lally et al. show that a single missed day does not harm habit formation.
4. **Notification budget.** At most 1 push per day, rising to 2 only if the user opts in. Stop pushes after 7 days of silence and send one warm "welcome back anytime" message. Mazal's Groupon experience suggests channels burn out above about one message per day.
5. **Retention metric plus outcome metric.** Track CURR alongside a skill-gain metric. Ship no retention feature that degrades the learning outcome.

### B. Session start and end
6. **Start:** use honest endowed progress (credit the review just done), a 3–5 segment progress bar, and a 2–5 minute default target that can be extended.
7. **Middle:** sequence difficulty so the final item is achievable. Never end on failure.
8. **End (peak-end):** finish with a "can-do" statement, ideally in both Arabic and German. Give a gentle "you're done for today" stop signal and a preview of tomorrow (the Ovsiankina effect). Show no autoplay into the next lesson by default.
9. **Pacing:** use a soft daily cap with a suggestion to stop after a long binge, based on Duolingo's finding that bingeing predicts abandonment.

### C. Investment features (stored value that belongs to the user)
10. **A personal word bank and phrasebook** built from the user's own life (job, city, family), plus recordings of their own speech over time ("listen to yourself in month 1 vs month 3"). These use the IKEA and endowment effects with real value to the user.
11. **Exportability.** The user can export vocabulary and progress. Switching costs should come from value, not lock-in.
12. **Monthly and yearly "Papo Wrapped"** recap, shareable, centered on real abilities gained.
13. **Social features as opt-in:** cooperative goals (friend or family pairs, study circles) rather than default competitive leagues. Leagues are optional, with no demotion shaming. Duolingo's +17% learning-time result is a reason to offer leagues, not to force them.

### D. Forbidden (aligned with FTC 2022, DSA Art. 25, and the DFA "addictive design" direction)
14. No guilt or shame copy, such as crying mascots or "you're letting X down." No fake urgency, countdown timers or "streak dies in 10 min" alarms beyond the one opted-in reminder.
15. No variable-ratio loot boxes or gambling-like rewards. No currencies sold to protect streaks, and no paywalled streak repair.
16. No infinite feed or autoplay of lessons. No hidden "stop" control.
17. No hiding trial-to-paid conversion. No hard-to-cancel subscriptions. No pre-ticked options.
18. No decaying progress or "losing" earned vocabulary to force a return.
19. For users under 18: no competitive leagues by default, no night-time notifications, and engagement features set to off by default (anticipating the DFA).
20. A user-set daily time limit and "quiet hours" are always available. Allcott et al. show that self-set limits work.

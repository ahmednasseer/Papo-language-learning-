# Onboarding, Activation and First-Session Experience for Consumer Learning Apps (for Papo: German for Arabic speakers, Goethe exam goal)

Labels used below: **[Evidence]** = peer-reviewed study or company-published A/B result with numbers; **[Industry]** = vendor/benchmark/practitioner data (Amplitude, Appcues, Userpilot, Adapty, Mobbin, Airship, OneSignal, Lenny's); **[Opinion]** = practitioner advice without data. Company-reported A/B numbers (Duolingo blog) are self-reported and not independently audited.

## 1. Time-to-value and activation: what the "aha moment" is, and does early value predict retention?

### Takeaway
The activation ("aha") milestone is the earliest point where experiencing value predicts long-term retention; for Duolingo-style learning apps that milestone is "completed the first lesson" (and soon after, a short streak). Duolingo's strongest single onboarding result was moving signup *after* the first lesson (~+20% DAU), and industry data shows early activation and 3-month retention are strongly correlated.

### Cited Findings
- [Industry] Lenny's Newsletter defines the activation milestone ("aha moment") as "the earliest point in your onboarding flow that, by showing your product's value, is predictive of long-term retention"; recommended method: brainstorm candidate moments, regress for a retention inflection, then run experiments to confirm causation — [Lenny's Newsletter, "How to determine your activation metric"](https://www.lennysnewsletter.com/p/how-to-determine-your-activation)
- [Industry] Lenny's activation survey (500+ products): average activation rate 34%, median 25% (SaaS: avg 36%, median 30%). Figures from a summary; consumer-specific breakdown not verified — [Lenny's Newsletter, "What is a good activation rate" (2022)](https://www.lennysnewsletter.com/p/what-is-a-good-activation-rate). PostHog notes the ranges are "extremely wide" and of limited use — [PostHog newsletter](https://posthog.com/newsletter/wtf-is-activation)
- [Industry] Lenny's 6-month retention targets (2022): consumer subscription ~40% good / ~70% great; consumer social ~25% / ~45% — [Lenny's Newsletter, PMF post](https://www.lennysnewsletter.com/i/48314350/how-do-i-know-if-i-have-product-market-fit)
- [Industry] Amplitude benchmark data (10,600+ products): 69% of products that were top performers in early activation were also top performers in 3-month retention (correlation, not causation). Reaching a 7% day-7 return rate puts a product in the top 25% for activation; median 3-month retention ~3–4%, top 10% ~17.5–18.5% (figures vary across Amplitude pages) — [Amplitude, "The 7% retention rule explained"](https://amplitude.com/blog/7-percent-retention-rule); [Amplitude Benchmarks](https://amplitude.com/benchmarks/product-performance); [Amplitude, time-to-value drives retention](https://cohort.lab.amplitude.com/blog/time-to-value-drives-user-retention)
- [Evidence, company-reported] Duolingo (Gina Gotthilf, VP Growth): moving the signup screen back a few steps so people try a lesson first raised DAUs ~20%; later refinements of "soft" vs "hard" signup walls added a further +8.2% DAU — [First Round Review, "The tenets of A/B testing from Duolingo's master growth hacker" (2017)](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- [Industry] Duolingo's signup screen appears after the first lesson; postponing registration until users must register to progress is a recognized tactic — [Taplytics, "How Duolingo A/B tested delayed sign-ups"](https://taplytics.com/blog/duolingo-ab-test-onboarding) (page could not be fetched; claims via search snippet only); [Appcues GoodUX, Duolingo onboarding](https://goodux.appcues.com/blog/duolingo-user-onboarding)
- [Industry] Appcues defines activation as the moment a new user first experiences the product's value — [Appcues, define value](https://appcues.com/product-adoption-academy/value-first-onboarding/define-value)
- [Opinion] A growth consultant describes an app with >90% onboarding completion that still lost most users by day 2 — onboarding completion is not activation — [Price Power podcast transcript](https://share.transistor.fm/s/ffb0df87)

### Inferences
- For Papo, a good activation candidate is "finished first micro-lesson AND heard/said a German phrase correctly within session 1", with a secondary milestone "returned on D1" and "3-day streak". Validate by regression against D30 retention once data exists (Lenny's method).
- Lesson-before-account (deferred signup) is the single best-supported onboarding lever for learning apps; Papo should put a real lesson before any account wall.

### Gaps
- No public Duolingo number isolating D1/D7 retention (as opposed to DAU) from deferred signup.
- No verified consumer-education-specific activation benchmark; the frequently quoted "Duolingo D1 = 55% vs education 18.8%" comes from a vendor blog and could not be verified.

## 2. Onboarding patterns: personalization questions, commitment, endowed progress, placement, length, account wall, permissions

### Takeaway
Short, purposeful questions that visibly shape the plan raise uptake ("this is for me"); a non-threatening placement check matters (Duolingo doubled placement tests by renaming "test" to "check your level"); flows are getting longer in paid apps but completion drops with length; notification permission should be primed with a value-explaining screen and asked at a high-intent moment.

### Cited Findings
**Personalization / quiz**
- [Evidence, field experiment] Irrational Labs x Headspace x Purchasely: 5 onboarding variants for free-trial users. A short "perceived fit" quiz roughly doubled course starts (≈31.25% control → 62.97%); the quiz alone added 7.6 pp over a default-to-Basics condition; a precommitment/implementation-intention variant raised app opens +7.5% and unique open-days +4%. BUT no variant significantly increased active meditation days — onboarding moved starts, not the hard behaviour. Asking questions made identical content feel "right for me"; fully personalized matching did not beat the default course — [Irrational Labs case study](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/) (page dated ~2026)
- [Industry] Adapty "State of Onboarding 2026" (Nov 2025–Oct 2026 data, top 50 US apps per category): median onboarding = 5 screens; Education averages 9, Health & Fitness 12. Completion 89.7% for 1–5 screens vs 62.8% for 21+ screens; yet 21+ screen flows earned ~$1.39 per open vs $0.36 for 1–5 (correlation; long flows are typical of subscription apps). 52% of top apps personalize; 46% ask questions; 33% of apps with a quiz never play answers back ("plan ready" screen); 14 of 20 top apps put the first paywall at the end of onboarding — [Adapty, State of Onboarding 2026](https://adapty.io/state-of-onboarding/report/)
- [Industry] Mobbin study of 1,460 flows / 986 apps: average 25 screens (range 3–187); Education averages 29 screens (σ 18.4, n=37); Duolingo's flow counted at 76 screens (counting every screen incl. permission prompts and lesson screens). Methodology differs from Adapty (hence different numbers) — [Mobbin, "The long onboarding"](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows)
- [Industry] Noom's web funnel runs ~96–113 screens / 10–15 minutes; Calm's quiz ~4–6 questions; no controlled conversion data published — [RevenueCat, web-to-app onboarding funnel](https://www.revenuecat.com/blog/growth/web-to-app-onboarding-funnel)
- [Industry] Speak: onboarding is an AI-tutor conversation leading to personalized lesson recommendations; paywall after the initial quiz — [ScreensDesign, Speak](https://screensdesign.com/showcase/speak-learn-spanish-french). Speak's signup-day email nudges to the first lesson — [Sequenzy, Speak emails](https://www.sequenzy.com/email-examples/brands/speak)

**Placement test**
- [Evidence, company-reported] Duolingo Japan research: learners with prior English skipped the "placement test" because "the word 'test' scares me", started too low, got bored and quit. Renaming to "check your English level" doubled placement tests taken and increased retention; shipped globally. Also: under-13 registration rate 62% vs 90% for others, fixed globally — [Duolingo blog, "Lessons from Asia" (Feb 2, 2021)](https://blog.duolingo.com/lessons-from-asia-turning-local-research-into-global-experiments)

**Endowed progress / commitment devices**
- [Evidence, peer-reviewed] Nunes & Drèze (2006, Journal of Consumer Research) car-wash field experiment: a 10-stamp card with 2 stamps pre-filled vs an 8-stamp blank card (same effort): 34% vs 19% completion; effect depends on the reason given for the endowment — [USC-hosted paper PDF](https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf); [Coglode summary](https://www.coglode.com/nuggets/endowed-progress-effect)
- [Evidence, company-reported] Duolingo "Streak Wager" (commitment device) produced significant gains in D1, D7, D14 retention, D7 most (+14%) — [Duolingo engineering, "How streaks keep learners committed"](https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
- [Evidence] Implementation-intention precommitment in Headspace onboarding: +7.5% app opens, +4% open-days (effect faded after 2–3 days) — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)

**Tutorials / screens before value**
- [Evidence, usability study] NN/g quantitative test (70 users, 4 apps with deck-of-cards tutorials): users who skipped tutorials had slightly higher task success (94% vs 91%), higher ease ratings (5.49 vs 4.92) and similar time. NN/g: skip onboarding when possible, invest in usable UI, teach in context — [NN/g, Mobile tutorials](https://www.nngroup.com/articles/mobile-tutorials/); [NN/g, Mobile app onboarding](https://www.nngroup.com/articles/mobile-app-onboarding/)

**Notification permission priming**
- [Industry] OneSignal 2024 benchmarks: Education apps average ~37.1% push opt-in on iOS, ~39.7% on Android; recommends reusing iOS pre-permission prompt on Android — [OneSignal Mobile App Benchmarks 2024](https://onesignal.com/mobile-app-benchmarks-2024)
- [Industry] Airship 2026: with Android 13+ runtime permission, iOS/Android opt-in now near parity; success depends on value exchange and timing prompts at high-intent moments — [Airship, Push Benchmarks 2026](https://www.airship.com/mobile-app-push-notification-benchmarks-for-2026/)
- [Industry] Adapty: 39% of top apps include a notification permission warm-up screen — [Adapty 2026](https://adapty.io/state-of-onboarding/report/)
- [Industry] Airship reports the NHL raised iOS opt-in 36% by adding a soft ask before the OS prompt; Plotline claims priming gives 2–3x opt-in (unsourced vendor claim) — [Airship, Getting the opt-in](https://www.airship.com/blog/mobile-app-marketing-how-to-series-getting-the-opt-in); [Plotline](https://www.plotline.so/blog/how-to-improve-push-notification-opt-in-rates)
- [Evidence, company-reported, no numbers] Duolingo: notifications are "one of the biggest factors" in habit formation; Japanese learners were 50% less likely to opt in; Duolingo ran global tests moving the opt-in prompt, changing its pitch, and adding prompts in new contexts (e.g., leaderboard promotion, running out of hearts). A similar method on Spanish speakers showed no opt-in increase — [Duolingo blog, Lessons from Asia (2021)](https://blog.duolingo.com/lessons-from-asia-turning-local-research-into-global-experiments)
- [Opinion] Duolingo growth lead: frame reminders around the user's goal ("Reach your goal today") rather than "Come back to Duolingo" — [First Round Review (2017)](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)

### Inferences
- 4–6 meaningful questions (goal exam level, reason, current level, daily minutes, reminder time) is within the industry median for education (Adapty: 9 screens) while keeping completion near the ~90% band; each answer should be played back in a "your plan" screen (most apps skip this).
- For Arabic speakers, wording like "check your level" (تحقق من مستواك) rather than "اختبار" mirrors Duolingo's Japan result; many Papo users will have some school/Goethe-course German and will churn if placed too low.
- Mic permission is "just-in-time": request when the first speaking exercise appears, with a one-line explanation; notification permission should come after the first lesson's success screen, tied to the user's chosen reminder time and goal.

### Gaps
- No public numeric result for Duolingo's own notification-permission flow experiments.
- No peer-reviewed study on mic-permission priming opt-in rates; no Babbel/Blinkist/Calm controlled onboarding results found.
- Social login effect on signup conversion: no verified source found in this pass.

## 3. First-week retention drivers: D1 triggers, first streak, pushes/emails, early wins, avoiding overwhelm

### Takeaway
The first streak is the strongest documented first-week lever in language learning: make it easy to extend (one lesson counts), celebrate early increments, and send a goal-framed reminder ~a day after the last session. A 7-day streak is the key threshold.

### Cited Findings
- [Evidence, company-reported] A new streak-extension animation (with milestone-day specials) increased the chance a brand-new learner was still using Duolingo 7 days later by +1.7%; learners reaching a 7-day streak are 3.6x more likely to complete their course; allowing 2 equipped Streak Freezes +0.38% daily active learners without increasing days off — [Duolingo blog, "How the streak builds habit" (Jan 31, 2022)](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- [Evidence, company-reported] Decoupling the streak from the daily goal (one lesson extends the streak): +3.3% D14 retention, +1% DAU, +10.5% learners on a streak in 20 days; share of new daily learners on a streak +19%; 7+ day streakers +40% — [Duolingo blog, "Improving the streak" (Nov 19, 2020)](https://blog.duolingo.com/improving-the-streak)
- [Evidence, company-reported] Learners with a 7-day streak are 2.4x more likely to use the app the next day; habit-framed copy ("Reach a 7 day streak to start building a daily habit") outperformed streak-focused copy — [Duolingo blog, "Putting in work: the habit of language learning"](https://blog.duolingo.com/putting-in-work-the-habit-of-language-learning)
- [Evidence, company-reported] Duolingo: "Hi, it's Duo" personalized notification copy +5% DAU; reminders timed ~23.5 hours after last session; Weekend Amulet +2.1% D7, +4% D14; in-app coach with growth-mindset messages +7.2% D14 retention; badges +2.4% DAU — [First Round Review (2017)](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- [Evidence, peer-reviewed] Yancey & Settles (KDD 2020) "A Sleeping, Recovering Bandit Algorithm for Optimizing Recurring Notifications": Duolingo optimizes daily practice-reminder templates with a bandit that penalizes novelty-only wins; success = lesson within 2 hours of the notification — [Duolingo Research PDF](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- [Industry, practitioner account] Duolingo protected the notification channel: no increase in notification volume without strong justification and CEO approval; 10-day streak correlated with lower drop-off; the streak-saver notification was the first big streak win — [Jorge Mazal, Lenny's Newsletter (Feb 28, 2023)](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- [Evidence] Headspace: in-onboarding implementation intentions raised return visits, but effect faded within 2–3 days; returning users struggled to find their course on the Today screen (a planned one-tap "continue" modal was cut) — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
- [Opinion/critique] Streak loss can feel punishing; independent thesis finds streak behaviour is not driven by perceived learning value — [uxdesign.cc critique](https://uxdesign.cc/3-reframing-streaks-on-duolingo-5-ideas-for-a-more-healthy-and-flexible-approach-to-language-8fd89545771e); [Lund University student thesis](https://lup.lub.lu.se/student-papers/record/9238652/file/9238707.pdf)

### Inferences
- Papo D1 trigger: one goal-framed push ~23–24h after session 1 ("خطوتك الثانية نحو Goethe A1: 3 دقائق"), plus a "continue where you left off" single button on home (Headspace lesson).
- Make the first 3 days trivially achievable (1 lesson = streak day), add a streak freeze earned by day 3–5, celebrate days 2, 3, 7.
- Overwhelm: show one next action on home, not a catalog.

### Gaps
- No peer-reviewed cognitive-load study specific to app onboarding was retrieved; recommendation rests on NN/g + Headspace findings.
- No verified data on onboarding email cadence effects for learning apps.

## 4. Case studies with numbers (summary table)

### Takeaway
Duolingo is the only learning app with a rich set of published numbers; Headspace (via Irrational Labs) gives a rigorous onboarding experiment; Noom/Calm/Speak/Babbel/Blinkist mostly have teardowns, not results.

### Cited Findings
| App | Change | Result | Type | Source |
|---|---|---|---|---|
| Duolingo | Signup moved after first lesson | ~+20% DAU; soft/hard wall tweaks +8.2% DAU | Company-reported | [First Round 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo | "Placement test" → "check your level" | 2x placement tests, retention up | Company-reported | [Duolingo blog 2021](https://blog.duolingo.com/lessons-from-asia-turning-local-research-into-global-experiments) |
| Duolingo | Streak animation for new learners | +1.7% D7 still active | Company-reported | [Duolingo blog 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit) |
| Duolingo | Streak ≠ daily goal | +3.3% D14 | Company-reported | [Duolingo blog 2020](https://blog.duolingo.com/improving-the-streak) |
| Duolingo | Streak Wager | D7 +14% | Company-reported | [Duolingo eng.](https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals) |
| Duolingo | Leagues/leaderboards | +17% learning time, 3x highly engaged learners, D1/D7 up significantly | Practitioner account | [Lenny's 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth) |
| Duolingo | Growth model (CURR focus) | DAU 4.5x over 4 years; CURR +21%; 7+ day streak share ~3x | Practitioner account | [Lenny's 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth) |
| Duolingo | Home redesign to a guided single "path" (Nov 1, 2022), because learners were unsure how to use the app "correctly" | No published metric | Company blog | [Duolingo blog](https://blog.duolingo.com/new-duolingo-home-screen-design) |
| Headspace | Perceived-fit quiz in onboarding | Course starts ~31%→63%; no meditation-days lift | Field experiment | [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/) |
| Noom | ~96–113 screen web quiz | No controlled data | Teardown | [RevenueCat](https://www.revenuecat.com/blog/growth/web-to-app-onboarding-funnel) |
| Speak | AI-tutor convo onboarding, paywall after quiz | No data | Teardown | [ScreensDesign](https://screensdesign.com/showcase/speak-learn-spanish-french) |
| Industry | Checklist completion (Userpilot, 188 cos, B2B-heavy) | avg 19.2%, median 10.1% | Industry | [Userpilot 2024](https://userpilot.com/blog/?p=197841) |
| Industry | Activation rate (Userpilot, B2B) | avg 37.5% | Industry | [Userpilot](https://userpilot.com/blog/activation-rate-benchmark/) |
| Industry | Appcues checklist target | 60–70% "solid"; <50% structural problem (unsourced) | Opinion | [Appcues](https://www.appcues.com/blog/user-onboarding-metrics-and-kpis) |

### Inferences
- Duolingo's pattern of results: small (+1–5%) compounding wins from many experiments; Papo should instrument for continuous A/B tests rather than expect one big redesign win.
- Headspace shows onboarding can double "starts" without moving the real habit — Papo must measure D7/D30 lessons completed, not onboarding completion.

### Gaps
- No verified Babbel, Calm, Blinkist or Noom numeric onboarding results found. Userpilot/Appcues benchmarks are B2B SaaS and transfer poorly to consumer learning apps.

## 5. Empty states, progressive disclosure, feature discovery

### Takeaway
Evidence favours teaching in context and a single guided path over feature tours; Duolingo itself launched leagues, streak mechanics and contextual permission asks as separate, later-surfaced features, and redesigned home into one path because users didn't know what to do.

### Cited Findings
- [Evidence] Tutorials up-front don't improve task performance; teach in context — [NN/g](https://www.nngroup.com/articles/mobile-app-onboarding/)
- [Company blog] Duolingo replaced its skill tree with a step-by-step path (Nov 2022) because learners were unsure if they were using it the "correct" way — [Duolingo blog](https://blog.duolingo.com/new-duolingo-home-screen-design); [Yahoo/press coverage](https://uk.finance.yahoo.com/news/duolingo-language-learning-app-undergoes-135344395.html)
- [Company-reported] Duolingo surfaces the notification opt-in in later contexts (leaderboard promotion, out of hearts), i.e., features/permissions introduced at relevant moments — [Duolingo blog 2021](https://blog.duolingo.com/lessons-from-asia-turning-local-research-into-global-experiments)
- [Practitioner] Leagues produced large engagement gains but were a later-life mechanic aimed at engaged users (CURR) — [Lenny's 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- [Evidence] Headspace: returning users couldn't find their course on the Today page — discoverability of "continue" matters more than new features — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)

### Inferences
- Papo: Day 1 = path + streak only. Leagues after the user has ~3 active days (they need a weekly cohort to compete). AI conversation partner introduced after first speaking success (~D2–3). Live classes / Goethe mock exams introduced ~D7 as an "upgrade path" once the habit exists.
- Empty states (e.g., vocabulary review list, mistakes notebook) should show what will appear and one CTA ("finish a lesson to add words here").

### Gaps
- No quantitative study found on timing of feature unlocks (progressive disclosure) in learning apps.

## 6. Re-onboarding lapsed users and "fresh start" framing

### Takeaway
Resurrected users are numerous but retain worse than new users; re-onboarding should lower intimidation (skills faded, streak lost), re-check level, and use temporal landmarks (new week/month, Ramadan, new term) as "fresh start" hooks.

### Cited Findings
- [Company-reported] Duolingo (Aug 30, 2017): ~5% of DAU on any day are "resurrected" (returned after 30+ days); they are ~20% less likely than new users to be active at D7/D14; a course-launch newsletter spiked resurrected share from 5% to 8% of DAU; returning "can be intimidating and a little bit scary"; Duolingo building a special re-onboarding experience — [Duolingo blog, "Back from the brink"](https://blog.duolingo.com/back-from-the-brink-what-duolingo-learned-about-its-resurrected-users)
- [Practitioner] Duolingo growth model segments: reactivated (7–29 days away) vs resurrected (30+); reactivation rate of inactive WAU (iWAURR) was the 2nd-best DAU lever after CURR — [Lenny's 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- [Company-reported, no results] Duolingo limited-time event let users restore a lost 30+ day streak by doing three lessons in one sitting — [PocketGamer.biz](https://www.pocketgamer.biz/duolingo-is-restoring-lost-streaks-for-a-limited-time-aiming-to-recover-lapsed-users/). Duolingo cited "particular strength in resurrected users" on Q2 2024 earnings call (no figure) — [Insider Monkey transcript](https://www.insidermonkey.com/blog/duolingo-inc-nasdaqduol-q2-2024-earnings-call-transcript-1331767/)
- [Practitioner teardown] Duolingo runs a multi-step welcome-back flow; returning users haven't seen onboarding/paywall in a long time — [Growth Dives](https://growth-dives.kit.com/posts/growth-dives-duolingo-s-6-step-reactivation-experience)
- [Evidence, peer-reviewed] Dai, Milkman & Riis (2014, Management Science 60(10):2563–2582) "The Fresh Start Effect": Google searches for "diet", gym visits and goal commitments rise after temporal landmarks (start of week/month/year, birthdays, holidays), which create a feeling of disconnection from past failures; causal follow-up in Psychological Science (2015) — [Paper PDF (Wharton)](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf); [Wharton Knowledge](https://knowledge.wharton.upenn.edu/article/need-fresh-start-heres-begin/)
- [Evidence] "Slack" in goals (e.g., streak freezes) can be more motivating than rigid rules (Penn/UCLA research cited by Duolingo) — [Duolingo blog 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit)

### Inferences
- Papo win-back: for 7–29 day lapse, a "quick review" (2–3 min) of faded words then resume; for 30+ days, offer "re-check my level" plus a new plan and a fresh-start message timed to a landmark (Sunday/Monday, 1st of month, start of Ramadan / after Eid, new Goethe exam registration window).
- Avoid shame copy about the lost streak; offer a streak-repair challenge.

### Gaps
- No published controlled result on a learning-app welcome-back redesign.

## 7. Concrete onboarding spec for Papo (synthesis)

### Takeaway
Lesson first, account later; 5 short personalization questions with plan playback; "check your level" not "test"; mic asked at first speaking exercise; notifications after first win at chosen time; streak-centric first week; leagues/AI/live classes unlocked progressively.

### Cited Findings
- All design choices below trace to findings in sections 1–6 (Duolingo deferred signup ~+20% DAU [First Round](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker); "check your level" 2x [Duolingo 2021](https://blog.duolingo.com/lessons-from-asia-turning-local-research-into-global-experiments); quiz fit effect [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/); completion vs length [Adapty 2026](https://adapty.io/state-of-onboarding/report/); streak results [Duolingo 2020](https://blog.duolingo.com/improving-the-streak), [2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit); endowed progress [Nunes & Drèze 2006](https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf); fresh start [Dai et al. 2014](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)).

### Inferences
**First session (target: first value < 60–90 s, full session 4–6 min, ~10–12 screens incl. lesson)**
1. Welcome (Arabic RTL, one line: "تعلّم الألمانية واجتز امتحان Goethe" + "ابدأ" and small "لدي حساب"). No signup.
2. Q1 Goal: which Goethe level? (A1 / A2 / B1 / B2 / not sure). Q2 Why: visa/family reunion, study, work, Ausbildung, personal.
3. Q3 Experience: "never studied" / "some words" / "studied before" → if not beginner, offer "تحقّق من مستواك (دقيقتان)" — never call it اختبار.
4. Q4 Daily time: 5 / 10 / 15 / 20 min (default 10; frame as commitment). Optional Q5 exam date (enables countdown plan).
5. Micro-lesson 1 (2–3 min): Arabic-supported, ends with the user hearing and saying "Ich heiße …" — mic permission primer appears right before the first speaking item ("نحتاج الميكروفون لنسمع نطقك"), with a "later" option that switches to tap-to-answer.
6. Success screen: XP, "Day 1 streak", and plan playback: "Your path to Goethe A1: 3% complete" (endowed progress: credit the placement/check and lesson 1 as progress, with a stated reason).
7. Notification primer (custom screen): "When should we remind you?" time picker tied to their daily goal → then OS prompt only if they choose a time.
8. Soft account wall: "Save your progress" (Google/Apple/email); allow 1–2 more lessons before a hard wall (Duolingo soft/hard wall tuning).
9. Home = single path with one "Continue" button; streak visible; everything else hidden.

**Day 1 (same day, later)**: no extra push unless they set an evening time; email (if collected) confirming plan and goal.
**D1 (next day, ~23–24 h after session 1 or at chosen time)**: goal-framed push ("خطوة 2 من خطتك لـ A1"), lesson 2 introduces first review of yesterday's words (early win: "you remembered 8/10"). Celebrate day-2 streak with animation.
**D2–3**: unlock AI conversation partner after first speaking success ("try a 2-minute chat about introducing yourself"); grant first streak freeze at day 3 with explanation; message "Reach a 7-day streak to build a habit".
**D3–5**: introduce leagues/weekly leaderboard (only after ≥3 active days); show vocabulary/mistakes notebook (empty states with CTAs).
**D7**: 7-day streak celebration + progress report vs exam plan; introduce Goethe-format practice item (mini Hören/Lesen task) and live classes / premium mock exams as upgrade path; ask for app rating only after this celebration.
**Permission timing**: mic = first speaking item (session 1); notifications = after first lesson success (session 1), re-ask contextually later (after league promotion, after streak milestone) if declined; no contacts/location.
**Win-back**: 7–29 days → "3-minute refresh" of faded words then resume; 30+ days → "re-check my level" + new plan + streak repair challenge, sent near a fresh-start landmark (week/month start, after Ramadan/Eid, Goethe registration windows); no guilt copy.
**Metrics to instrument**: % finishing lesson 1 in session 1; mic opt-in; push opt-in (benchmark ~37% education iOS per OneSignal 2024); signup after lesson; D1/D7/D30 retention; % reaching 3- and 7-day streak; then regress to choose the activation metric.

### Gaps
- All Papo-specific screen counts/timings are recommendations derived from the evidence, not tested; must be A/B tested with Arabic-speaking users (Duolingo's Spanish vs Japanese opt-in results show cultural variance).

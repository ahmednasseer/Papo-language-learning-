# Retention, premium feel and accessibility for Papo (ethical, no addiction tricks)

Scope: what keeps learners in a language or edtech app for the long term, what makes the app feel premium, and how accessibility signals quality. Everything here is checked against Papo's existing rules: no dark patterns (HAB-08), no random rewards (ECO-07), no guilt or threat notifications (NTF-04), no countdowns (HAB-08), learner-set limits (HAB-07), a streak with free freezes (GAM-01, GAM-03), celebrations of 1.5 s at most (PAP-04), light mode by default (DES-08), and RTL (DES-07). Where common industry practice breaks one of these rules, I flag it as **⚠ CONFLICT**.

Research date: 2026-11-26. I prefer data from 2022–2026, and older numbers are marked **[older]**.

---

## Q1. Retention and uninstalls: what drives D1/D7/D30/D90 and uninstalls in language apps

### Takeaway
Most loss happens on day 1. Android apps lose about 46% of installs within 30 days, most of that on D1, and the usual cause is a gap between what the user expected and what they got. Education-category D30 retention is very low (about 2–8%, depending on the source). The biggest retention gains published for language apps came from stickiness mechanics (Duolingo's CURR) and from personalisation and memory (Praktika, +24% D1). For uninstalls specifically, storage pressure and too many notifications are the most consistent reasons across surveys. No reliable MENA education uninstall figure was found.

### Cited Findings
**Category benchmarks**
- AppsFlyer, "App uninstall report – 2025 edition" (Android only, because iOS uninstall tracking is limited after iOS 15): 30-day uninstall rate was 46.9% in 2023 and 46.1% in 2024. Sample: 2.2K apps, 1.3B installs, 402M uninstalls. "Most uninstalls happen on Day 1", and curves converge after day 20. Named causes: the gap between campaign promises and the real experience (unmet expectations on D1), impulsive installs, limited device storage and privacy concerns. No percentage breakdown by reason, and no education or MENA row on the public page — [AppsFlyer 2025](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/)
- Same report, by country: Germany 50.91%, US 48.02%, UK 47.90%. Emerging South Asian markets are highest (Bangladesh 65.56%, Pakistan 64.58%) — [AppsFlyer 2025](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/)
- Uninstalls run about 22% higher on average for non-organic (paid) users than for organic users — [AppsFlyer 2025](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/)
- Education category: 53% of Android education apps uninstalled within 30 days (period not stated, probably before 2024) **[older / unclear date]** — [Business of Apps summary of AppsFlyer](https://www.businessofapps.com/?p=84048)
- UAE: more than half of Android apps downloaded by UAE consumers are uninstalled in under 30 days (AppsFlyer, Feb 2024). The categories named as highest were lifestyle, finance, shopping and F&B, not education — [Zawya press release](https://www.zawya.com/en/press-release/research-and-studies/over-half-of-android-apps-downloaded-by-uae-consumers-uninstalled-in-under-30-days-appsflyer-research-pp308gme)
- Education D30 retention of about 2% — [Business of Apps, education benchmarks](https://www.businessofapps.com/?p=98187). Another source gives 8.02% D30 for education with inconsistent attribution (AppsFlyer or OneSignal) — [Getstream](https://getstream.io/blog/app-retention-guide). **The sources disagree.** Treat the range as 2–8% and do not quote one number.
- Cross-category D30 medians attributed to Adjust are about 5–7% (secondary sources) — [Lovable guide](https://lovable.dev/guides/what-is-a-good-retention-rate-for-an-app)

**Duolingo (public company, the best source of primary numbers)**
- Q1 2025: DAU 46.6M (+49% YoY), MAU 130.2M, paid subscribers 10.3M (8.9% of LTM MAU). The implied DAU/MAU is about 36% (my calculation). Retention features named: "end-of-day nudges" and visual updates. No effect size was given. The "Dead Duo" campaign drew 1.7B impressions and "a meaningful lift in new and resurrected users" — [Duolingo Q1 2025 shareholder letter (SEC)](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000098/q1fy25duolingo3-31x25share.htm)
- Q2 2026: DAU 58.7M (+23% YoY), paid subscriptions 12.7M (+17%). CURR (the share of current-user DAUs who return the next day) is "at an all-time high", up about one percentage point in a year. The letter credits it to the "Green Machine" testing process, with about 350 changes in every weekly release. Growth is credited to product changes, marketing, and "a one-time event to revive lost streaks" — [Duolingo Q2 2026 results / letter](https://duolingo.gcs-web.com/static-files/3c8277ee-bc94-4f5d-9b77-0db3e46f88b8); [Customer Experience Dive](https://www.customerexperiencedive.com/news/duolingos-user-retention-hits-all-time-high-as-app-boosts-stickiness/827499/). One search summary put CURR at 84%, but I could not confirm that number in the primary text.
- Separating the daily goal from the streak gave +3.3% D14 retention and +19% more new daily learners on a streak — [Duolingo blog, "Improving the streak"](https://blog.duolingo.com/improving-the-streak)
- Learners can equip up to two Streak Freezes at a time — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit). A "21% churn reduction from Streak Freeze" figure that circulates online comes from a student portfolio and has no primary source. **Do not cite it.** — [portfolio case study](https://jiwonvyoo.github.io/portfolio/case/duolingo/duo.html)

**AI speaking apps**
- Praktika: a long-term memory system (the tutor remembers the learner) was followed by **+24% D1 retention** and doubled revenue within a few months (vendor case study) — [OpenAI customer story](https://openai.com/index/praktika)
- Praktika: 20x revenue growth from 2023 to 2024, credited to faster experimentation and better retention, with no retention percentages given — [Amplitude](https://www.amplitude.com/blog/praktika-experimentation-and-revenue-growth). A claim of "$55M ARR, D7 retention up 1.5x" is from an aggregator with no date, so it is unverified — [arr.club](https://www.arr.club/signal/praktika-hit-55m-arr-profitable)
- Speak: no public retention figures found. It has passed 15M users and raised a $78M Series C (Dec 2024) — [pupuweb (secondary)](https://pupuweb.com/why-are-language-learners-moving-away-from-gamified-apps-to-hybrid-ai-tools/)

**Uninstall reasons (vendor surveys, not comparable with each other)**
- 32% delete apps to free up storage and 30% because of too many in-app ads (2023) — [MarketingProfs](https://marketingprofs.com/charts/2023/49361/why-people-delete-apps-from-their-phones)
- CleverTap (n > 2,000): 39% uninstall because they no longer use the app, 28% because of too many ads and notifications, and 20% because of limited storage — [CleverTap](https://clevertap.com/blog/uninstall-apps/)
- Statista, US mobile gamers, Q2 2022: 68% uninstall when the app is no longer relevant, 38% because of poor UX, 35% because of low storage **[older, gaming sample]** — [Statista](https://statista.com/statistics/1351023/us-mobile-gamers-uninstalling-apps-reasons)
- 91% would use an abandoned app again if the issues they disliked were fixed **[older]** — [MarTech](https://martech.org/report-91-percent-use-abandoned-apps-disliked-issues-addressed/)

**Egypt device context**
- Egypt Q1 2024 shipment shares: Samsung 29%, Xiaomi 20%, Realme 15%, Oppo 15%, Transsion 11%. Egypt grew 39% that quarter and was Africa's fastest-growing smartphone market through 2024 (+34% in Q3) — [Business Today Egypt / Canalys](https://www.businesstodayegypt.com/amp/4/4723/Egypt-leads-North-African-smartphone-market-in-Q1-2024-displaying)
- Phones under $100 grew 38% in Q2 2025 across the region. Euromonitor expects prices in Egypt to stay high while inflation persists — [Business Today Egypt / Canalys](https://www.businesstodayegypt.com/amp/4/6653/Egypt-emerges-as-Africa’s-top-smartphone-market-as-region-defies); [Euromonitor](https://euromonitor.com/mobile-phones-in-egypt/report)

### Inferences
- D1 is the decisive day, and its main killer is unmet expectations. Papo's onboarding rules (ONB-01 first lesson before sign-up, ONB-04 first value in under 90 s) aim at exactly this. The store listing must also promise only what the first session delivers (exam path, Arabic explanations).
- A budget-Android market (Xiaomi, Realme, Oppo, Transsion making up about 60% of Egypt shipments) plus storage as a top-3 uninstall reason means app size and cache growth are retention levers, not just engineering hygiene. TEC-02 (30–40 MB) is supported. It should be extended to cap cached audio or downloads and to show the learner a "space used" control.
- Notification fatigue is a documented uninstall cause (28% in CleverTap's survey). Papo's NTF-01 (one per day) and NTF-05 (back off when ignored) are evidence-aligned.
- **⚠ CONFLICT:** Duolingo's "Dead Duo" and guilt-toned mascot marketing, and its streak-revival events built on loss aversion, are presented as growth drivers. Papo's NTF-04 and PAP-02 forbid guilt. The published effect is unquantified ("meaningful lift"), so there is no hard number Papo gives up by refusing it. Papo's equivalent is ONB-08 (a welcoming return path) and GAM-03 (repair and fresh start), with no guilt.
- Praktika's +24% D1 from memory supports SPK-05 (Papo AI remembers the learner) as an ethical retention lever: value-driven, not compulsion-driven.

### Gaps
- No public education-by-MENA (Egypt, KSA, UAE) uninstall or retention figure. The AppsFlyer interactive benchmark pages may have it behind a login.
- No D90 benchmarks for language apps specifically.
- No public retention data from Babbel, Busuu, Memrise or Speak. Babbel's annual reports cover revenue, not retention curves.
- No RAM or storage split for Egypt's low-end segment.
- No uninstall-reason study specific to language apps (for example, "I don't feel I'm learning").

---

## Q2. Feeling of real progress (can-do, exam readiness) versus gamification fatigue

### Takeaway
Evidence that perceived real progress sustains use is mostly indirect: self-report surveys and proficiency studies with high dropout. Evidence that points, badges and leaderboards wear off or backfire is more direct. Effects of gamification fade after about 4 weeks in a longitudinal study, and a qualitative Duolingo study documents "gamification misuse" (chasing XP instead of learning). This supports Papo's direction (STR-02, MOT-04, EXM-02). It does not prove a specific uplift from can-do statements.

### Cited Findings
- Michigan State study of Babbel (n = 85): of learners who studied at least 6 hours, 69% gained at least one proficiency sublevel; at 15 hours or more, 75%. **36% of participants who started quit** **[older, 2019–2020]** — [MSU Today](https://msutoday.msu.edu/news/2019/new-study-gives-insight-on-effectiveness-of-language-learning-apps); [ScienceDaily](https://www.sciencedaily.com/releases/2020/06/200609095027.htm)
- Open University survey of 4,095 Busuu users: more than 82% agreed the app helped them improve. This is self-reported perceived progress **[older]** — [Busuu / Open University](https://blog.busuu.com/open-university-research-study/)
- Busuu's own study (1,205 learners over 2 months, free vs Premium) reports better speaking for Premium. It is company-published — [Busuu blog](https://blog.busuu.com/?p=28081)
- Hadi Mogavi et al., L@S 2022, "When Gamification Spoils Your Learning": 9 years of Duolingo forum data plus 15 interviews. It defines "gamification misuse" as users fixating on game elements and being distracted from learning. Harms named: learning capacity, well-being, even ethics. Causes: competitiveness, overindulgence in playfulness, herding — [arXiv 2203.16175](https://arxiv.org/abs/2203.16175)
- A systematic mapping of negative gamification effects in education software found badges, leaderboards, competitions and points the most often reported culprits — [arXiv 2305.08346](https://arxiv.org/pdf/2305.08346)
- Rodrigues et al. (2022, 14-week study, university students, not language): the gamification effect weakened after about 4 weeks, followed by a later "familiarization" benefit — [IJETHE, doi 10.1186/s41239-021-00314-6](https://www.doi.org/10.1186/s41239-021-00314-6)
- Luo (2023) systematic review: gamification for foreign-language learning is "promising", but few studies test its effectiveness specifically — [PMC10135444](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10135444/)
- A micro-learning vocabulary study found use highest on day 1 and declining over 7 days, which the authors read as a possible novelty effect — [arXiv 2109.07944](https://arxiv.org/pdf/2109.07944)
- Duolingo itself found that decoupling the streak from the daily XP goal raised D14 retention (+3.3%). Making the habit easier to keep beat making the target harder — [Duolingo blog](https://blog.duolingo.com/improving-the-streak)

### Inferences
- Papo's segment (Goethe exam takers, STR-01) has an external, dated goal. Showing exam readiness per section (EXM-02) and CEFR ranges (EXM-03) turns "am I learning?" into a visible answer. That targets the "not relevant or not learning" uninstall reason directly. This is an inference; there is no direct A/B evidence for it.
- The "about 4 weeks" fade lines up with MOT-05 (expect a motivation dip at A2/B1). Progress signals should change form over time (unit milestone, then can-do, then a mock exam) rather than relying on the same XP counter.
- The MSU 36% dropout figure shows that efficacy alone does not retain. Habit scaffolding (HAB-01, HAB-02) is still needed.
- **⚠ CONFLICT:** leaderboards are an industry staple (Duolingo leagues) but are the element most linked to misuse. Papo already keeps them optional, level-grouped, promotion-only and closable in one tap (GAM-05, GAM-06), and runs a 5% no-game holdout (MSR-05), which is the right way to measure them.

### Gaps
- No controlled study measuring retention uplift from can-do statements or readiness meters in a consumer language app.
- No Duolingo or Babbel public data on whether "proficiency reports" (e.g., Duolingo Score) change retention.

---

## Q3. Craft and polish perceived as premium

### Takeaway
Platform guidance agrees: haptics should be short, sparse, match the visual, and use system patterns. Motion should be brief. Loading indicators should match the wait type (skeletons for full-page loads under about 10 s, progress bars for processes). The strongest quantified link between "polish" and ratings is stability: crashes and ANRs relate to 1-star reviews and Play visibility. Evidence that micro-interactions raise retention is mostly practitioner opinion, with no controlled studies.

### Cited Findings
**Haptics and sound**
- Apple HIG, Playing haptics: "Avoid overusing haptics". Prefer short haptics for discrete events. Use system feedback generators (notification, impact, selection) and standard controls that play system haptics. Custom haptics are mostly for games — [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/playing-haptics)
- Overuse "can cause confusion and diminish the feedback's significance" — [Apple developer docs](https://developer.apple.com/tutorials/data/documentation/applepencil/playing-haptic-feedback-in-your-app.md)
- WWDC 2021: reserve haptics and audio for significant moments. Match haptic intensity and sharpness to the accompanying animation — [WWDC21 session 10278](https://developer.apple.com/videos/play/wwdc2021/10278)

**Perceived performance**
- NN/g: skeleton screens are for full-page loads with waits under about 10 s. Use progress bars for uploads, downloads and conversions. Skeletons "do not replace performance-optimization" — [NN/g, Skeleton screens](https://nngroup.com/articles/skeleton-screens/); [NN/g video](https://www.nngroup.com/videos/skeleton-screens-vs-progress-bars-vs-spinners/)
- Counter-evidence: Viget's small mobile test found spinners were perceived as *shorter* than skeletons. The sample was too small to conclude anything — [Viget](https://viget.com/articles/a-bone-to-pick-with-skeleton-screens)

**Stability → ratings**
- Google Play: user-perceived crash and ANR rates are "core vitals". Apps over the bad-behaviour thresholds are "likely to be less discoverable". Thresholds change, so check the current Play Console — [Play Console Help](https://support.google.com/googleplay/android-developer/answer/9844486); [Android Developers Blog 2022](https://android-developers.googleblog.com/2022/10/raising-bar-on-technical-quality-on-google-play.html)
- Gram Games (Merge Dragons!): crashes per player fell about 65–70% after fixes found with Android vitals, and 1-star reviews fell about 50%. This is a self-reported before/after case study — [Google Play case study](https://play.google.com/console/about/gramgames-casestudy/)
- Instabug 2023 benchmark: correlation between crash-free sessions and star rating. About 99.7% crash-free sessions is suggested as the floor for 3 stars, and about 4 ANRs per 10K sessions as where ratings begin to suffer (vendor, correlational) — [Instabug](https://www.instabug.com/mobile-app-stability-outlook-2023)
- Users filter by star rating, so apps below 4.0 can drop out of filtered results (consultancy, survey-based) — [Phiture](https://phiture.com/asostack/how-poor-app-health-affects-visibility-and-conversion/)

### Inferences
- "Premium" for Papo should mean restraint and reliability, not ornament. That matches LRN-06 (no decoration that steals attention), PAP-03 and PAP-04 (short Papo motion, celebrations of 1.5 s at most), and DES-06 (50–400 ms motion, reduced-motion support).
- Haptic vocabulary: use 3 system patterns at most (selection on choosing an option, success notification on correct, a soft or warning pattern on wrong), never continuous, and never on speaking exercises where FBK-07 bans the red X or buzzer. A haptic toggle should be separate from sound.
- Loading: lessons should be prefetched (TEC-01 offline-first already implies this) so the in-lesson path never shows a loader. Skeletons belong only on the first home load. Progress bars with real percentages go on content-pack downloads, and a cancel option goes on uploads (speaking audio).
- Stability is the most measurable "polish → rating" lever. A crash-free target of at least 99.8% sessions and the Play ANR threshold as a release gate are reasonable 🔵 defaults.
- **⚠ CONFLICT (soft):** much industry "delight" advice pushes longer confetti and reward animations and celebratory sound loops. Papo's PAP-04 caps these at 1.5 s, which fits Apple's "avoid overuse".

### Gaps
- No peer-reviewed study linking micro-interactions or animations to retention or ratings in edtech.
- No study of sound design for correct/wrong feedback and its effect on anxiety (relevant to SPK-02 and FBK-07). Only practitioner sources exist.
- Material 3 motion and haptics specs were not fetched in this pass. Use the Android haptics design principles and M3 motion docs directly when writing CRF rules.
- Optimistic UI: no controlled perceived-performance study was found in this pass.

---

## Q4. Accessibility and inclusivity as a quality signal

### Takeaway
About 1 in 6 people live with a significant disability, so accessibility is a mainstream quality issue. WCAG 2.2 adds mobile-relevant AA criteria (24×24 target minimum, no cognitive tests at login). "Dyslexia fonts" do not help, but spacing does. Mixed Arabic–German text is a known bidi risk for screen readers, and it needs Unicode isolation and language tagging. No data were found that directly link accessibility to app ratings or retention.

### Cited Findings
- WHO: about 1.3 billion people, 16% of the population (1 in 6), live with significant disability. The number is growing with longer lives and non-communicable diseases — [WHO fact sheet](https://www.who.int/News-Room/Fact-Sheets/Detail/Disability-and-Health); [WHO Global report on health equity 2022](https://www.who.int/publications/i/item/9789240063600)
- WCAG 2.2 adds 9 success criteria over 2.1 — [W3C, What's new in 2.2](https://w3.org/WAI/standards-guidelines/wcag/new-in-22/). Mobile-relevant AA ones:
  - 2.5.8 Target Size (Minimum): 24×24 CSS px, or spacing that keeps a 24 px circle clear. 44×44 is the AAA level (2.5.5) — [Deque, WCAG 2.2 for native mobile](https://www.deque.com/blog/what-wcag-2-2-means-for-native-mobile-accessibility/); [Smashing Magazine](https://smashingmagazine.com/2024/07/getting-bottom-minimum-wcag-conformant-interactive-element-size/)
  - 3.3.8 Accessible Authentication (Minimum): no cognitive function test (recall a password, solve a puzzle) at any login step unless an alternative or assistance exists (password managers, passkeys, copy-paste) — [Deque](https://www.deque.com/blog/what-wcag-2-2-means-for-native-mobile-accessibility/). Note: one Deque translation numbers it 3.3.7; W3C uses 3.3.8, and 3.3.7 is Redundant Entry.
  - WCAG targets web content. Applying it to native apps is an interpretation, though the UK government requires A/AA for mobile apps — [Deque](https://www.deque.com/blog/what-wcag-2-2-means-for-native-mobile-accessibility/)
- Dyslexia fonts: OpenDyslexic gave no gain in reading rate or accuracy versus Arial or Times, and no participant preferred it (n = 12, small) — [Wery & Diliberto 2017, PMC5629233](https://pmc.ncbi.nlm.nih.gov/articles/PMC5629233). A 2026 meta-analysis found no consistent or reliable effect of dyslexia-friendly fonts on speed or accuracy — [Azzarello et al. 2026 (Strathclyde)](https://strathprints.strath.ac.uk/97732/1/Azzarello-etal-AD-2026-Does-font-improve-reading-in-dyslexic-children-meta-analysis.pdf). Where gains appeared (Marinus 2016), they came from **letter and word spacing**, not the typeface — [Shanahan on Literacy / Reading Rockets](https://www.readingrockets.org/blogs/shanahan-on-literacy/what-about-special-fonts-kids-dyslexia-or-other-reading-problems)
- Bidi and screen readers: mixing LTR and RTL runs, especially when each word sits in its own span, can break line detection and reading order for screen readers — [Mozilla Bugzilla #1468960](https://bugzilla.mozilla.org/show_bug.cgi?id=1468960). Mixed Arabic+English paragraphs have been garbled by screen readers in exported documents — [Adobe Community](https://community.adobe.com/t5/acrobat/rtl-and-ltr-text-in-the-same-paragraph/m-p/10178451). The W3C Arabic gap analysis notes that Unicode isolates (RLI, LRI, FSI, PDI) are available for inline direction runs and lists bidi support as an open area — [W3C alreq-gap](https://www.w3.org/TR/alreq-gap/). Compose applies standard BiDi rules and keeps logical reading order — [Kotlin docs](https://kotlinlang.org/docs/multiplatform/compose-rtl.html)

### Inferences
- Papo already exceeds WCAG 2.2 AA on targets (DES-03 48 dp is far above 24 px and near the 44 AAA level) and on text scaling (DES-02 at 200%). DES-05 (colour plus mark plus sentence) covers 1.4.1, Use of Colour.
- New, Papo-specific need: every German string inside Arabic UI should be wrapped in a bidi isolate and tagged with locale `de` (Android `LocaleSpan`, iOS `accessibilityLanguage`). TalkBack or VoiceOver then switches to a German voice and does not read "der Tisch" with Arabic phonetics or scramble the order. This is an inference from the bidi evidence; it was not tested.
- Dyslexia option: offer spacing controls (letter, word, line) and a toggle for a clear sans font. Do **not** ship "OpenDyslexic" as a feature claim.
- 3.3.8 fits ONB-01 (lesson before account). Login should support passkeys, Google or Apple sign-in, or a magic link, and allow paste into OTP fields.
- Older or low-literacy learners: audio for every instruction (LRN-07 already pairs audio with text), icons with labels, and no time limits (HAB-08 already bans countdowns, which also satisfies WCAG 2.2.1 Timing Adjustable).

### Gaps
- No study found that directly links accessibility quality to app-store ratings or retention.
- No TalkBack- or VoiceOver-specific Arabic+German test reports. Papo needs an in-house test on Samsung, Xiaomi and iPhone.
- No data on dyslexia prevalence among Arabic readers, or on low-literacy share among adult Goethe-exam candidates.

---

## Q5. App store ratings drivers and review replies

### Takeaway
Replying to reviews measurably raises ratings: about +0.7 stars on average for the reviews replied to, per Google. Stability is the other big lever. No primary source was found that isolates what 4.7+ edtech apps do differently.

### Cited Findings
- Google Play Console: responding to a negative review can raise that rating by **+0.7 on average** — [Play Console, Reviews](https://play.google.com/console/about/reviews/)
- Hassan et al. (academic, cited by Appbot): 4.4% of reviewers who got a response raised their rating, versus 0.7% without a response — [Appbot](https://appbot.co/blog/increase-app-ratings-and-improve-app-reviews/)
- Crash and ANR fixes cut 1-star reviews by about 50% in one case — [Google Play case study](https://play.google.com/console/about/gramgames-casestudy/)
- Ratings below 4.0 can drop out of user filters — [Phiture](https://phiture.com/asostack/how-poor-app-health-affects-visibility-and-conversion/)

### Inferences
- Reply to every 1–3★ review within about 48 h, in the reviewer's language (Egyptian, Gulf, MSA), naming a concrete fix or next step. The tone should follow FBK-03 (about the issue, not the person) and LNG-01.
- Ask for ratings only after a real milestone (a unit mastered, a mock-exam section passed), never after a mistake, and through the native in-app review API (it is rate-limited, so it cannot nag). **⚠ CONFLICT:** "review gating" (pre-asking "do you like us?" and sending only happy users to the store) is a common industry trick. It is against Google Play and Apple policy and is a dark pattern, so Papo should not do it.

### Gaps
- No public breakdown of rating drivers for 4.7+ language apps (Duolingo, Busuu, Praktika). A review-mining study (e.g., using `replica/verdict.md` data) would fill this.
- No data on how quickly a reply must come to have an effect.

---

## Proposed rules (one line each; ✅ = already covered by an existing rule, 🆕 = new, ➕ = extends an existing rule)

Evidence key: 🟢 strong or primary data · 🟡 moderate, vendor or correlational · 🔵 tunable default or reasoned choice

### RET — retention (new area, or fold into HAB, ONB or MSR)
| # | Rule title | Evidence | Status |
|---|---|---|---|
| RET-01 | أول يوم هو اللي بيحسم - التطبيق يدّي في أول جلسة نفس اللي وعد بيه في المتجر بالظبط | 🟢 (AppsFlyer: most uninstalls on D1, unmet expectations) | ➕ ONB-01/ONB-04 + store copy |
| RET-02 | المتعلم يشوف كل أسبوع دليل إنه اتعلم (جاهزية الامتحان وجمل «أقدر أعمل»)، مش نقط وبس | 🟡 (perceived progress; gamification fade ~4 weeks) | ➕ EXM-02, MOT-03, HAB-06 |
| RET-03 | Papo AI بيفتكر المتعلم، والذاكرة دي ميزة رجوع أساسية | 🟡 (Praktika +24% D1, vendor) | ✅ SPK-05 |
| RET-04 | حجم التطبيق والكاش ليهم حد، والمتعلم يشوف المساحة اللي واخدها ويقدر يمسحها | 🟡 (storage is a top-3 uninstall reason; budget-Android market) | ➕ TEC-02 |
| RET-05 | تقليل الإشعارات لما المتعلم يتجاهلها، لأن كترتها سبب حذف | 🟡 (28% uninstall over ads and notifications) | ✅ NTF-01, NTF-05 |
| RET-06 | الرجوع بعد الغياب بترحيب وبداية جديدة، من غير ذنب ولا حملات «الطائر الزعلان» | 🔵 (Duolingo effect not quantified; ethics) | ✅ ONB-08, GAM-03, NTF-04 |
| RET-07 | بنقيس D1/D7/D30/D90 لكل مصدر تحميل لوحده (organic ضد مدفوع) | 🟢 (non-organic uninstalls run about 22% higher) | ➕ MSR-03 |

### CRF — craft and polish (new area, or fold into DES, TEC)
| # | Rule title | Evidence | Status |
|---|---|---|---|
| CRF-01 | الاهتزاز بـ 3 أنماط نظام بس (اختيار، صح، غلط ناعم)، قصير، وليه مفتاح لوحده | 🟢 (Apple HIG) | 🆕 |
| CRF-02 | مفيش اهتزاز ولا صوت غلط في تمارين الكلام | 🔵 | ✅ FBK-07 (extend to haptics) |
| CRF-03 | الدرس ما يظهرش فيه تحميل أبدًا - كل حاجة بتتجهز قبلها | 🟡 (NN/g; offline-first) | ➕ TEC-01 |
| CRF-04 | الهيكل (skeleton) لتحميل الصفحة الأول بس، وشريط بنسبة حقيقية للتنزيلات | 🟡 (NN/g; contradictory Viget test) | 🆕 |
| CRF-05 | الثبات شرط للنشر - جلسات من غير crash ≥ 99.8% وANR تحت حد Google Play | 🟡 (Play vitals; Instabug correlation; Gram Games case) | 🆕 (🔵 thresholds) |
| CRF-06 | كل شاشة ليها حالة فاضية وحالة غلط وحالة أوفلاين مكتوبين، وكل واحدة فيها الخطوة الجاية | 🔵 (practice; FBK-02 logic) | 🆕 (GOV-05 «تعريف التمام») |
| CRF-07 | الحركة قصيرة وبتحترم «تقليل الحركة»، والاحتفال 1.5 ثانية بالكتير | 🟢 (HIG "avoid overuse") | ✅ DES-06, PAP-04 |
| CRF-08 | بنرد على كل تقييم 1–3 نجوم في 48 ساعة بلهجة صاحبه، وبخطوة واضحة | 🟢 (Google +0.7) | 🆕 |
| CRF-09 | طلب التقييم بعد إنجاز حقيقي بس، بالـ API بتاع النظام، ومن غير فلترة السعداء | 🟡 (store policy; ethics) | 🆕 |

### A11Y — accessibility
| # | Rule title | Evidence | Status |
|---|---|---|---|
| A11Y-01 | أي حاجة بتتلمس 48dp أو أكتر (أعلى من WCAG 2.2 AA 24px) | 🟢 | ✅ DES-03 |
| A11Y-02 | النص يكبر لـ 200% من غير ما حاجة تتقطع | 🟢 | ✅ DES-02 |
| A11Y-03 | كل نص ألماني جوه الواجهة العربي معزول اتجاهيًا ومتعلّم بلغة de عشان قارئ الشاشة ينطقه ألماني | 🟡 (bidi evidence; untested on TalkBack) | 🆕 (extends DES-07) |
| A11Y-04 | اختيار تباعد الحروف والكلمات والسطور بدل «خط الديسلكسيا» | 🟢 (meta-analysis 2026: fonts don't help; spacing does) | 🆕 |
| A11Y-05 | الدخول من غير اختبار ذاكرة - passkey أو Google/Apple أو لينك، واللصق مسموح في الكود | 🟢 (WCAG 3.3.8) | 🆕 |
| A11Y-06 | المعنى عمره ما يكون باللون بس | 🟢 (WCAG 1.4.1) | ✅ DES-05 |
| A11Y-07 | مفيش وقت محدد على أي تمرين أو شاشة | 🟢 (WCAG 2.2.1) | ✅ HAB-08 |
| A11Y-08 | كل تعليمات التمرين ليها صوت، عشان الكبار واللي قرايتهم ضعيفة | 🔵 | ➕ LRN-07 |
| A11Y-09 | كل شاشة بتتجرب بـ TalkBack وVoiceOver بالعربي قبل ما تتحسب خلصانة | 🔵 | 🆕 (add to GOV-05) |

### Where industry practice conflicts with Papo rules (summary)
- Guilt-toned mascot and "Dead Duo" campaigns, and streak-loss pressure → conflicts with NTF-04 and PAP-02. The published effect is unquantified.
- Competitive leaderboards as a default engine → misuse evidence. Papo keeps them optional and safe (GAM-05, GAM-06).
- Long celebration loops and frequent custom haptics → conflicts with PAP-04 and Apple HIG.
- Review gating → conflicts with store policy and the no-dark-patterns rule.
- Paid streak protection → already banned (HAB-08). Free freezes are fine (GAM-01).

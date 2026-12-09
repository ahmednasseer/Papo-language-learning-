# Virtual Economy for Papo (XP, gems, store, chest, streaks, leagues)

Evidence scale: **strong** = peer-reviewed meta-analysis, or binding/official regulation. **medium** = company-reported data, a single peer-reviewed study, or official non-binding guidance. **inference** = design reasoning from the cited findings.

Context read first: Papo rules M6 (no random rewards; the chest holds a known reward tied to learning), M7 (no energy/hearts), M8/X4 (optional, safe league), M9 (game serves learning), X1 (streak = one lesson), X2 (streak protection: 2 freezes at start, earnable up to 3, a free 48h repair once a month, vacation mode), X3 (XP anti-farming: a repeat within 7 days earns 20%, and repeat XP counts for at most 30% in the league), X5 (quests need learning), X9 (gem wager rejected). Today **gems have no written rules**: what earns them, what they buy, caps, whether they are ever sold. That is the gap these notes fill.

---

## 1. Game-economy fundamentals: faucets/sinks, single vs dual currency, inflation, earned vs purchased

### Takeaway
Every economy is built from currencies, faucets (sources), sinks and converters. Inflation happens when faucets outpace sinks, often through passive or repeatable income. For a learning app the safest setup is one soft currency that is earned only by learning, never sold, and has bounded faucets and meaningful but non-essential sinks. This also keeps Papo outside the EU paid-currency rules.

### Cited Findings
- Unity's economy guide names four building blocks: currencies, faucets, sinks and converters. It recommends tracking inflation rate, currency velocity and the sink-to-faucet ratio to find out whether a problem comes from too many faucets or too few sinks. (medium, industry guide) — [Unity game economy design guide](https://unity.com/resources/game-economy-design-guide)
- Designers aim to match issuance with consumption. Inflation appears when faucets outpace sinks; passive income that flows while players are offline is a classic cause. (medium, design literature) — [1kx: Sinks & Faucets](https://medium.com/1kxnetwork/sinks-faucets-lessons-on-designing-effective-virtual-game-economies-c8daf6b88d05); [MassivelyOP: economic stagnation in MMO economies](https://massivelyop.com/2015/09/13/mmo-mechanics-economic-stagnation-in-mmo-economies/)
- Common MMO sinks are consumables, wear and repair, crafting fees and housing. (medium, design blogs; one cited "expert" in the DEV article could not be verified, so it is ignored) — [Tenton Hammer](https://www.tentonhammer.com/articles/how-virtual-economies-handle-inflation-in-modern-sandbox-mmos); [DEV Community](https://dev.to/raiden_studio/economy-design-in-mmorpgs-how-to-manage-inflation-and-player-trade-mfp)
- Lehdonvirta & Castronova, *Virtual Economies: Design and Analysis* (MIT Press, 2014), applies standard economics (supply and demand, money, market regulation, macro management) to economies of artificially scarce virtual goods. It has chapters on "designing money for a virtual economy" and macroeconomic design. (strong as a canonical text; I did not access its specific claims) — [MIT Press Bookstore](https://mitpressbookstore.mit.edu/book/9780262535069); [EconPapers record](https://econpapers.repec.org/RePEc:mtp:titles:0262027259)
- Real-world example of a currency reset. When Duolingo merged lingots into gems, third-party sources report that balances were capped: users with more than 200,000 lingots reportedly got about 12,000 gems. These are fan and blog sources, and the date and scope conflict between them. (low/medium) — [duolingoguides: Lingots vs Gems](https://duolingoguides.com/duolingo-lingots-vs-gems); [happilyevertravels](https://happilyevertravels.com/duolingo-gems-lingots/)
- The EU CPC Key Principles on in-game virtual currencies (March 2025) **apply only to currency bought with real money**. A soft currency that can only be earned through play is out of scope. The principles also advise against mixing several virtual currencies in one game or forcing exchanges between them. (medium: official, non-binding enforcement guidance) — [Reed Smith Q&A on CPC principles](https://www.reedsmith.com/en/perspectives/2025/03/qas-on-the-eu-consumer-protection-authorities-joint-guidance-paper); [Linklaters](https://techinsights.linklaters.com/post/102k6t4/game-changer-eu-introduces-consumer-protection-guidance-for-in-game-virtual-curr); [Sheppard Mullin](https://www.sheppard.com/insights/blogs/eu-new-european-consumer-protection-guidelines-for-virtual-currencies-in-video-games)

### Inferences
- **Papo has one currency, gems. XP is a score, not a currency:** XP is never spent and never converted. This keeps the economy "single-currency + score" and follows the CPC advice against mixing currencies (inference).
- **Gems are earned only, never sold, and never converted from money.** This keeps Papo out of CPC paid-currency scope, takes away any reason to monetize through currency pressure, and removes the pay-to-win attack surface entirely. Monetization, if any, goes through a plain subscription or content purchase priced in real money through Play Billing (inference; consistent with the UX Play-policy rule).
- Faucets must be **bounded per day**, for example a daily gem cap from quests and lessons. There should be no passive or offline income and no gems for repeat or farmable activity (this extends X3). Sinks should be things learners want but never need in order to learn (inference from the faucet/sink model + M7).
- Track the sink-to-faucet ratio and the median balance per cohort. If balances keep growing, either add sinks (new cosmetic seasons, X7) or lower faucets. **Never** fix inflation by confiscating gems, and announce any change in advance (inference; the Duolingo lingot cap shows how resets get remembered as grievances).

### Gaps
- I could not access the actual text of Lehdonvirta & Castronova; the notes cite only its scope. No peer-reviewed study was found on soft-currency inflation in *learning* apps specifically.

---

## 2. Duolingo (gems, hearts→energy, streak freeze, XP boosts, chests) and other learning apps

### Takeaway
Duolingo's economy has drifted toward monetization: gems sold as IAP, gem-priced side quests, hearts replaced by energy with ad and gem refills. The biggest backlash came exactly where currency gated *learning itself*. Its proven wins (streak freezes, decoupling the streak from XP) protect habit without gating content. Drops gates by time and Prodigy gates by membership; both draw "pay-to-learn" or "pay-to-win" criticism.

### Cited Findings
- **Energy (2025):** a "learning battery". Each lesson spends some, correct-answer runs earn some back, it refills fully in about a day, and when it runs low users can watch an ad or **buy a refill with gems**. Duolingo's reason for the change: under Hearts every mistake cost a heart, and beginners were about twice as likely to run out mid-lesson. Duolingo claims more learners finish lessons under Energy (company data, not independently verified). (medium) — [Duolingo blog: Energy](https://blog.duolingo.com/duolingo-energy/)
- The change drew petitions and press describing it as monetization-driven; Super/Max subscribers get unlimited energy. (low/medium: press, petitions) — [Android Authority](https://www.androidauthority.com/quitting-duolingo-energy-system-3599842/); [change.org petition](https://www.change.org/p/duolingo-hearts-not-energy); [PCWorld](https://www.pcworld.com/article/2924235/why-i-fell-out-of-love-with-duolingo.html)
- **Gems as a revenue lever:** the Q2 2022 shareholder letter says Side Quests cost gems, which can be earned or bought as IAP, and that the feature was meant to grow revenue by getting more people to buy gems. In Q3 2022 subscriptions were 75% of revenue, with IAP a secondary stream. (medium: primary investor documents) — [Duolingo Q2 2022 letter](https://static.seekingalpha.com/uploads/sa_presentations/225/86225/original.pdf); [Duolingo Q3 2022 letter](https://investors.duolingo.com/node/9971/html)
- **Streak Freeze:** learners can hold up to 2 at a time, framed as keeping learners dedicated when they skip a day. Decoupling the streak from the daily XP goal gave +3.3% Day-14 retention and +19% new learners on a streak. The Streak Wager gave +14% Day-7 retention (Papo already rejected it in X9). (medium: company A/B data) — [Duolingo blog: improving the streak](https://blog.duolingo.com/improving-the-streak); [Duolingo blog: streak builds habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- **XP boosts and chests (2024):** Triple XP boosts were changed so they can't be used right away (they unlock the next day and start automatically). The time-of-day Early Bird and Night Owl chests (gems, freezes, boosts) were removed. Users complained about lost control and lost routine cues. (low: a single tech blog) — [TechIssuesToday](https://techissuestoday.com/duolingo-xp-boost-and-daily-chests-changed)
- **Misuse of gamification on Duolingo:** a peer-reviewed qualitative study (ACM L@S '22, HKUST) analyzed about 357 forum posts and 30,618 comments plus 15 interviews. It found XP farming of easy or repeated content for league climbing, leagues as the most criticized element (unfair groupings, loss aversion, cheating that spreads), streak loss leading to quitting, and gems described as "meaningless". The outcomes: lower learning confidence and interest, dropout, anxiety, unfairness. One participant described "seeing real learning as an obstacle" to game success. (medium: peer-reviewed, qualitative) — [Hadi Mogavi et al. 2022, arXiv 2203.16175](https://ar5iv.labs.arxiv.org/html/2203.16175)
- **Khan Academy:** energy points "measure effort", explicitly not mastery or ability. Badge effects depend on how each learner interprets them; a diary study of 81 students found nine different ways students used badges. (medium) — [Khan Academy support: energy points](https://support.khanacademy.org/hc/en-us/articles/202487710-What-are-energy-points-); [White Rose eprint, badge diary study](https://eprints.whiterose.ac.uk/139776/1/1_s2.0_S1071581918305123_main.pdf)
- **Prodigy (children's math):** a 2021 complaint to the FTC (Campaign for a Commercial-Free Childhood/Fairplay) alleged membership-gated progression, social pressure from showing free players what members' friends own, faster progression for members (which can make non-paying kids look worse at math), and, in one observed session, 16 membership ads against 4 math problems. Common Sense reviewers call it pay-to-win. Prodigy cites a Johns Hopkins report of a positive association with test scores in two schools. (medium: complaint allegations, not findings) — [EdWeek](https://www.edweek.org/technology/popular-interactive-math-game-prodigy-is-target-of-complaint-to-federal-trade-commission/2021/02); [Fairplay](https://fairplayforkids.org/pf/prodigy/); [Common Sense Media](https://www.commonsensemedia.org/app-reviews/prodigy-kids-math-game)
- **Drops:** the free tier is capped at about 5 minutes per session, with the next session unlocking after roughly 10 hours; premium removes the cap. No in-app currency was found. (low/medium: reviews, consistent across sources) — [WhistleOut](https://www.whistleout.com/CellPhones/Apps/drops-the-language-learning-app); [All Language Resources](https://www.alllanguageresources.com/language-drops-app/)

### Inferences
- The lesson from Duolingo is that **the moment a currency becomes the gate to the next lesson (hearts/energy refills), learners read the whole economy as a paywall.** Papo's M7 already forbids this, and gems must never be the way around any learning limit (inference).
- **What Duolingo shows works** (freezes, gentle streak, quests) protects the *habit*. **What draws complaints** (energy, gem-priced side quests, delayed boosts, removed chests) shows up where the currency is tuned for revenue. Papo should copy the first group and reject the second (inference).
- XP boosts turn XP into a resource you can hoard and time for the league, which feeds the farming the HKUST study describes. If Papo ever has boosts, they should not count toward league XP, or should not exist at all (inference, extends X3).

### Gaps
- No public data on how much Duolingo earns from gem IAP or streak freezes; no independent data on Energy's learning effect. Busuu and Memrise currency/points systems: no reliable source found.

---

## 3. Extrinsic rewards and learning: overjustification, gamification meta-analyses, effort vs mastery

### Takeaway
Tangible, expected rewards that depend on doing, finishing or performing a task reliably undermine free-choice intrinsic motivation. Gamification as a whole has small-to-medium positive effects, and they are strongest when game fiction and social or collaborative elements are present. So gems and XP should be **informational** (feedback on mastery), unexpected-feeling but announced (not random), and spent on self-expression, not used as payment for doing lessons.

### Cited Findings
- **Deci, Koestner & Ryan (1999), meta-analysis of 128 experiments:** engagement-contingent, completion-contingent and performance-contingent tangible rewards significantly undermined free-choice intrinsic motivation (d = −0.40, −0.36, −0.28). (strong) — [PubMed 10589297](https://pubmed.ncbi.nlm.nih.gov/10589297/); [full text PDF](https://leeds-faculty.colorado.edu/dahe7472/deci%201999.pdf)
- Cameron & Pierce (1994) found the effect small; Deci et al. argued that analysis was flawed. The 2001 follow-up applies the findings to education. Treat the direction as well-established and the size as debated. (strong, with a noted controversy) — [Deci, Koestner & Ryan 2001](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)
- **Sailer & Homner (2020) meta-analysis:** gamification effects of g = .49 on cognitive outcomes (k = 19, N = 1,686), .36 on motivational (k = 16, N = 2,246) and .25 on behavioral (k = 9, N = 951). Only the cognitive effect held up in high-rigor studies. Game fiction and social interaction moderated behavioral outcomes, and competition combined with collaboration helped motivational outcomes. (strong) — [Springer, Educ Psychol Rev 32:77–112](https://link.springer.com/article/10.1007/s10648-019-09498-w); [open PDF](https://opus.bibliothek.uni-augsburg.de/opus4/files/109056/109056.pdf)
- Khan Academy explicitly separates effort points from mastery. (medium) — [Khan Academy support](https://support.khanacademy.org/hc/en-us/articles/202487710-What-are-energy-points-)
- XP farming and "real learning as an obstacle" show the reward displacing the goal in a language app. (medium) — [Hadi Mogavi et al. 2022](https://ar5iv.labs.arxiv.org/html/2203.16175)

### Inferences
- **Reward mastery and spaced retrieval, not volume.** Gems should come from *mastery events*: a correct recall after a delay (the X6 crown), finishing a unit challenge, reviewing items that are due. Raw lesson counts or minutes should not earn gems; XP can stay as visible effort feedback (inference from Deci et al. + X3/X6).
- **Make rewards informational:** each gem grant names the skill it reflects ("+5 💎: you remembered 12 due words"). Cognitive evaluation theory predicts informational framing undermines less than controlling framing (inference grounded in Deci et al.'s theory).
- **Spend gems on autonomy and identity** (Papo outfits, mushaf-free cultural décor, room themes, a choice of story path) and on cooperation (gifting a freeze to a same-gender friend). Do not use them on speed-ups that replace practice (inference from SDT + the Sailer & Homner social moderator).
- The gamification effect is small and novelty decays, so the economy cannot be the main motivator. It is garnish on M9 (inference).

### Gaps
- No study was found that isolates *soft currency* (as opposed to points or badges) in learning apps. The effect of currency size, earn rate or caps on learning outcomes is untested in the literature.

---

## 4. Ethics and regulation: loot boxes, random rewards, dark patterns, children

### Takeaway
Paid random rewards are gambling in Belgium and must disclose odds on both app stores. The EU's new Digital Fairness Act proposal (Nov 2026) would ban paid loot boxes, pay-to-progress mechanics and default-on paid currencies for minors, and require off-switches for engagement-pressure features. Papo's M6 (no random) plus "gems never sold" already keeps it on the safe side. Streak and engagement incentives are the remaining exposure.

### Cited Findings
- **Belgium (2018):** the Gaming Commission held that paid loot boxes, bought with money *or in-game currency*, are games of chance under the Gambling Act, with fines up to €800,000. A 2022 study found 82% of the top-100 grossing iPhone games still had them, so enforcement is weak. (strong: regulator position) — [CMS: Belgium](https://cms.law/en/bel/publication/loot-boxes-a-treasure-trove-of-gambling-regulatory-issues); [PSU](https://www.psu.com/news/why-belgium-was-the-first-country-to-classify-loot-boxes-as-gambling/)
- **Netherlands (Council of State, 9 Mar 2022):** overturned the KSA's penalty on EA (FIFA packs) because the whole game is mainly a game of skill. The Netherlands then considered legislating instead. Sources disagree on whether the penalty was €10m or €5m. (strong: final court ruling) — [CMS NL](https://cms.law/en/nld/legal-updates/Dutch-court-rules-FIFA-loot-boxes-not-a-game-of-chance-revokes-EA-penalty); [Clifford Chance](https://www.cliffordchance.com/insights/resources/blogs/talking-tech/en/articles/2022/09/the-ultimate-loot-drop-the-netherlands-is-planning-to-ban-loot.html)
- **UK:** the government's response of 18 Jul 2022 chose not to legislate yet. The Ukie industry principles of 18 Jul 2023 (11 principles) include technical controls so that under-18s cannot acquire paid loot boxes without parental consent, with a review after 12 months. (medium: official, self-regulatory) — [GOV.UK response](https://gov.uk/government/consultations/loot-boxes-in-video-games-call-for-evidence/outcome/government-response-to-the-call-for-evidence-on-loot-boxes-in-video-games); [GOV.UK update](https://www.gov.uk/guidance/loot-boxes-in-video-games-update-on-improvements-to-industry-led-protections); [CMS: 11 principles](https://cms.law/en/gbr/legal-updates/loot-boxes-11-new-principles-for-an-industry-led-approach)
- **Apple guideline 3.1.1 (Dec 2017):** apps offering loot boxes or other randomized paid virtual items must disclose the odds of each item type before purchase. **Google Play (May 2019):** games with randomized purchasable items "must clearly disclose the odds" in advance. (strong: platform policy; check the current text) — [Fenwick: Apple](https://www.fenwick.com/insights/publications/apple-now-requires-disclosure-of-loot-box-odds); [Fenwick: Google Play](https://fenwick.com/insights/publications/google-play-now-requires-disclosure-of-loot-box-odds)
- **EU CPC Key Principles (Mar 2025, paid currencies):** show prices in real money, no hidden costs, no pushing unwanted purchases, plain terms, avoid mixing currencies, a 14-day withdrawal process. Industry (EGDF/Video Games Europe) objected. (medium) — [Reed Smith](https://www.reedsmith.com/en/perspectives/2025/03/qas-on-the-eu-consumer-protection-authorities-joint-guidance-paper); [Commission workshop, Jun 2025](https://commission.europa.eu/news-and-media/news/european-commission-hosts-stakeholders-talks-application-cpc-networks-key-principles-games-virtual-2025-06-03_pl)
- **EU Digital Fairness Act proposal (published 11 Nov 2026; a proposal, not yet law, with 12 months to comply after adoption):** (medium: law-firm summaries of the proposal; verify against the official text)
  - Items bought with paid virtual currency must show their money value.
  - For children, paid virtual currencies are off by default and need parental approval to switch on.
  - Paid variable-reward systems must disclose rewards and odds, come with a disable tool, and must not be offered to children.
  - Purchases that are, or are presented as, necessary for progress or success are banned for children.
  - Features that drive compulsive use (including "incentives or penalties tied to engagement frequency" and notifications not triggered by the user) must be switchable off for adults and should not be available to minors at all.
  - General ban on deceptive or manipulative interfaces, including fake scarcity, fake re-engagement notifications, and making it hard to refuse a choice.
  - One summary says educational or scientific services are excluded from part of the addictive-design list; the scope is unclear.
  - Sources: [Osborne Clarke](https://www.osborneclarke.com/insights/proposed-eu-digital-fairness-act-targets-addictive-design-dark-patterns-and-unfair); [Paul Weiss](https://www.paulweiss.com/insights/client-memos/european-commission-proposes-the-digital-fairness-act); [Cuatrecasas](https://www.cuatrecasas.com/en/latam/intellectual-property/art/european-commission-digital-fairness-act); [European Parliament legislative train](https://www.europarl.europa.eu/legislative-train/theme-protecting-our-democracy-upholding-our-values/file-digital-fairness-act)
- **FTC v. Epic Games (Fortnite), Dec 2022, finalized Mar 2023:** $245m in refunds over dark patterns that led players of all ages into unintended in-game purchases. Epic also locked the accounts of users who disputed charges. The order bans charging without affirmative consent. A separate $275m COPPA penalty brings the total to $520m. (strong: enforcement order) — [NPR](https://www.npr.org/2022/12/19/1144119348/fortnite-epic-games-ftc-child-privacy-dark-patterns-deceptive-design); [GameSpot](https://www.gamespot.com/amp-articles/epic-games-agrees-to-pay-500-million-in-fortnite-ftc-case/1100-6510151/)

### Inferences
- Papo's chest must stay **deterministic, with its contents shown before opening** (M6). Under Belgium's reading, even a chest bought with *in-game* currency counts if it is random and the currency can be bought. Since Papo gems are never sold, a random chest would not be "paid", but M6 forbids it anyway on ethical grounds. Keep it that way (inference).
- Streak protection matters for DFA compliance: "penalties tied to engagement frequency" are listed. Papo already softens the streak (X1/X2). Add a **one-tap "pause streak and turn off streak notifications"** setting so the streak counts as a switchable feature, and make streak notifications opt-in for minors (inference; the DFA is still a proposal).
- If Papo ever sells anything, it must be in real-money prices, through Play Billing, with no currency in between, no countdown or scarcity pressure, nothing presented as necessary to progress, and parental approval for minors (inference from CPC + DFA + FTC).

### Gaps
- Final DFA text, adoption date, and whether "educational services" are exempt from the addictive-design list: not settled. Egyptian or GCC rules on in-app currencies and minors: not researched.

---

## 5. Concrete patterns: what is earnable only by learning, what may be bought, caps, anti-farming

### Takeaway
Use a **closed, learning-only soft economy.** Gems come only from verified learning events, with a daily cap and no rewards for repeats. They are spent on cosmetic identity, cooperation and streak insurance, never on lesson access, hints that replace thinking, or league XP. Money, if any, buys a transparent subscription or content pack directly, never gems.

### Cited Findings
(Each rule below is built from the findings above; evidence is noted per rule.)
- Paid currency triggers CPC/DFA obligations; earned-only currency is out of scope. — [Reed Smith](https://www.reedsmith.com/en/perspectives/2025/03/qas-on-the-eu-consumer-protection-authorities-joint-guidance-paper); [Osborne Clarke](https://www.osborneclarke.com/insights/proposed-eu-digital-fairness-act-targets-addictive-design-dark-patterns-and-unfair)
- Currency gating lessons (energy refills for gems) drew the most backlash. — [Duolingo Energy](https://blog.duolingo.com/duolingo-energy/); [Android Authority](https://www.androidauthority.com/quitting-duolingo-energy-system-3599842/)
- Pay-to-progress in children's learning (Prodigy) was singled out by an FTC complaint and is banned for minors in the DFA proposal. — [EdWeek](https://www.edweek.org/technology/popular-interactive-math-game-prodigy-is-target-of-complaint-to-federal-trade-commission/2021/02); [Osborne Clarke](https://www.osborneclarke.com/insights/proposed-eu-digital-fairness-act-targets-addictive-design-dark-patterns-and-unfair)
- XP farming of repeated content is the top misuse pattern. — [Hadi Mogavi et al. 2022](https://ar5iv.labs.arxiv.org/html/2203.16175)
- Tangible completion and performance rewards undermine intrinsic motivation. — [Deci et al. 1999](https://pubmed.ncbi.nlm.nih.gov/10589297/)

### Inferences: proposed Papo economy rules (E1–E10, for papo-brain/rules)
- **E1 — One currency.** Gems are the only spendable currency. XP is a score (never spent, never converted). Crowns and mastery counts are status, not currency. *(medium: CPC no-mixing + inference)*
- **E2 — Gems are earned only, never sold.** No gem packs, no money→gem conversion, no gems for watching ads. *(medium: CPC/DFA scope + Prodigy/Duolingo backlash)*
- **E3 — Faucets = verified learning only:**
  - finishing a lesson with new items;
  - reviewing due SRS items;
  - the X6 delayed-recall crown;
  - the unit challenge;
  - daily quests (X5);
  - announced, fixed milestones (a 7- or 30-day streak, the first spoken sentence).
  No gems for logins, time spent, repeats within 7 days (matches X3), referrals or ads. *(strong: Deci et al. + medium: Hadi Mogavi)*
- **E4 — Daily cap and no passive income.** A fixed daily gem ceiling (for example about 3 days of earning ≈ 1 cosmetic). There is no offline accrual. The cap is shown openly ("you've earned today's gems — keep learning for XP and mastery"). *(inference from the faucet/sink model)*
- **E5 — Sinks are optional, never needed to learn:**
  - Papo cosmetics, room or profile themes, and cultural sticker sets;
  - extra streak freezes up to the X2 cap of 3;
  - gifting a freeze to a friend (same-gender, per the gender-separation rule);
  - unlocking optional bonus stories *that are also reachable free by progress*.
  Never: lesson access, refills, retries, hints that skip retrieval, league XP, or XP boosts. *(medium: Duolingo energy backlash; strong: SDT autonomy)*
- **E6 — Every price is visible and fixed.** There are no sales countdowns, no "only today", no fake scarcity, and every item shows its gem price before tapping. *(medium: DFA dark-pattern list, FTC Epic)*
- **E7 — The chest is deterministic** (M6): its contents are shown before opening, it is tied to a learning milestone, and it is never bought. *(strong: Belgium + store odds rules)*
- **E8 — No boosts in the league.** If XP boosts exist, boosted XP does not count toward the league, or boosts are not offered at all. *(inference from the farming evidence)*
- **E9 — Inflation management without confiscation.** Monitor the sink-to-faucet ratio and the median balance per cohort monthly. Fix by adding seasonal cosmetic sinks (X7) or tuning future faucets, never by wiping or devaluing balances. Changes are announced in advance. *(medium: Unity metrics; Duolingo lingot-cap grievance)*
- **E10 — If money exists, it buys plainly:** a subscription or content pack, priced in real money through Play Billing, giving no learning advantage over the free path beyond convenience and extra content. No currency in between; parental approval for minors; easy cancellation. *(medium: CPC, DFA proposal, FTC Epic, UX Play-policy rule)*

### Gaps
- The right numbers (gems per event, daily cap, cosmetic prices) can only be set by in-app telemetry and A/B tests. No published benchmark for learning apps was found.

# Ethical monetization, MENA payments, referrals, rating prompts and guilt-free win-back for Papo (2025–2026)

Scope: Papo, a German/Goethe-exam app for Arabic speakers, Egypt and Gulf first. Fixed product rules: gems are earned only, no random rewards, no countdowns or fake scarcity, one-tap cancel plus a reminder before renewal, free tier without energy/hearts, a Plus subscription plus a time-boxed "exam package", an invite gives both sides 7 days of Plus, and live classes can be booked with gems. Research date: Nov 2026. Source years are marked, and anything older than 2023 is flagged [OLD].

## 1. Paywall timing and design, trial length, plan mix, transparency

### Takeaway
For education, the 2026 benchmark points to an annual-first price page with a mid-length trial (5–9 days is the category norm; 10–16 days converts and renews better on annual). It should be shown after a first value moment, not as a hard wall on Day 0. Education is the category where users are least likely to start a trial or pay on install day. Hard paywalls convert more downloads, but they bring higher refunds and no retention advantage. That fits Papo's soft, transparent model.

### Cited Findings
- Education (RevenueCat SOSA 2026): median download-to-trial (D30) is 6.5%. 78.5% of trials start on Day 0, the lowest of any category. Only 28.5% of conversions happen on Day 0, also the lowest. 50.3% of trials are 5–9 days long. Median prices are $44.99/yr (the highest category) and $9.99/mo. Revenue per install (D14) is $0.30. Year-1 realized LTV per payer is $22.82. Education, Travel and Shopping favor annual plans (59–66% of subscriptions sold), and annual drives most Education revenue — [RevenueCat SOSA 2026 Education](https://www.revenuecat.com/state-of-subscription-apps-2026-education)
- Trial length vs. conversion (Aug 2025–Jul 2026 data). Annual plans: ≤4 days converts 24% with an 18.3% first renewal; 5–9 days 33%/25.3%; 10–16 days 43%/36.4%; 17–32 days 44.6%/47.5%. Monthly plans: ≤4 days 39.6%/54.2%; 5–9 days 45.9%/62.8%; 10–16 days 46.6%/72.0%. No trial: 49.5% first renewal on monthly, 26.6% on annual. RevenueCat warns the data is correlational: users still inside a long trial have more time to convert — [RevenueCat, Free trial length](https://www.revenuecat.com/blog/growth/free-trial-length)
- Across all categories, median conversion is 42.5% for trials of 17+ days vs. 25.5% for trials of 4 days or less (SOSA 2026). In SOSA 2025, 82% of trial starts happened on install day, and higher-priced apps converted download-to-trial at 9.8% vs. 4.3% for low-priced apps — [RevenueCat SOSA 2025](https://revenuecat.com/state-of-subscription-apps-2025); [RevenueCat 2026 benchmarks](https://revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)
- Hard paywall vs. freemium: Adapty reports a median conversion of 12.11% for hard paywalls vs. 2.18% for freemium (blog, updated 2026). On paywall views, 4.7% start a trial on a hard paywall vs. 3.2% on a soft one — [Adapty freemium-to-premium](https://adapty.io/blog/freemium-to-premium-conversion-techniques); [Adapty State of Paywalls 2026](https://adapty.io/state-of-paywalls/report/)
- Refunds and retention: a secondary analysis of RevenueCat 2025 data gives refund rates of 5.8% for hard paywalls vs. 3.4% for freemium (about 70% higher) and Y1 LTV per payer of $49.30 vs. $24.24. I could not verify these against the original. RevenueCat 2026 reports 1-year retention of yearly subscribers at 28% for freemium vs. 27% for hard paywalls, which it calls negligible — [Airbridge, Hard paywall vs freemium 2026](https://www.airbridge.io/en/blog/hard-paywall-vs-freemium-2026)
- Education users already preferred 1-year plans in SOSA 2024 — [RevenueCat SOSA 2024](https://revenuecat.com/state-of-subscription-apps-2024)
- Duolingo plan mix: the Family plan is about 29% of subscribers (Q3 2025, from call coverage, not verified in the letter). Max is about 9% of subscribers in Q3 2025, up from 8% in Q2, and management said it was below expectations. Paid subscribers reached 11.5M in Q3 2025 and 12.2M in Q4 2025 (+28% YoY) — [Duolingo Q3 2025 letter](https://investgame.net/wp-content/uploads/2025/11/Q3FY25-Duolingo-9-30-25-Shareholder-Letter-Final.pdf); [Q3 2025 call transcript](https://www.fool.com/earnings/call-transcripts/2025/11/06/duolingo-duol-q3-2025-earnings-call-transcript)

### Inferences
- Education users convert later than users in any other category, so a Day-0 hard paywall works against the category's own behavior. Show the Plus offer after the first completed lesson, a placement-test result, or a "you're at A1.2, here's your Goethe A1 path" moment. Keep a close button visible at all times. This fits the existing "free tier without energy" rule.
- Trial length: default to a 7-day trial on annual. Test 14 days on annual only, because that is where the data shows the largest renewal gain (25% → 36% first renewal). A monthly plan with no trial is acceptable.
- The exam package is a natural time-boxed fixed-term product, such as "until your Goethe date". Selling it as a non-renewing purchase avoids surprise renewals entirely, which is the transparency win.
- Transparency that likely reduces refunds and chargebacks: show the price per month and the total billed on the same line, show the trial end date in plain words, send the renewal reminder (already a rule), and offer one-tap cancel. The refund gap between hard and freemium paywalls suggests that pressure-based conversion produces regret refunds.
- Conflict flag: Adapty reports that removing the close button ("hard paywall") raises trial starts. Doing so would contradict Papo's free tier and no-pressure tenets. Do not adopt it.

### Gaps
- No education-specific trial-to-paid rate, refund rate, or MENA/Middle-East breakdown was found in the public RevenueCat/Adapty pages (the 2026 Education page was read only to about 50%).
- No primary data on whether pre-renewal reminders reduce chargebacks. The claim is plausible, but I found no source.
- Apple sends its own renewal emails for some subscriptions, but this was not verified in this session.

## 2. Payments in Egypt and Saudi Arabia, and regional price levels

### Takeaway
On Android in Egypt and KSA, Google Play Billing is mandatory for digital subscriptions. Neither country is in Google's User Choice Billing program. Egyptian users without cards can still pay through Vodafone Egypt and Etisalat (e&) Egypt carrier billing on Play. Local web or out-of-store payment (Paymob, Fawry, wallets, mada) is mainly relevant for a web checkout and for live classes. Egypt is the cheapest Duolingo market in the world (about $1.28/mo), so Papo's EGP price has to be set against that anchor.

### Cited Findings
- Google User Choice Billing covers the EEA, Australia, Brazil, Indonesia, Japan, South Africa, the UK and the US, plus separate South Korea and India programs. Neither Egypt nor Saudi Arabia is listed. The fee is reduced by 4 points in some regions, and the US/EEA/UK/Japan/Australia have a 10% tier on the first $1M — [Google Play Help, User choice billing](https://support.google.com/googleplay/android-developer/answer/13821247?hl=en)
- Vodafone Egypt and TPAY launched Google Play carrier billing in May 2020 [OLD] for more than 41M subscribers, charged to the phone bill or airtime balance — [The Paypers](https://thepaypers.com/mobile-payments/tpay-mobile-vodafone-egypt-roll-out-digital-payments-on-google-play--1242121)
- Etisalat Egypt, Bango and TPAY launched Google Play direct carrier billing in May 2023, covering in-app purchases and subscriptions for more than 30M subscribers — [Zawya](https://www.zawya.com/en/press-release/companies-news/bango-tpay-and-etisalat-egypt-launch-direct-carrier-billing-with-google-nima8ohv)
- I found no source for Orange Egypt or STC/Mobily/Zain KSA carrier billing on Google Play in this search (see Gaps).
- Apple tax and storefronts: Apple applied Egypt's 14% VAT to the Egypt storefront from 25 Jul 2023. The Saudi storefront has priced in SAR since late 2016 [OLD], and Saudi VAT rose from 5% to 15% in 2020 [OLD]. In Jan 2026, Apple changed prices and proceeds in nine countries, reportedly including Egypt and Saudi Arabia; the exact rates were not confirmed — [Nairametrics 2023](https://nairametrics.com/2023/07/11/apple-announces-price-adjustments-for-in-app-purchases-in-nigeria-egypt-others); [MacRumors 2020](https://macrumors.com/2020/09/01/apple-raising-app-store-prices-tax-changes); [9to5Mac Jan 2026](https://9to5mac.com/2026/01/29/apple-revises-app-store-pricing-and-payouts-in-select-countries-following-new-tax-rules/)
- Paymob Subscriptions supports automatic recurring charges (weekly up to annual). Recurring plans need a MOTO integration, and enrollment needs 3DS. Paymob processes Shahid's e-wallet subscription payments, with Vodafone Cash as the exclusive telco wallet, which shows wallet-paid subscriptions work at scale in Egypt — [Paymob Subscriptions docs](https://developers.paymob.com/paymob-docs/payments-and-features/core-features/subscriptions); [The Paypers, Paymob x Shahid](https://thepaypers.com/payments/news/paymob-and-shahid-expand-vod-digital-payments-in-egypt)
- Fawry Accept offers recurring card billing (monthly, semi-annual, annual). Fawry's cash network is described as more than 230,000 collection points using reference codes (vendor comparison, unverified) — [Fawry Subscriptions & billing](https://atfawry.com/solutions/subscriptions-and-billing); [Dodo Payments comparison](https://dodopayments.com/blogs/paymob-alternatives)
- Paymob can enable mada for Saudi Arabia (integration note) — [OpenEduCat Paymob integration](https://openeducat.org/pt-BR/integrations/paymob/)
- Duolingo Super in Egypt is about EGP 64.99/mo (about $1.28), the cheapest country in a July 2026 App Store tracker, VAT included. Another tracker lists about EGP 3,999.99/yr. These sources are VPN and deal sites, so treat the figures as indicative — [OpenTheRank Duolingo pricing](https://opentherank.com/education-pricing/duolingo/)

### Inferences
- An EGP price point near Duolingo's (low double-digit USD per year equivalent) is the reference the Egyptian market sees. SAR pricing can sit much closer to Western levels.
- Most likely fit for the store rules: Plus and the exam package go through Play Billing and StoreKit (carrier billing comes for free on Play in Egypt). Live classes are a human, real-time service. From prior knowledge, not verified this session: Apple guideline 3.1.3(d) allows non-IAP payment only for real-time one-to-one person-to-person services, while one-to-few or one-to-many classes generally need IAP. Gem booking avoids the money question entirely because gems are earned only. Check this before adding cash payment for group classes.
- A web checkout (Paymob, Fawry, Vodafone Cash, InstaPay, mada) could serve users without cards. However, steering users from inside the app to web purchase is restricted in both stores in Egypt and KSA, so keep it to the web and the website only.
- BNPL (Tabby/Tamara) is a poor ethical fit for a small subscription, because it adds debt framing. Do not recommend it.

### Gaps
- No primary sources on InstaPay merchant or recurring support, or on Tabby/Tamara support for subscriptions.
- No confirmed STC/Mobily/Zain or Orange Egypt carrier billing on Google Play or Apple. Google's carrier-billing country list was not fetched.
- No Babbel EGP/SAR prices and no Duolingo SAR price found. No MENA willingness-to-pay survey found.
- The Apple store-policy points on live classes come from prior knowledge, not a source fetched this session.

## 3. Word of mouth, referrals, shareable moments, deep links

### Takeaway
Referred customers are worth more (at least 16% higher value, and the gap persists). A double-sided reward that gives the product itself (7 days of Plus for both sides) is the right shape. Shareable result cards work best when they carry the user's real achievement, and a second share step raised share rates at Duolingo. Firebase Dynamic Links is dead (since 25 Aug 2025), so Papo needs its own App Links/Universal Links domain or a vendor (Branch/AppsFlyer/Airbridge) for deferred deep links.

### Cited Findings
- Schmitt, Skiera and Van den Bulte (2011) [OLD, still the standard reference], *Journal of Marketing* 75(1): a referred customer's average value is at least 16% higher than that of a comparable non-referred customer. The margin gap erodes over time, but the retention advantage does not, and the effect varies by segment — [Wharton PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2012/04/Schmitt-Skiera-vandenBulte-2011-Referral-Programs-Customer-Value.pdf)
- Van den Bulte et al. (JMR 2018) studied how referral programs turn social capital into economic capital. Referrals work through the referrer's knowledge of the friend's fit (the full paper was not read here) — [Wharton PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2017/07/VdB-et-al.-JMR-2018.pdf)
- Duolingo Year in Review: learners liked sharing their XP percentile, and adding a second share step "significantly" boosted share rates. Duolingo links a 2021 spike in new users to friends seeing the stats on social media. India and Brazil had below-average open rates but the highest share rates [2020–21, OLD], so sharing behavior differs by market — [Duolingo blog, behind the scenes](https://blog.duolingo.com/year-in-review-behind-the-scenes); [Duolingo 2020 YIR](https://blog.duolingo.com/duolingo-2020-year-in-review)
- The 2025 Year in Review reportedly gives 100 gems for sharing the final card — [Android Authority](https://www.androidauthority.com/duolingo-year-in-review-2025-3621782)
- Firebase Dynamic Links shut down on 25 Aug 2025, and Google offers no direct replacement. The options are Branch, AppsFlyer OneLink and Airbridge (deferred deep links, store fallback), or native Android App Links and iOS Universal Links on your own domain, which give no deferred deep link on their own — [Branch](https://branch.io/resources/blog/firebase-dynamic-links-shutting-down); [AppsFlyer](https://www.appsflyer.com/blog/measurement-analytics/firebase-migration/); [Firebase FAQ](https://firebase.google.com/support/dynamic-links-faq.md.txt)

### Inferences
- Shareable moments for Papo: a passed mock exam ("Goethe A1 mock: 78/100, Hören 22/25"), a finished level, or a yearly or monthly "Papo Rückblick". Sharing should go to WhatsApp first (Status and chats) as an image plus a link, with Arabic and German text on the card.
- Rewarding the share itself with gems, as Duolingo does, would be "earned" gems but makes the share an incentivized act. It is safer to reward only the outcome (the friend joins and both get 7 days of Plus) and keep the share free of reward. Flag for GOV-01 if anyone proposes share-for-gems.
- Referral rewards should be released when the friend completes a first lesson, not on install, to prevent fraud. Both sides get the same reward, as the existing rule says. Do not use leaderboards of top inviters.
- Deep links: own a domain (e.g. a short `papo` link domain) with App Links and Universal Links, plus a lightweight deferred match (Play Install Referrer on Android) or a vendor if attribution is needed.

### Gaps
- No MENA-specific WhatsApp sharing or referral conversion benchmark found.
- No 2023–2026 benchmark for double-sided app referral conversion rates.
- No NPS-to-referral data for language apps found.

## 4. App rating prompts

### Takeaway
Use the native prompts only, after a success moment. Ask no "do you like the app?" question first (Google forbids it), never put the prompt behind a button, and never incentivize. Apple shows it at most 3 times per 365 days. Google's quota is undisclosed, so don't call it more than about once a month.

### Cited Findings
- Google Play In-App Review: trigger it "after a user has experienced enough". The app "shouldn't ask the user any questions before or while presenting the rating button", including "Do you like the app?" or predictive questions. Show the card unmodified with no overlay. The quota is time-bound and undisclosed, so calling it more than once in a short period (for example, under a month) might show nothing. Do not use a button to trigger the API; send users to the Play Store page instead — [Android Developers, In-App Review](https://developer.android.com/guide/playcore/in-app-review)
- Apple StoreKit shows the request at most 3 times within 365 days if the user has not rated. If they have rated, it shows again only for a new version after 365 days. Custom review prompts are disallowed, and both stores forbid incentivized reviews — [Apple forum and summaries](https://developer.apple.com/forums/thread/827331); [Google medium post](https://medium.com/googleplaydev/demystifying-the-new-play-in-app-review-api-1a78e351db7a)

### Inferences
- Best moments in Papo are a passed mock exam, a finished unit, or the day after a 7-day streak of real practice. Never use the moment after a purchase, an error, or a failed exercise.
- "Rating gating" (asking for happy/unhappy first and sending only happy users to the store) breaks Google's rule. Collect feedback separately (a "send feedback" entry in Settings and a post-lesson thumbs icon), never right before the store prompt.

### Gaps
- No 2023–2026 controlled data on how much in-app prompts change average star rating; only vendor claims exist.

## 5. Win-back without guilt, fresh starts, cadence, feedback and support

### Takeaway
About 20% of churned monthly subscribers come back within a year, but only about 5% of annual ones do. People come back when the need returns (an exam date), not because of the email. Win-back should therefore be few, well-timed messages tied to fresh-start dates (Saturday or Sunday in Egypt/KSA, the start of a month or semester, a new Goethe date), and pause should be offered instead of cancel.

### Cited Findings
- RevenueCat SOSA 2026: monthly reactivation within 12 months is about 20% (13.7% in 2025 → 20.1% in 2026; range 6–36% by category), annual about 5%, and weekly 7–10%. Users "reactivate when the problem comes back". Offering pause instead of cancel yields higher reactivation — [RevenueCat, 20% of churned users come back](https://www.revenuecat.com/blog/growth/20-of-your-churned-users-will-come-back-but-are-you-ready); [PPC Land](https://ppc.land/95-of-annual-app-subscribers-who-cancel-never-return-revenuecat-finds/)
- Fresh-start effect (Dai, Milkman and Riis 2014) [OLD, foundational]: gym visits, goal commitments and "diet" searches rise at the start of a new week, month, year or semester and after birthdays. Secondary summaries put the effects at +47.1% for a new semester and +7.5% after a birthday (not verified against the paper). Students turning 21 went less — [Dai, Milkman & Riis, Management Science](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf); [Wharton Knowledge](https://knowledge.wharton.upenn.edu/article/need-fresh-start-heres-begin/)

### Inferences
- Win-back messages should be neutral and contain no mascot sadness, no "you lost your streak", and no guilt. Frame them as fresh starts, for example "a new week, here's a 5-minute lesson where you left off" or "the Goethe exam in Cairo is in 8 weeks, want a plan?". In Egypt and KSA the week starts Saturday or Sunday, so time the "new week" message accordingly.
- Suggested cadence (my inference, not benchmarked): one message at 3 days lapsed, one at 10–14 days aligned to a week start, one at a month start. After that, stop, except for an opt-in exam-date reminder. Respect quiet hours and Ramadan timing.
- On cancel, offer pause (1–3 months) and the exam package as the alternatives. Never block cancellation; one-tap cancel stays.
- Feedback and support: an in-app FAQ in Arabic plus a WhatsApp or chat support entry. A one-question cancel survey can be optional and skippable.

### Gaps
- No 2023–2026 source on push or email cadence vs. uninstall rates for education apps.
- No data on in-app support (chat/FAQ) impact on retention or ratings was found.
- No NPS benchmarks for language apps were found.

## Proposed one-line rules (titles state the rule)

Rule IDs take the next free number in each area; codes are proposed and must be checked against INDEX.md. Evidence: 🟢 strong or primary, 🟡 benchmark or correlational, 🔵 tunable default.

BIZ (monetization, additions)
- BIZ-?? عرض Plus بيظهر بعد أول لحظة قيمة مش عند التثبيت، ودايمًا فيه زرار قفل (show Plus after the first value moment, always with a close button) — 🟡 (RevenueCat Education 2026: lowest Day-0 trial and conversion share; Adapty hard-vs-soft refund gap)
- BIZ-?? التجربة المجانية الافتراضية ٧ أيام على السنوي، و١٤ يوم بس كتجربة A/B (default 7-day annual trial; 14 days only as an A/B test) — 🔵 (RevenueCat trial-length data, correlational)
- BIZ-?? صفحة السعر بتبين المبلغ الكلي وتاريخ التحصيل جنب السعر الشهري (the price page shows the total charge and billing date next to the monthly price) — 🟡
- BIZ-?? باقة الامتحان شراء لمدة محددة من غير تجديد تلقائي (the exam package is a fixed-term purchase with no auto-renewal) — 🔵
- BIZ-?? الإلغاء بيعرض إيقاف مؤقت كبديل من غير ما يعطّل الإلغاء بضغطة (cancel offers a pause option without blocking one-tap cancel) — 🟡 (RevenueCat: pause leads to higher reactivation)
- BIZ-?? الاشتراكات على أندرويد وiOS عن طريق فوترة المتجر في مصر والسعودية (subscriptions on Android and iOS go through store billing in Egypt and KSA) — 🟢 (Google UCB list excludes EG/KSA)
- BIZ-?? سعر مصر بيتحدد قصاد سعر Duolingo المحلي مش بالتحويل من الدولار (the Egypt price is set against Duolingo's local price, not converted from USD) — 🔵
- BIZ-?? مفيش تقسيط (BNPL) على الاشتراكات (no BNPL on subscriptions) — 🔵 (ethical stance, no data)

GRW (growth, referrals, ratings)
- GRW-01 مكافأة الدعوة بتتفتح لما الصاحب يخلص أول درس، والطرفين ياخدوا نفس الحاجة (the invite reward unlocks when the friend finishes a first lesson, and both sides get the same reward) — 🟡 (Schmitt et al. 2011)
- GRW-02 المشاركة نفسها ملهاش مكافأة؛ الكارت بيحمل إنجاز حقيقي وبيتشارك على واتساب أولًا (sharing earns no reward; the card carries a real achievement and goes to WhatsApp first) — 🟡 (Duolingo YIR; MENA WhatsApp preference not benchmarked)
- GRW-03 لينكات Papo على دومين خاص بـApp Links/Universal Links مش Firebase Dynamic Links (Papo links run on our own domain with App Links/Universal Links, not Firebase Dynamic Links) — 🟢 (FDL shutdown 25 Aug 2025)
- GRW-04 طلب التقييم بالنافذة الأصلية بس، بعد لحظة نجاح، ومن غير سؤال قبله ولا زرار (rating requests use the native dialog only, after a success moment, with no question before it and no button) — 🟢 (Google In-App Review policy, Apple StoreKit)
- GRW-05 طلب التقييم مرة كل شهر على الأكتر ومش بعد غلطة أو دفع (ask for a rating at most once a month, and never after an error or a payment) — 🔵

Win-back additions to notification/onboarding rules
- NTF-?? رسايل الرجوع بتتبعت في بدايات طبيعية (أول الأسبوع السبت/الأحد، أول الشهر، ميعاد امتحان) (win-back messages go out on natural fresh starts: week start on Saturday/Sunday, month start, an exam date) — 🟡 (Dai/Milkman/Riis, foundational)
- NTF-?? رسايل الرجوع من غير ذنب ولا خسارة ستريك، وبتعرض خطوة صغيرة من مكان ما وقفت (win-back messages carry no guilt and no lost-streak framing, and offer one small step from where the user stopped) — 🟡
- NTF-?? تلات رسايل رجوع بحد أقصى، وبعدها سكوت إلا لو المستخدم طلب تذكير الامتحان (at most three win-back messages, then silence unless the user asked for an exam reminder) — 🔵
- ONB-?? سؤال ميعاد الامتحان في الأونبوردنج بيبني سبب الرجوع (ask for the exam date in onboarding so there is a reason to return later) — 🟡 (RevenueCat: users return when the need returns)

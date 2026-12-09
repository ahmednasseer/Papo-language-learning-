# Papo Technical Architecture + Privacy/Safety Foundations (as of 2026-11-23)

Evidence labels: **strong** = primary source (regulator, vendor docs, peer-reviewed) read this session; **medium** = reputable secondary source, a vendor's own claim, or a primary source known from before this session but not re-fetched; **inference** = my reasoning from the findings. Not legal advice. Items marked **[LAWYER]** need counsel.

Existing rules checked: D8 (performance budget), A6 (ASR is not the judge), K2 (DM safety), W5 (payments) in `F:/NewProject/papo-brain/rules/`. Proposed extensions are at the end of each section.

## 1. Offline-first / local-first architecture

### Takeaway
Mobile speeds in Egypt are improving but vary a lot, and data prices went up again in 2026. Lessons, SRS reviews and progress should work fully offline, with a simple server-authoritative event log for sync. Full CRDTs are only needed if collaborative editing is ever added, which Papo does not plan.

### Cited Findings
- Egypt's median mobile download speed more than doubled to 82.49 Mbps after 5G launched on 4 June 2025, against a 4G median of 46.42 Mbps. GSMA notes the gains weakened in later months (Sept 2025). Medium. — [GSMA](https://www.gsma.com/get-involved/gsma-membership/gsma_resources/5g-helped-egypt-and-tunisia-uplift-mobile-performance-to-new-levels/)
- Ookla's Speedtest Global Index for May 2026, as quoted by WorldData, puts Egypt's mobile download speed at 53.06 Mbps (80th in the world). Medium (aggregator). — [WorldData](https://www.worlddata.info/africa/egypt/telecommunication.php)
- One Egyptian operator averaged 25.45 Mbps in Q2 2026, with an Ookla "Consistent Quality" score of 51.8%. Medium. — [Ahram Online](https://english.ahram.org.eg/News/577332.aspx)
- Browser-based tests (SpeedOf.Me) show a mobile median of about 8 Mbps in H1 2026. The method differs from Ookla's, which skews toward newer phones and cities. Medium/weak. — [SpeedOf.Me](https://speedof.me/internet-speed/egypt)
- In May 2026 the NTRA approved price rises of 9–15% on some fixed and mobile internet packages. It also introduced a new EGP 5 mobile data package (the cheapest option had been about EGP 13), and made government and education websites free to access after a user's data runs out. The previous price increase was in January 2025. Medium (press). — [Ahram](https://english.ahram.org.eg/News/567428.aspx); [Egypt Today](https://www.egypttoday.com/Article/3/146940/Egypt-introduces-new-affordable-internet-plans-amid-15-telecom-price); [Egyptian Streets](https://egyptianstreets.com/2026/05/07/egypt-orders-cheaper-internet-and-mobile-packages/)
- Ink & Switch (2019) set out seven "local-first" ideals, starting with "No spinners: your work at your fingertips" and "Your work is not trapped on one device". They proposed CRDTs (for example Automerge) as the underlying technology. Kleppmann (2024) describes the ideals as a gradient, not a checklist. Strong (original essay). — [Ink & Switch](https://inkandswitch.com/local-first/); [Cambridge repository](https://www.repository.cam.ac.uk/handle/1810/297581)
- Existing rule D8 already sets the budget: 2 s cold start on a weak Android phone, a 30–40 MB app, and audio and lessons downloaded on demand. It cites Google Play (2017): about 1% fewer installs per extra 6 MB. — `papo-brain/rules/13-visual-design/D8-performance.md`

### Inferences
- **Decision: offline-first for the learning loop; online-only for the live AI tutor.** Lessons, the question bank, the SRS scheduler (R1 half-life model), XP and streaks run on the device against a local database (for example SQLite/Drift). Live AI voice cannot run offline at acceptable quality, so it is the only part that depends on the network.
- **Sync model: an append-only event log, not CRDTs.** Each answer or review is an immutable event (`item_id, ts, result, latency, device_id`) queued locally and uploaded in batches. The server replays the events to rebuild state. Learning events are additive, so most conflicts disappear. The few mutable fields (settings, the streak "freeze") use last-writer-wins with server timestamps. Streaks, XP and paid entitlements must be **server-authoritative**, both to prevent cheating (X3) and because they touch billing (W5). CRDTs add complexity Papo doesn't need, because no two users edit the same document.
- Download lessons in unit-sized packs over Wi-Fi by default, use Opus-compressed audio, and show a "download this unit" control. That keeps D8's 30–40 MB base app and respects users with metered data, given that prices went up 9–15% in 2026.
- The zero-rating of "education websites" is a possible lever. Ask NTRA or the operators whether a registered education app's domains can be zero-rated. [Needs business/legal check]

### Gaps
- I found no reliable 2026 figure for the price of 1 GB of mobile data in Egypt, and no affordability index (cost of data as a share of income) for Egypt or the Gulf this session.
- I found no published data on how often Egyptian learners are offline during typical study times.

## 2. German speech recognition and pronunciation assessment (2026)

### Takeaway
Pronunciation scoring for German exists from vendors and roughly agrees with human raters (about r 0.5–0.8), but it is weaker for prosody, children and accented speech. I found no study that measured it on Arabic speakers of German. Rule A6 stands: the score is an estimate, low confidence triggers a re-prompt, and Papo builds its own Arabic-accented German test set before launch.

### Cited Findings
- Azure Pronunciation Assessment is generally available for German (along with en-US/GB/AU, zh, fr, ja, es); other languages are in preview. Strong (vendor). — [Microsoft Tech Community](https://techcommunity.microsoft.com/blog/azure-ai-foundry-blog/speech-pronunciation-assessment-is-generally-available/3740894); [Language learning overview](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-learning-overview)
- Azure bills Pronunciation Assessment per hour per feature, "charged as standard Speech to Text". The free tier gives 5 audio hours a month of real-time speech-to-text and 0.5 M neural TTS characters a month. When I fetched the US pricing page, every dollar amount displayed as "$-". A community Q&A from November 2025 gives conflicting figures of $1/h and $1.32/h. The China-region page lists ¥3.05 per hour per feature (updated 2026-07-08). Medium; check the price in the Azure calculator. — [Azure pricing](https://azure.microsoft.com/en-us/pricing/details/speech/); [MS Q&A](https://learn.microsoft.com/en-us/answers/questions/5608069/pricing-and-usage-of-pronunciation-assessment-feat); [Azure China](https://www.azure.cn/en-us/pricing/details/cognitive-services/)
- Microsoft says its assessment reaches a Pearson correlation above 0.5 with human judges. Medium (vendor's own claim). — [MS Responsible AI note](https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/speech-service/pronunciation-assessment/characteristics-and-limitations-pronunciation-assessment)
- An Arabic phoneme-assessment study (2026 preprint) found Azure correlated with speech-language pathologists at only PCC 0.532–0.672, lower than the authors' own system. Medium (preprint). — [Harf-Speech, arXiv 2604.06191](https://arxiv.org/pdf/2604.06191)
- Duolingo reports that its intelligibility-based pronunciation model reaches Spearman 0.82 with experts, close to the agreement between human raters. Medium (vendor). — [Duolingo English Test blog](https://blog.englishtest.duolingo.com/new-research-in-language-learning-a-pronunciation-scoring-model-built-around-intelligibility-not-imitation)
- Hybrid goodness-of-pronunciation (GOP) methods that model uncertainty and weight phonemes differently improve scoring. They were tested on Dutch- and Mandarin-accented English. Medium (2025 preprint). — [arXiv 2506.12067](https://arxiv.org/html/2506.12067v2)
- Raters agree more on segmental accuracy than on fluency or prosody. On children's speech, automatic mispronunciation detection agreed on fewer than 50% of phonemes. Medium (search summary of the papers). — [ACL 2024](https://aclanthology.org/2024.acl-long.95.pdf); [NSF PAR](https://par.nsf.gov/biblio/10647025)
- On L2-ARCTIC (which includes Arabic-L1 speakers reading **English**), Whisper and AssemblyAI were the most accurate of five ASR systems on read speech, with match error rates of 0.054 and 0.056. Medium. This is English, not German. — [Düsseldorf 2024](https://slam.phil-fak.uni-duesseldorf.de/papers/2024/akhilesh-2024-l2english.pdf)
- Recent work on L2 ASR shows that accuracy depends on proficiency, and adapts models by proficiency level. Medium (preprint). — [arXiv 2510.10738](https://arxiv.org/html/2510.10738v1)
- OpenAI lists `gpt-realtime-whisper` (streaming transcription) at $0.017/min. Medium (search summary of the pricing page). — [OpenAI pricing](https://openai.com/api/pricing/)
- Praktika, an AI language tutor, uses a transcription API to handle accented and fragmented speech. A Baseten case study reports 300 ms p50 latency and 50% lower transcription costs. Medium (vendor case studies). — [OpenAI – Praktika](https://openai.com/index/praktika); [Baseten – Praktika](https://www.baseten.co/resources/customers/praktika/)
- **Turn-taking latency:** In 10 languages, people avoid overlapping and keep the silence between turns short. Average gaps per language fall within about 250 ms of the cross-language mean (Stivers et al., PNAS 2009). The often-quoted "~200 ms" figure comes from secondary sources. Levinson & Torreira (2015) note that planning an utterance takes over 600 ms, so speakers must plan the next turn while the other person is still talking. Strong. — [PNAS/PubMed 19553212](https://pubmed.ncbi.nlm.nih.gov/19553212/); [Levinson & Torreira 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4464110)
- Speak says that chaining separate STT, LLM and TTS steps added lag and errors at every hop. It says moving to the speech-to-speech Realtime API lets its tutor respond "as fast or faster than a human partner". Medium (vendor blog). — [Speak blog](https://speak.com/blog/live-roleplays)

### Inferences
- **Decision: two speech paths.**
  1. *Scored drills* (S3 pronunciation, read-aloud) use a pronunciation-assessment API (Azure de-DE; SpeechSuper is the alternative to benchmark) on short clips. Latency of 1–2 s is acceptable here because the learner is waiting for feedback, not talking.
  2. *Free conversation* (AI tutor) uses a speech-to-speech model, with a target of about 500–800 ms from the end of the learner's turn to the first audio. Learners need more processing time, so pauses can be tuned longer than the 200 ms native-speaker norm, and the tutor should not interrupt early. Endpointing must tolerate long L2 pauses (A6: hesitation is not an error).
- **On-device:** use an on-device ASR model (Whisper-small/turbo-class or a successor, quantized) only for offline "did you say the target word?" checks, never for scoring. Running it on low-end Android works against D8, so make it an optional download. [I did not benchmark this; it is inference]
- **Pre-launch gate (extends A6):** record 30–50 Egyptian and Gulf learners (A1–B1, mixed gender), have two or more German-teacher raters score them, compute the correlation with the vendor, and per-phoneme false-rejection rates for known Arabic-L1 trouble spots (/p/ vs /b/, /ʏ ø/, /ç/, final devoicing, vowel length). Use vendor scores only for phonemes where agreement with the raters is ≥ about 0.6. Show them as coaching, never as a pass/fail gate.

### Gaps
- I found no published WER or pronunciation-scoring benchmark for **Arabic-accented German** from any vendor or paper.
- I did not verify SpeechSuper's German coverage or pricing, or Google Cloud STT/Chirp's German pronunciation features, this session.
- I found no 2026 head-to-head benchmark of on-device German ASR on low-end Android.

## 3. AI tutor unit economics

### Takeaway
Voice is what drives cost. At 2026 list prices, speech-to-speech costs about $0.02–0.43 per minute depending on the model and caching. A cost ceiling (minutes per month per plan), a "mini" or cached model by default, and text-first practice keep the cost per paying user to roughly $1–4 a month. That fits Egyptian pricing only if voice minutes are capped.

### Cited Findings
- OpenAI Realtime audio is billed per token. User audio is 1 token per 100 ms (600/min); assistant audio is 1 token per 50 ms (1,200/min). Strong (OpenAI docs; no prices on that page). — [OpenAI realtime costs](https://developers.openai.com/api/docs/guides/realtime-costs)
- `gpt-realtime-2.1` costs $32 per 1M audio input tokens ($0.40 cached) and $64 per 1M audio output. `gpt-realtime-2.1-mini` costs $10 in ($0.30 cached) and $20 out. Third-party estimates for a 15-minute session: flagship about $0.43/min uncached and $0.07/min cached; mini about $0.13/min uncached and $0.023/min cached. Medium (third-party; the per-minute numbers depend on each author's assumptions). — [Forasoft](https://www.forasoft.com/article/openai-realtime-api-pricing); [Cekura](https://www.cekura.ai/blogs/openai-realtime-api-pricing); [eesel](https://www.eesel.ai/blog/gpt-realtime-mini-pricing)
- "GPT-Live 1" is listed at about $0.05 per minute (billed per second, tools billed separately), checked 12 Nov 2026. Medium/weak (aggregator; not confirmed on OpenAI's page). — [aipricing.guru](https://www.aipricing.guru/models/gpt-live-1/); [developersdigest](https://www.developersdigest.tech/voice-agents/openai-realtime)
- Duolingo's gross margin fell in Q4 2024 (full year 72.8%) and in Q1 2025 (71.1%), mainly because of generative AI costs from Max. The company said most AI cost came from Video Call. In Q2 2025, lower API and token costs improved margins, and management said it would cut regional Max prices as costs fall (Max is about $70/year in India). Strong (SEC filing) / medium (transcripts and analysis). — [SEC 8-K](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000039/q4fy24duolingo12-31x24shar.htm); [Investing.com transcript](https://ng.investing.com/news/transcripts/earnings-call-transcript-duolingo-q4-2024-revenue-beats-forecast-stock-drops-93CH-1788164); [AOL Q2 transcript](https://www.aol.com/finance/duolingo-duol-q2-2025-earnings-230249111.html); [Substack](https://sergeycyw.substack.com/p/duolingo-q1-2025-earnings-analysis)
- A third-party report says Duolingo cut its most expensive AI feature to under a cent per call. Weak/medium (I read only the headline). — [TIKR](https://www.tikr.com/blog/duolingo-cut-its-priciest-ai-feature-to-under-a-penny-a-call-heres-what-that-does-to-margins)
- Speak picks TTS providers by language pair and use case (pronunciation, code-switching, voice quality, latency). Weak (wiki). — [Latent Space wiki](https://latent.space/wiki/speak-ba0259c2/)

### Inferences (worked cost model; all numbers are my estimates)
- **Voice:** a learner doing 30 voice minutes a month costs about $0.7 (mini, cached), $1.5 (GPT-Live at $0.05), $3.9 (mini, uncached) or $13 (flagship, uncached). Heavy users at 120 minutes cost four times that.
- **Text chat:** using a small model with a cached system prompt, the cost is probably well under $0.30 per active user per month. Text is cheap; voice is the problem.
- **Scored drills:** Azure at about $1–1.3 per audio hour means 10 minutes of drill audio a month costs about $0.2.
- **Guardrails to fix before coding:** (1) a server-side minute budget for each plan (free tier: a short trial; paid tier in Egypt: about 30–60 minutes a month, more in Gulf plans); (2) default to a mini or cached model, with flagship only for mock exams; (3) stable system prompts to get cached input pricing; (4) hard session limits and silence timeouts; (5) a model-routing layer behind an interface so Papo can switch vendors (OpenAI, Azure OpenAI, Gemini Live, open-source on Baseten) as prices drop. Duolingo shows these costs fall quickly year to year.
- If an Egyptian subscription is around EGP 150–250 a month (an assumption; see the pricing notes in `growth_mena.md`), that's about $3–5 at a rough 50 EGP/USD (unverified this session). After the store's 15% subscription cut, uncapped voice would wipe out the margin. Capped voice at about $1–1.5 fits.

### Gaps
- I couldn't confirm the official OpenAI per-token prices on openai.com itself this session. The figures above come from third parties.
- I found no published cost per user for Speak, Praktika or Duolingo Max.
- I did not compare Gemini Live, Azure Voice Live or ElevenLabs TTS pricing this session.
- I did not verify 2026 subscription prices for competitors in Egypt or the Gulf.

## 4. Privacy and AI regulation (GDPR, Egypt, KSA, UAE, children, EU AI Act)

### Takeaway
Treat voice recordings as sensitive. Don't use voice to identify users (that turns it into biometric data under GDPR Article 9). Egypt's PDPL is now in force with permits for cross-border transfers, and its compliance window closed around 1 Nov 2026. The EU AI Act lists systems that "evaluate learning outcomes" in education institutions as high-risk. A consumer app is probably outside that, but a Goethe-readiness score is a gray zone. **[LAWYER]** on all four regimes.

### Cited Findings
- **GDPR / voice:** EDPB Guidelines 02/2021 on Virtual Voice Assistants (v2.0, adopted 7 July 2021) say voice data becomes biometric (Art. 4(14)) when it is processed to uniquely identify a person. That requires an Art. 9 exception, in practice explicit consent, plus an Art. 6 basis, and a non-biometric alternative must be offered. Strong (EDPB). — [EDPB VVA v2.0](https://www.edpb.europa.eu/system/files/2021-07/edpb_guidelines_202102_on_vva_v2.0_adopted_en.pdf); [CNPD summary](https://cnpd.public.lu/en/actualites/international/2021/07/edpb-guidelines_on_VVA.html)
- **GDPR reach:** GDPR applies to non-EU companies that offer goods or services to people in the EU (Art. 3(2)). Medium (known primary text; not fetched this session). — [GDPR Art. 3](https://gdpr-info.eu/art-3-gdpr/)
- **GDPR children:** for information-society services offered directly to a child on the basis of consent, parental consent is needed below 16. Member states can lower this to 13 (Art. 8). Medium (not fetched this session). — [GDPR Art. 8](https://gdpr-info.eu/art-8-gdpr/)
- **Egypt PDPL 151/2020:** the executive regulations were issued by Ministerial Decree 816/2025, dated 1 Nov 2025 and published around 25 Dec 2025. They make the Personal Data Protection Centre (PDPC) the regulator, set up a licensing and permit regime, and require a separate PDPC licence or permit before transferring personal data outside Egypt (Art. 16). One firm gives a one-year compliance deadline of about 1 Nov 2026, which has now passed. Sources disagree on the decree number (81 or 816) and the entry-into-force date. Medium (several law firms). — [CMS](https://cms.law/en/are/legal-updates/egypt-s-pdpl-executive-regulations-issued-one-year-compliance-countdown-begins); [Baker McKenzie 2026](https://www.bakermckenzie.com/en/insight/publications/2026/01/egypt-important-data-protection-update); [Al Tamimi](https://www.tamimi.com/news/from-policy-to-practice-egypt-issues-executive-regulations-of-the-personal-data-protection-law); [Clyde & Co 2026](https://www.clydeco.com/en/insights/2026/01/egypt-regulatory-update-on-data-privacy); [Law text (Andersen)](https://eg.andersen.com/wp-content/uploads/2026/02/Law-No.-151-of-2020.pdf)
- **Saudi PDPL:** fully enforceable since 14 Sept 2024, including the Personal Data Transfer Regulation. Cross-border transfers are allowed only when PDPL conditions are met, with a national-security and vital-interests test. Medium (law firms). — [Clyde & Co 2024](https://www.clydeco.com/en/insights/2024/09/saudi-arabia-s-personal-data-protection-law-become); [King & Spalding](https://www.kslaw.com/insights/articles/international-personal-data-transfers-under-saudi-arabias-data-protection-law); [DLA Piper](https://www.dlapiperdataprotection.com/index.html?c=SA&t=law)
- **UAE PDPL (Federal Decree-Law 45/2021):** in effect since 2 Jan 2022, but as of the latest sources I found (PwC Dec 2024, Clifford Chance Mar 2025), its executive regulations had not been issued and enforcement had not started. I did not verify the 2026 status. Medium. — [Clifford Chance 2025](https://www.cliffordchance.com/insights/resources/blogs/talking-tech/en/articles/2025/03/doing-business-in-the-middle-east--data-transfers-in-the-uae-and-ksa.html); [PwC](https://www.pwc.com/m1/en/publications/navigating-cross-border-data-transfers.html)
- **EU AI Act:** Annex III point 3(b) lists as high-risk "AI systems intended to be used to evaluate learning outcomes, including when those outcomes are used to steer the learning process … in educational and vocational training institutions at all levels". Recital 56 explains the reasoning. A provisional "Digital Omnibus" agreement reportedly moves the Annex III deadline to 2 Dec 2027; other sources still say 2 Aug 2026. Strong (text) / medium (timeline; confirm with counsel). — [Recital 56](https://artificialintelligenceact.eu/recital/56/); [CASRAI](https://casrai.org/news/ai-act-annex-iii); [Utrecht Univ.](https://www.uu.nl/en/organisation/ai-policy/teachers/ai-compliance/high-risk-ai)
- **COPPA (US):** the FTC amended the COPPA Rule in 2025 (separate parental consent before disclosing children's data to third parties, data-retention limits). It applies only to services directed to US children under 13 or with actual knowledge of them. Medium (prior knowledge; not fetched this session). — [FTC COPPA](https://www.ftc.gov/legal-library/browse/rules/childrens-online-privacy-protection-rule-coppa)
- **UK Age Appropriate Design Code:** 15 standards, including high-privacy defaults and data minimization for services likely to be accessed by under-18s in the UK. Medium (prior knowledge; not fetched this session). — [ICO AADC](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/)

### Inferences
- **Decisions to fix now:**
  1. *No voice biometrics.* Never use voiceprints for login or speaker ID. That keeps voice out of Art. 9 "biometric" processing under GDPR, though it is still personal data.
  2. *Ephemeral audio by default.* Process audio for scoring or conversation, then delete it within a short window (for example 30 days or less, with only transcripts and scores kept). Opt-in "help improve Papo" consent is the only route for keeping audio for model training, and it can be withdrawn.
  3. *Vendor settings:* zero data retention or no training on API data, plus DPAs/SCCs with each AI vendor.
  4. *Data residency:* Egypt's transfer permit (Art. 16) and the Saudi transfer rules mean sending Egyptian or Saudi learners' audio to US/EU AI endpoints needs a legal basis or a permit. Get the PDPC licensing question answered before launch. **[LAWYER]**
  5. *Age:* the minimum age is 18 for AI voice chat and any free text (aligned with K2), or 16 with a parental flow. Use an age gate at signup. This avoids most of COPPA, GDPR Art. 8 and AADC.
  6. *AI Act position:* Papo is a consumer app, not an "educational institution", so Annex III 3(b) probably does not apply. But calling the Goethe-readiness score (E2/E4) an official assessment, or selling it to schools or language institutes (B2B), could bring it into scope. Label it as a "practice estimate". Article 50 transparency (disclosing that users are talking to an AI) applies either way. Make Papo say it is an AI. **[LAWYER]**
- Gender separation (from the parent project's values) is a product rule, not a legal one. It doesn't change these data rules, but gender is personal data: collect it only if a feature actually uses it.

### Gaps
- I did not confirm the Egyptian PDPC licence fees or the exact categories of data that need a cross-border permit.
- I could not confirm whether the UAE PDPL executive regulations were issued in 2025–2026.
- I did not confirm whether the AI Act "Digital Omnibus" postponement became law.
- I did not research whether Egyptian law treats voice as "sensitive data" (biometric).
- I did not research GDPR-compliant consent wording in Arabic.

## 5. Apple App Store and Google Play policies

### Takeaway
There are five store requirements that shape architecture: (1) consent before sending personal data to third-party AI (Apple 5.1.2(i), Nov 2025); (2) in-app reporting of AI output (Play); (3) in-app and web account deletion (both stores); (4) store billing for digital subscriptions (W5 already covers this); (5) kids-category restrictions, which Papo avoids by targeting adults.

### Cited Findings
- On 13 Nov 2025 Apple revised guideline 5.1.2(i): apps must clearly disclose when personal data is shared with third parties, **including third-party AI**, and get explicit permission first. Developer forum threads show apps rejected under 5.1.1(i)/5.1.2(i) for sending data to AI services without consent, including a kids' educational app. Medium/strong (TechCrunch plus Apple forums). — [TechCrunch](https://techcrunch.com/2025/11/13/apples-new-app-review-guidelines-clamp-down-on-apps-sharing-personal-data-with-third-party-ai); [Apple forum 816140](https://developer.apple.com/forums/thread/816140); [Apple forum 815715](https://developer.apple.com/forums/thread/815715)
- Google Play's AI-Generated Content policy says apps that generate content with AI (chatbots, voice) must include in-app user reporting or flagging, use those reports to inform filtering and moderation, and comply with all other Play policies. It has been enforced since early 2024. Strong (Google). — [Play policy 13985936](https://support.google.com/googleplay/android-developer/answer/13985936); [Understanding AI-generated content policy](https://support.google.com/googleplay/android-developer/answer/14094294); [Android Developers Blog 2024](https://android-developers.googleblog.com/2024/06/enabling-safe-ai-experiences.html)
- Google Play: if an app lets users create an account anywhere, it must offer account deletion in the app **and** a web link (entered in the Data safety form) where users can request account and data deletion without reinstalling the app. Any data retained must be disclosed. Strong (Google). — [Play account deletion](https://support.google.com/googleplay/android-developer/answer/13327111); [Blog Apr 2023](https://android-developers.googleblog.com/2023/04/giving-people-more-control-over-their-data.html)
- Apple guideline 5.1.1(v): apps that support account creation must let users start account deletion inside the app. Guideline 3.1.1 requires in-app purchase for digital content and subscriptions (with regional exceptions). Medium (prior knowledge; the current text was not fetched this session). — [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

### Inferences
- **Architecture consequences:**
  1. A consent screen, shown just before the first AI tutor session, that names the AI vendor or vendors and the data sent (voice, transcript). Store consent server-side with a version, and let users withdraw it in settings. The same screen covers GDPR and Egyptian PDPL consent.
  2. A "report this reply" control on every AI message or turn, stored with the transcript snippet for review. This extends the reporting K2 requires for user DMs to AI output.
  3. Account deletion in 3 taps or fewer (matching the parent project's UX rule) plus a web page. Deletion must reach the vendors' copies of audio and transcripts too, so design data lineage from day one.
  4. Moderation of AI output: an input/output safety filter (Arabic and German), and the AI must refuse romantic or sexual role-play. Papo's values and K2 point the same way.
  5. Avoid the Kids category and "Designed for Families" unless there's a deliberate plan, because those bring stricter rules on third-party SDKs and AI.

### Gaps
- I did not fetch the current Apple App Review Guidelines text, so whatever was added between Nov 2025 and Nov 2026 is unverified.
- I did not check Google Play's 2026 policy updates (for example any new AI disclosure, age-verification or user-choice billing changes in Egypt or the Gulf).
- I did not check Apple's or Google's alternative billing rules for Egypt, Saudi Arabia or the UAE in 2026.

### Proposed rule extensions (for papo-brain/rules)
- **D8 (extend):** core learning works fully offline; sync is an event log; streaks, XP and entitlements are server-authoritative; unit packs download over Wi-Fi by default.
- **A6 (extend):** pre-launch gate of 30–50 Arabic-L1 German speakers with 2+ human raters; show a vendor score only for phonemes with agreement of about 0.6 or more; tolerant endpointing; tutor turn latency target about 500–800 ms.
- **K2 (extend):** AI output gets the same report flow as DMs (a Play requirement); AI voice and free text for 18+ only (or 16+ with parents); the AI discloses that it is an AI.
- **W5 (extend):** each plan has a server-side voice-minute budget; voice cost goes through a model router; keep AI cost per paying user under about 30% of net revenue (inference target).
- **New P-privacy rule:** no voice biometrics; delete raw audio quickly; opt-in only for training; consent before third-party AI (Apple 5.1.2(i)); in-app and web deletion; an Egyptian PDPC transfer permit before launch [LAWYER].

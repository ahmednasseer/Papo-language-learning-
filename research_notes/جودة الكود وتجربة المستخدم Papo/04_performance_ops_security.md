# Flutter performance on low-end Android, CI/CD and release operations, security and store compliance (2025–2026), for Papo

Researched 2026-11-26. Budgets taken as already decided: tap feedback ≤100ms, screen from cache ≤400ms, cold start ≤2s on low-end Android, app size 30–40MB, Rive/Lottie animation, AI calls only through a server proxy.
Source quality: [P] = primary (Flutter, Google, Apple, OWASP or vendor docs); [V] = a vendor writing about competitors; [B] = blog or community post. Items with no source I could fetch are under Gaps or Inferences.

## 1. Performance: rendering engine, jank, startup, size

### Takeaway
Impeller (Flutter's newer rendering engine) is the default on Android API 29+ when the device has Vulkan, and older or non-Vulkan devices fall back to OpenGL automatically. Many low-end phones in Egypt therefore need testing on both paths. Jank is usually caused by build cost, saveLayer, Opacity, clipping and non-lazy lists. Measure it in profile mode on the cheapest target phone. For app size, the main tools are the app bundle, `--split-debug-info`/`--obfuscate`, `--analyze-size`, and checking what each native package (Rive especially) adds.

### Cited Findings
- **Impeller default:** "As of the 3.27 release, Impeller is the default rendering engine for both iOS and Android API 29+." On lower Android versions, or devices without Vulkan, "Impeller falls back to the legacy OpenGL renderer. No action on your part is necessary" — [Flutter docs: Impeller](https://docs.flutter.dev/perf/impeller) [P]
- **Vulkan requirements:** Impeller's Vulkan backend needs Vulkan 1.1 plus certain extensions. Android 9 and older always use OpenGL, and devices missing the extensions drop to OpenGL — [Flutter engine docs: android.md](https://flutter.googlesource.com/mirrors/engine/+/refs/heads/main/impeller/docs/android.md) [P]
- **No more Skia on non-Vulkan devices:** a late-2024/2025 engine commit enables Impeller's own OpenGL ES backend on non-Vulkan Android, replacing the older Skia-GL fallback — [engine commit #56591](https://dart.googlesource.com/external/github.com/flutter/engine/+/5f8e6e465584599bef234b5fea4320cf78041cc2%5E%21). A third-party article says Flutter 3.44 removed the Skia path on Android 10+ — [levelup.gitconnected](https://levelup.gitconnected.com/flutter-just-removed-skia-from-every-modern-android-device-impeller-vulkan-is-now-mandatory-b52de5038587) [B, not verified against official notes]
- **Opting out of Impeller:** for debugging, `flutter run --no-enable-impeller`. In production, set `io.flutter.embedding.android.EnableImpeller=false` in AndroidManifest — [Flutter docs: Impeller](https://docs.flutter.dev/perf/impeller) [P]
- **Frame budget:** at 60Hz a frame has about 16ms (about 8ms to build and 8ms to render). At 120Hz the total target is under 8ms. Profile in profile mode on the lowest-end target device — [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices) [P]
- **Common jank fixes** — [Flutter performance best practices](https://docs.flutter.dev/perf/best-practices) [P]:
  - Call setState on the smallest subtree that changes.
  - Use widgets, not helper functions.
  - Give AnimatedBuilder a pre-built `child`.
  - Minimise saveLayer (ShaderMask and ColorFilter trigger it; detect with `checkerboardOffscreenLayers`).
  - Use AnimatedOpacity instead of Opacity.
  - Use borderRadius instead of clipping, and avoid `Clip.antiAliasWithSaveLayer`.
  - Use ListView.builder or other lazy lists.
  - Avoid intrinsic layout passes ("Track layouts" in DevTools).
  - Do not override `operator ==` on widgets.
- **Measuring size:** never measure a debug build. Use `flutter build appbundle` with Play Console → Android vitals → App size, or `flutter build apk --analyze-size`, which writes a JSON file you can open in the DevTools app-size tool and diff between two builds — [Flutter docs: app size](https://docs.flutter.dev/perf/app-size) [P]
- **Size reduction:**
  - `--split-debug-info` "can dramatically reduce code size".
  - Upload an AAB, not an APK, so Play serves only the device's ABI and density.
  - Deferred components (Android only).
  - Remove unused resources and compress images.
  - Platform guards such as `Platform.isX` let tree shaking drop code for other platforms.
  - Source: [Flutter docs: app size](https://docs.flutter.dev/perf/app-size) [P]. The only number on the page is from an old Flutter 1.17 demo app (5.4MB download); it is outdated.
- **Rive runtime size:** Rive's official figure for Android arm64-v8a is about 2.40MB download and 7.03MB install, added to an empty app — [Rive runtime sizes](https://rive.app/docs/runtimes/runtime-sizes.md) [P/vendor]. One Flutter developer measured an APK going from 18.2MB to 70.0MB with one NDK version and 25.4MB with another — [itnext](https://itnext.io/how-i-drastically-reduced-my-flutter-app-size-by-80mb-with-just-one-line-of-code-967ba19cef98) [B]. Wikimedia's native Android estimate was +14.8MB to the AAB and +5–6MB download on arm64 — [Phabricator T433250](https://phabricator.wikimedia.org/T433250) [B, native not Flutter]. Rive says its files are 10–15x smaller than equivalent Lottie JSON — [Rive blog](https://rive.app/blog/rive-as-a-lottie-alternative) [V]
- **Rive and 16KB page size:** the older `rive` 0.13.x shipped .so files with 4KB alignment, which Play rejects. The fix is in the 0.14 line — [DEV](https://dev.to/uianimation/psa-for-flutter-developers-using-rive-animations-fixing-google-plays-new-16kb-page-size-error-lnd) [B]
- **Isolates:** the best-practices page refers to the separate concurrency page — [Flutter docs: isolates](https://docs.flutter.dev/perf/isolates) [P, not fetched in detail]

### Inferences
- Many cheap Android 10+ phones in Egypt have weak Vulkan drivers or lack the required extensions. The same build can therefore run Impeller-Vulkan on one phone and Impeller-GL on another. The test device matrix needs at least one phone on each path, plus Android 8/9 if minSdk allows it.
- Impeller compiles shaders ahead of time, which removes the old first-run "shader compilation jank" that the SkSL warm-up used to work around. The old warm-up workflow is no longer needed on Impeller (my reading; not confirmed from an official page this session).
- If Papo uses both Rive and Lottie, it pays for two runtimes. Choosing one (Rive, because it is interactive and its files are small) and measuring with `--analyze-size` both with and without it protects the 30–40MB budget.
- Startup: keep `main()` light, put Firebase/Sentry/RemoteConfig init after the first frame where possible, show cached data first, then refresh. No measured 2025 number was found on this.

### Gaps
- I found no official 2025–26 page with cold-start numbers for Flutter on a low-end device, or a step-by-step startup recipe (deferred init, splash). It needs our own measurement (`flutter run --profile --trace-startup`).
- No direct size comparison of the Lottie runtime against Rive in Flutter.
- Not covered: image/audio caching libraries (cached_network_image, just_audio caching), font subsetting for Arabic and German fonts, deferred components on Play in practice.
- I could not confirm the claim that Flutter 3.44 removed Skia.

## 2. CI/CD and releases: tools, flavors, versioning, staged rollout, code push

### Takeaway
All three CI tools work. GitHub Actions is cheapest for Linux/Android, but its macOS minutes are billed at 10x. Codemagic is the easiest for Flutter and iOS and has 500 free M1 minutes. Comparisons between them are mostly written by the vendors themselves. Flavors are native product flavors plus `--flavor` and `appFlavor`. Apple's phased release is a fixed 7-day schedule (1→2→5→10→20→50→100%). Shorebird patches only Dart code and is policy-compliant as long as the app's purpose does not change.

### Cited Findings
- **Flavors:** `productFlavors` in `build.gradle.kts` (with `applicationIdSuffix`), per-flavor resources in `src/<flavor>/res`, `flutter build appbundle --flavor production`, the `appFlavor` constant from `services.dart`, `default-flavor` in pubspec, and per-flavor assets. With AGP 9+, a `resValue` for app_name fails; put it in strings.xml instead — [Flutter docs: flavors](https://docs.flutter.dev/deployment/flavors) [P]. The page does not mention `--dart-define-from-file`.
- **GitHub Actions cost:** macOS minutes count at 10x Linux, so the 2,000 free minutes are about 200 macOS minutes. Codemagic's own comparison lists rates of about $0.062–0.114/min and says its figures are as of May 2026 — [Codemagic vs GitHub Actions](https://codemagic.io/codemagic-vs-github-actions) [V]
- **Codemagic free tier:** 500 macOS M1 minutes free per month, and pay-as-you-go capped at $299/month — [GitHub Marketplace: Codemagic](https://www.github.com/marketplace/codemagic-ci-cd) [V]
- **Bitrise:** Codemagic describes Bitrise as a prepaid commitment plus overages — [Codemagic vs Bitrise](https://codemagic.io/codemagic-vs-bitrise) [V]. Bitrise's own comparison — [Bitrise blog](https://bitrise.io/blog/post/flutter-ci-cd-github-actions-vs-bitrise) [V]
- **Build speed:** a claimed 6m43s on Codemagic M4 vs 16m10s on GitHub Actions — [daily.dev](https://daily.dev/posts/why-github-actions-isn-t-built-for-mobile-ci-cd-and-what-to-use-instead--4avpnkk3u) [B]. The sources disagree on which time belongs to which service, so this is unverified.
- **Apple phased release:** 1%, 2%, 5%, 10%, 20%, 50%, 100% over 7 days. It applies only to automatic updates; anyone can still update manually. Total pause time is capped at 30 days, and "Release to All Users" is available at any point — [App Store Connect Help](https://developer.apple.com/help/app-store-connect/update-your-app/release-a-version-update-in-phases/) [P]
- **Android vitals bad-behaviour thresholds:** user-perceived crash rate 1.09% and ANR 0.47% overall, 8% per device model. Crossing them can reduce visibility in Play and add a warning on the listing — [Android vitals](https://developer.android.com/vitals); [Android Developers blog 2022](https://android-developers.googleblog.com/2022/10/raising-bar-on-technical-quality-on-google-play.html) [P, the thresholds date from 2022 and are still current]
- **Shorebird on Google Play:** the device-abuse policy "does not apply to code that runs in a virtual machine or an interpreter", and patches run in the Dart VM — [Shorebird FAQ](https://docs.shorebird.dev/code-push/faq/) [V]
- **Shorebird on the App Store:** compliant under guideline 3.3.1(B) as long as the app's primary purpose does not change — [Shorebird FAQ](https://docs.shorebird.dev/code-push/faq/) [V]
- **What Shorebird can patch:** Dart only. Native code, assets and the Flutter version cannot be patched, so a new image or Rive file needs a store release. Roll back a bad patch rather than deleting it. Billing is per patch install, with a free Hobby plan — [Shorebird FAQ](https://docs.shorebird.dev/code-push/faq/) [V]

### Inferences
- A small Papo team could run PR checks (`flutter analyze`, `dart format --set-exit-if-changed`, tests, golden diffs) on Linux in GitHub Actions, and run iOS release builds on Codemagic or a cheap macOS runner. That keeps macOS minutes for releases only.
- `--dart-define-from-file=env/prod.json` holds non-secret settings only (API base URL, flags). Anything in it ends up in the binary.
- Releases: roll out on Play at 1–5% → 20% → 50% → 100%, and stop if crash rate approaches 1.09% or ANR approaches 0.47%. On iOS, use phased release.
- Shorebird does not fit Papo's lesson content (assets and audio). The content should come from the server/CMS instead.

### Gaps
- I found no official Play Console page on staged rollout percentages or halting a rollout in this session. The halt feature is well known but was not cited.
- Not covered: Conventional Commits/semver tooling (release-please, semantic-release), release trains, golden-test tools (alchemist), and GitHub's 2026 changes to runner pricing.

## 3. Feature flags, crash reporting, analytics

### Takeaway
Crashlytics is free and simple. Sentry is broader (performance tracing, breadcrumbs, screenshots), but almost all comparisons are written by Sentry. Whichever is chosen, obfuscation symbols must be uploaded from CI or stack traces cannot be read.

### Cited Findings
- **Crashlytics vs Sentry:** Crashlytics is a lightweight crash reporter inside Firebase, and performance monitoring is a separate Firebase product. Sentry covers errors plus performance and supports obfuscated Flutter stack traces — [Sentry vs Crashlytics guide](https://sentry.io/resources/sentry-vs-crashlytics-mobile-developers-guide) [V]; [UXCam](https://uxcam.com/blog/sentry-vs-crashlytics) [B]
- **Symbol files:** obfuscation requires keeping the symbols file and using `flutter symbolize -i <trace> -d app.android-arm64.symbols`. Enum names are not obfuscated, and code that depends on `runtimeType.toString()` breaks — [Flutter docs: obfuscate](https://docs.flutter.dev/deployment/obfuscate) [P]

### Inferences
- Event names in snake_case with an object_action pattern (`lesson_completed`), no user IDs or names in event properties, and no free text from the AI chat. No 2025 source was found for this naming convention.

### Gaps
- I did not research or verify Firebase Remote Config, Unleash, PostHog or Statsig (features, pricing, offline caching), or Sentry/Crashlytics pricing.

## 4. Security: secrets, storage, pinning, obfuscation, attestation, MASVS

### Takeaway
The official Flutter docs say obfuscation "does not protect secrets" and that storing API keys in the app is bad practice, which supports the server-proxy decision. Play Integrity should be used tiered and verified on the server, with telemetry first and enforcement later. It does not replace an anti-abuse strategy.

### Cited Findings
- **Obfuscation limits:** it only renames symbols, does not encrypt resources, and does not stop reverse engineering. "Storing API keys or other secrets in an app is a poor security practice." — [Flutter docs: obfuscate](https://docs.flutter.dev/deployment/obfuscate) [P]
- **What Play Integrity checks:** `appIntegrity`, `deviceIntegrity` and `accountDetails`. The optional extras are `MEETS_STRONG_INTEGRITY`, `appAccessRiskVerdict`, `playProtectVerdict`, `recentDeviceActivity` and `deviceRecall` (beta) — [Play Integrity overview](https://developer.android.com/google/play/integrity/overview) [P]
- **Play Integrity quota and request types:** the default is 10,000 requests per day across all installs (an increase can be requested). A standard request takes a few hundred milliseconds after a warm-up of a few seconds. A classic request takes a few seconds and suits rare, sensitive actions. Use `requestHash` (content binding), do not cache verdicts, and check `requestDetails`, `PLAY_RECOGNIZED` and `LICENSED` first — [Play Integrity overview](https://developer.android.com/google/play/integrity/overview) [P]
- **Play Integrity enforcement advice:** collect telemetry before enforcing. Enforce in tiers (Allow / Allow with limits / Deny) rather than a binary block, and use `recentDeviceActivity` to catch bots. Plan for a Play Integrity outage — [Play Integrity overview](https://developer.android.com/google/play/integrity/overview) [P]
- **OWASP MASVS:** 8 groups — STORAGE, CRYPTO, AUTH, NETWORK, PLATFORM, CODE, RESILIENCE, PRIVACY — with 24 controls in total — [OWASP MASVS](https://mas.owasp.org/MASVS/) [P]

### Inferences
- In Papo's markets, some phones lack Google Mobile Services (Huawei after 2019), where Play Integrity does not work. Rejecting a request because there is no verdict would lock out real users, so those devices should get a lower tier: rate limiting per account and device, and a lower AI quota.
- Root/jailbreak detection on the client is easy to bypass. For a language app it adds little beyond Play Integrity and App Attest checked on the server, and it can block real users on cheap phones with modified ROMs. MASVS-RESILIENCE is therefore not a priority for Papo.
- Certificate pinning: the risk is that the app breaks when a certificate rotates and there is no fast way to update it (users on old versions). Since there are no secrets in the app, plain TLS is enough. If pinning is used, pin the intermediate or public key and include a backup pin.
- flutter_secure_storage (Keystore/Keychain) for refresh tokens only. Do not store sensitive data in SharedPreferences.

### Gaps
- I did not fetch the flutter_secure_storage docs, Apple App Attest docs, or MASTG guidance specific to Flutter.
- I could not read the MASVS page's version and release date, or whether RESILIENCE is optional, from the fetched part.

## 5. Store compliance: Data safety, account deletion, target API, privacy manifest, age rating and AI, subscriptions

### Takeaway
The current hard deadline is that Android 16 (API 36) is required for new apps and updates from 31 August 2026, with an extension available to 1 November 2026. Both have passed as of today (26 November 2026), so Papo must target API 36 now. Account deletion must be available both inside the app and on a web page. Any AI chat must include in-app reporting. Apple's new age-rating questions (13+/16+/18+, including AI assistants) had to be answered by 31 January 2026, or updates are blocked.

### Cited Findings
- **Target API levels:** API 35 required for new apps and updates from 31 Aug 2025. API 36 required from 31 Aug 2026, with an extension available to 1 Nov 2026. Existing apps must target API 35 or higher by 31 Aug 2026, or they stop being shown to devices on newer Android — [Play Console Help: target API](https://support.google.com/googleplay/android-developer/answer/11926878) [P]
- **16KB page size:** posts describe a 1 Nov 2025 start for new apps and updates targeting Android 15+ — [DEV](https://dev.to/michaelchiew08/flutter-migration-guide-preparing-your-android-app-for-google-plays-16-kb-page-size-requirement-10j0) [B]. The official Android page says updates without 16KB support cannot be released from 1 Feb 2027 — [Android Developers: 16KB](https://developer.android.com/16kb-page-size) [P]. The two dates conflict; the official date takes priority, and the Play Console should be checked. Verify with `check_elf_alignment.sh` and `adb shell getconf PAGE_SIZE`.
- **Account deletion:** required for any app where users create an account. There must be a path inside the app that is easy to find (for example in account settings), plus a working web link where users can request deletion without reinstalling. All data declared in Data safety must be deleted, and third-party processors asked to delete theirs. Data kept for security, fraud or legal reasons must be disclosed. After 31 May 2024, non-compliant apps may be removed — [Play Console Help: account deletion](https://support.google.com/googleplay/android-developer/answer/13327111) [P]
- **AI-generated content on Play:** chatbot apps where AI chat is central must let users report or flag offensive content without leaving the app. The developer is responsible for AI output and must protect against prompts that manipulate the model. This has applied since early 2024 — [Play Help: AI-Generated Content](https://support.google.com/googleplay/android-developer/answer/14094294) [P]; [Android Developers blog, June 2024](https://android-developers.googleblog.com/2024/06/enabling-safe-ai-experiences.html) [P]
- **Apple age ratings:** new tiers 13+, 16+ and 18+, while 12+ and 17+ are removed. The new questions had to be answered by 31 Jan 2026 or app updates are interrupted — [Apple Developer News](https://developer.apple.com/news/?id=ks775ehf) [P]; [9to5Mac](https://9to5mac.com/2025/07/24/apple-notifies-developers-of-new-app-store-age-rating-system/) [B]. The questions include AI assistants and chatbots — [heise](https://heise.de/-10504212) [B]
- **Apple privacy manifest:** `PrivacyInfo.xcprivacy` declares tracking, tracking domains, collected data types, and required-reason APIs (UserDefaults CA92.1, file timestamps, boot time, disk space). It has been required since 1 May 2024, and common third-party SDKs must include one — [Apple docs: privacy manifest](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files) [P, the page text was fetched only partly; check reason codes on the live page]

### Inferences
- Flutter's `shared_preferences` uses UserDefaults on iOS, so reason CA92.1 needs to be declared, unless the plugin's own manifest already does it.
- Because Papo has AI chat and many learners may be under 18, the Apple age rating is likely 13+ or higher depending on the answers. Play also requires reporting plus server-side filtering and moderation of AI output.

### Gaps
- Not fetched: the Google Play Data safety form fields themselves, the Families policy and Teacher Approved if Papo targets children, Apple guideline 3.1 on subscriptions (restore purchases, clear terms), and Play's subscription policy. They need a separate check before launch.

---

## Proposed rules (title states the rule)

🟢 strong evidence (official doc/policy), 🟡 moderate evidence (vendor or community, or an inference from official docs), 🔵 tunable default.

### PRF — performance
- **PRF-xx Papo is tested on a cheap Android 10+ phone with Impeller-Vulkan and a phone that falls back to OpenGL before each release** 🟢 (Flutter docs: Impeller)
- **PRF-xx Performance is measured in profile mode on the cheapest target phone only, never in debug or on the emulator** 🟢 (Flutter best practices)
- **PRF-xx Each frame is built and drawn in 16ms or less (8ms on 120Hz screens)** 🟢
- **PRF-xx Every long list is built lazily with ListView.builder or slivers, never as a full list of children** 🟢
- **PRF-xx Animations use AnimatedOpacity and borderRadius instead of Opacity and clipping, and avoid saveLayer** 🟢
- **PRF-xx Release builds use an app bundle with --split-debug-info and --obfuscate, and each release's symbols are kept** 🟢
- **PRF-xx Every new package is measured with --analyze-size before it is accepted, against the 30–40MB budget** 🟢 (size budget 🔵)
- **PRF-xx Papo uses one animation runtime (Rive), not Rive and Lottie together** 🟡 (Rive figures from the vendor)
- **PRF-xx Every native package must support 16KB page alignment before it is added** 🟢
- **PRF-xx Heavy work (JSON parsing, audio processing) runs in an isolate, never on the UI thread** 🟡 (official doc not read in detail)
- **PRF-xx The first screen at cold start shows cached data, and SDK initialisation is deferred until after the first frame** 🔵 (needs our own measurement)

### OPS — CI/CD, releases, monitoring
- **OPS-xx No PR is merged unless analyze, format, tests and golden diffs pass in CI** 🟡 (common practice; no 2025 source cited)
- **OPS-xx Builds are split into dev/staging/prod flavors with different applicationIds, read through appFlavor** 🟢
- **OPS-xx Only non-secret settings go in --dart-define-from-file, because everything in it is readable in the binary** 🟢 (follows from the obfuscation doc)
- **OPS-xx Android CI runs on Linux, and macOS is used only for iOS release builds** 🟡 (vendor pricing)
- **OPS-xx Every Android release is rolled out in stages and stopped if crash rate nears 1.09% or ANR nears 0.47%** 🟢 (thresholds) / 🔵 (rollout percentages)
- **OPS-xx Every iOS release uses the 7-day phased release** 🟢
- **OPS-xx Shorebird is used only for Dart fixes that do not change the app's purpose, and content and assets come from the server** 🟡 (vendor FAQ)
- **OPS-xx Every release's symbols are uploaded to the crash reporter automatically from CI** 🟢
- **OPS-xx Analytics events are named object_action and never carry personal data or AI chat text** 🔵

### SEC — security and stores
- **SEC-xx No secret or AI key ships in the app; every AI call goes through the server** 🟢 (Flutter: obfuscation does not protect secrets)
- **SEC-xx Sensitive AI requests are checked with Play Integrity / App Attest on the server, enforced in tiers, with telemetry first** 🟢
- **SEC-xx A device without an integrity verdict (for example without GMS) gets a lower quota, not a block** 🟡 (inference from Google's tiered-enforcement advice)
- **SEC-xx Papo does not build root/jailbreak detection on the client and relies on server-side checks** 🟡 (inference)
- **SEC-xx Tokens are stored only in Keystore/Keychain (flutter_secure_storage), never in SharedPreferences** 🟡 (OWASP MASVS-STORAGE; plugin not checked)
- **SEC-xx No certificate pinning unless it has a backup pin and a safe way to update it** 🔵
- **SEC-xx Papo targets the newest API level Play requires (API 36 since 31 Aug 2026)** 🟢
- **SEC-xx Account deletion is available both in the app settings and on a public web page, and deletes all declared data** 🟢
- **SEC-xx Every AI chat message has an in-app report button, and AI output is filtered on the server** 🟢 (Play AI-Generated Content)
- **SEC-xx The Apple age-rating questions (including AI) and Play Data safety are updated with every new feature that collects data or adds AI** 🟢
- **SEC-xx The iOS build ships a complete PrivacyInfo.xcprivacy covering every required-reason API and SDK** 🟢

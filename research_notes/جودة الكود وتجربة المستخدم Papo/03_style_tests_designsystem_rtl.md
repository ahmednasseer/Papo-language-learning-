# Flutter code quality, testing, design system in code, RTL/l10n and audio for Papo (2025–2026)

Scope: standards a senior Flutter engineer would enforce for Papo (Arabic RTL UI, isolated LTR German, 200% text scale, reduced motion, 48dp targets). Research date: 2026-11-26. Items marked "(not fetched this session)" are well-known references that were not re-verified here. Check them before you cite them as rules.

## 1. Code style: lints, metrics, composition, rebuilds

### Takeaway
Use `very_good_analysis` (stricter, with a curated exclusion list) over `flutter_lints` (the minimal default). Turn off `public_member_api_docs` for app code. Add DCM metrics with explicit thresholds you set yourself, because DCM ships no documented defaults. The official performance guidance is binding: extract widgets, not helper functions; keep `build()` cheap; localize `setState`; pass static subtrees as `child`.

### Cited Findings
- very_good_analysis is at 11.0.0 stable (11.1.0-rc.1 in prerelease). Its page lists 39 rules that are deliberately left off, each with a reason. You can suppress a rule per line (`// ignore:`), per file (`// ignore_for_file:`) or per project (`rule: false` in analysis_options.yaml). — [pub.dev very_good_analysis](https://pub.dev/packages/very_good_analysis)
- VGA says it was "heavily inspired by pedantic". Some rules are excluded "due to conflicts, experimental status". — [VGA docs](https://pub.dev/documentation/very_good_analysis/2.4.0)
- A community rule-by-rule comparison table shows VGA enabling many rules that flutter_lints leaves off. — [RydMike gist](https://gist.github.com/rydmike/fdb53ddd933c37d20e6f3188a936cd4c)
- Practitioners commonly keep VGA but disable only the public API docs rule for app code. This is an anecdotal search snippet, not an official recommendation. — [search summary; VGA page](https://pub.dev/packages/very_good_analysis)
- Stricter community sets exist, for example the `strict` package, which calls itself a "heavily opinionated analysis_options". — [pub.dev strict](https://pub.dev/documentation/strict/latest/)
- DCM metrics:
  - Function metrics: cyclomatic complexity, Halstead volume, lines of code, maintainability index, maximum nesting level, number of parameters, number of used widgets, source lines of code, widgets nesting level.
  - Class metrics: coupling between objects, depth of inheritance tree, number of methods, weight of class, weighted methods per class, and more.
  - File metrics: number of imports, technical debt.
  - The metrics page states **no default thresholds**. DCM is a paid product with a Teams trial.
  — [dcm.dev/docs/metrics](https://dcm.dev/docs/metrics/)
- DCM thresholds as found:
  - The old open-source `dart_code_metrics` CLI defaulted to cyclomatic complexity 20 and source-lines-of-code 50. Version 4.3.3 lists `lines-of-code` 100.
  - The current DCM advanced-config guide uses cyclomatic-complexity 25 and SLOC 50 in its example config.
  - These sources conflict, so treat all of these values as examples, not defaults.
  — [dart_code_metrics 4.3.1](https://pub.dev/packages/dart_code_metrics/versions/4.3.1); [4.3.3](https://pub.dev/packages/dart_code_metrics/versions/4.3.3); [DCM advanced metrics config](https://dcm.dev/docs/guides/advanced-metrics-configuration/)
- The open-source `dart_code_metrics` package is superseded by commercial DCM. Its pub.dev versions stop at the 4.x and 5.x line. — [pub.dev dart_code_metrics](https://pub.dev/packages/dart_code_metrics/versions/4.3.3)
- Official Flutter performance best practices:
  - "prefer using a StatelessWidget rather than a function" for reusable UI pieces.
  - "Avoid repetitive and costly work in build()".
  - "localize the setState() call to the part of the subtree whose UI actually needs to change".
  - Rebuild traversal stops when "the same instance of the child widget" is re-encountered. That is the basis for `const` widgets and for passing a static `child` to AnimatedBuilder.
  — [docs.flutter.dev/perf/best-practices](https://docs.flutter.dev/perf/best-practices)
- The same page also says:
  - Don't override `operator ==` on widgets, because it is O(N²).
  - Use lazy `ListView.builder` for long lists.
  - Avoid `Opacity` in animations; prefer `AnimatedOpacity`/`FadeInImage` or semitransparent colors.
  - `saveLayer` is expensive. Use `borderRadius` instead of clipping. Avoid intrinsic layout passes in grids.
  - Frame budget is about 16 ms at 60 Hz and under 8 ms at 120 Hz. Profile on the lowest-end device.
  — [docs.flutter.dev/perf/best-practices](https://docs.flutter.dev/perf/best-practices)

### Inferences
- Recommended baseline for Papo:
  - `include: package:very_good_analysis/analysis_options.yaml`.
  - Disable `public_member_api_docs` outside `packages/papo_ui` (the shared component library).
  - Keep `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, `avoid_print` and `unawaited_futures` on.
  - Enable `strict-casts`, `strict-inference` and `strict-raw-types` under `analyzer: language:`. I believe VGA already sets these, but its pub.dev page does not say so; verify in the package's yaml.
- Suggested DCM ceilings (team-chosen, 🔵):
  - cyclomatic complexity ≤ 15 per function
  - SLOC ≤ 50 per function
  - maximum nesting ≤ 4
  - parameters ≤ 5 (named params for anything above 2)
  - widgets nesting level ≤ 8 inside one `build()`
  - file ≤ 400 lines
  These are stricter than the old open-source defaults (CC 20, SLOC 50), because a CC of 20 is already hard to unit-test exhaustively.
- Effective Dart (dart.dev/effective-dart, not fetched this session) covers naming, doc comments and design:
  - Naming: UpperCamelCase types, lowerCamelCase members, lowercase_with_underscores files.
  - Docs: `///` doc comments on public APIs, starting with a single-sentence summary.
  - Design: prefer final fields and immutability.
  Lints enforce most of this, so the code review checklist only needs the non-lintable parts: doc quality, naming that states intent, and no "why"-less workarounds.
- SOLID in Dart is not an official doc topic. In practice it means:
  - Depend on abstract repository interfaces, injected through Riverpod or bloc providers.
  - Keep widgets free of business logic (SRP).
  This is an inference; there is no primary source.
- Comments policy: require a comment only for "why" (workaround, ticket link, platform quirk) and on every public API of the shared UI package.

### Gaps
- riverpod_lint, bloc_lint and custom_lint were not researched this session (tool budget). custom_lint is the plugin host for riverpod_lint. Check whether the new analyzer plugin system (Dart 3.9+ `plugins:` in analysis_options) has replaced custom_lint. Not verified.
- I found no official cyclomatic-complexity thresholds from Google or the Dart team.

## 2. Testing: pyramid, goldens, integration, accessibility, RTL, text scale

### Takeaway
- Pyramid: many unit and bloc/notifier tests, many widget tests, and a small set of goldens (alchemist, since golden_toolkit is discontinued), plus a handful of Patrol end-to-end flows.
- Every screen gets an accessibility widget test with the four `meetsGuideline` checks, run in RTL Arabic at `TextScaler.linear(2.0)`.
- Coverage target: about 80–90% on logic layers. VGV's 100% is aspirational, and even VGV warns that coverage is not quality.

### Cited Findings
- **golden_toolkit is discontinued** on pub.dev. Its last version is 0.15.0, about two years old. pub.dev flags it as a discontinued dependency ("can end up being a liability"). — [pub.dev golden_toolkit](https://pub.dev/packages/golden_toolkit); [goldens score page](https://pub.dev/packages/goldens/score)
- **alchemist** is at 0.14.0. It was "heavily inspired by" golden_toolkit and is the common successor, though not an official handoff. It supports CI-safe goldens (text rendered as blocks) alongside platform goldens. — [pub.dev alchemist](https://pub.dev/packages/alchemist); [alchemist docs](https://pub.dev/documentation/alchemist/latest/)
- **Patrol** is at 4.12.0, published two days before this research, by LeanCode (verified publisher, active since 2022). It extends integration_test with native interactions (home button, notification shade, back) and custom finders. Platforms: Android, iOS, macOS, web. — [pub.dev patrol](https://pub.dev/packages/patrol)
- Official accessibility guideline API:
  - `androidTapTargetGuideline`: 48×48 minimum.
  - `iOSTapTargetGuideline`: 44×44 minimum.
  - `labeledTapTargetGuideline`: tap or long-press targets must be labeled.
  - `textContrastGuideline`: 3:1 for large text, 4.5:1 normal.
  - Tests use `tester.ensureSemantics()` and then `await expectLater(tester, meetsGuideline(...))`.
  — [docs.flutter.dev accessibility-testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing)
- The Flutter SDK's own text tests assert scaling with `TextScaler.linear(...)`. This is the modern API; `textScaleFactor` is deprecated. — [flutter text_test.dart](https://flutter.googlesource.com/mirrors/flutter.git/+/HEAD/packages/flutter/test/widgets/text_test.dart)
- Third-party matrix golden tools:
  - `golden_matrix` generates combinations of text scale (1.0/2.0) × RTL/LTR × theme × device and infers RTL for ar/he/fa/ur.
  - `locale_sweep` renders at 2× text scale, auto-detects RTL, and catches Arabic overflow.
  - Under Flutter's default Ahem test font, pixel diffs are not meaningful. Load real fonts for Arabic goldens.
  — [golden_matrix](https://pub.dev/documentation/golden_matrix/latest/); [locale_sweep](https://pub.dev/packages/locale_sweep)
- VGV: "our goal is to achieve 100% test coverage on all projects". It also says 100% "does not mean your code is 100% bug-free" and that it prioritizes test quality. VGV built the Very Good Coverage GitHub Action to enforce a threshold. — [VGV testing overview](https://engineering.verygood.ventures/development/testing/testing_overview.md); [VGV guide](https://www.verygood.ventures/blog/guide-to-flutter-testing); [Road to 100%](https://verygood.ventures/blog/road-to-100-test-coverage.md)
- Widgetbook Cloud offers "zero-configuration golden tests across states, devices, themes, and text scale factors" and visual PR review. — [pub.dev widgetbook](https://pub.dev/packages/widgetbook)

### Inferences
- Pyramid for Papo:
  - Unit tests: SRS scheduler, answer checker, sync queue, ARB plural selection. Aim for 95%+ on `domain/`.
  - Widget tests: every screen and component in its states (loading, empty, error, offline, success).
  - Goldens: components and key screens only. Matrix: ar-RTL × {1.0, 2.0} text scale × {light, dark}. Real fonts loaded. Run on CI with alchemist's CI mode so macOS, Linux and Windows don't diverge.
  - Patrol E2E: about 5–10 critical journeys (onboarding, first lesson, mic-permission dialog, offline lesson then reconnect sync, notification tap opening a lesson). Patrol's native dialog and notification control is what plain integration_test lacks.
- Shared test harness: a `pumpPapo(widget, {locale: ar, textScale: 2.0, disableAnimations: true})` helper. It wraps MaterialApp with the real theme, l10n delegates and `MediaQuery(data: …copyWith(textScaler: TextScaler.linear(2), disableAnimations: true))`.
- Every widget test should also run the four `meetsGuideline` checks and `expect(tester.takeException(), isNull)` to catch overflow at 2.0.
- Mocking: use mocktail (no codegen, null-safe). It is the de facto choice in VGV templates. Not fetched this session.
- Offline and sync tests:
  - Inject a fake connectivity stream and a fake clock (`fake_async`).
  - Test the outbox queue as pure Dart: idempotency keys, retry/backoff, conflict resolution.
  - Add one Patrol flow that toggles airplane mode through native automation.
- Flaky-test policy (🔵):
  - A test that fails then passes on retry is quarantined within 24 h, tagged `@Tags(['flaky'])` and excluded from the gating job, with a ticket and owner. It must be fixed or deleted within 2 weeks.
  - Never add blind `pumpAndSettle` timeouts or sleeps.
  - Gating jobs don't retry; a non-gating nightly job tracks the flake rate.
  These are inferred industry practice; no primary Flutter source.
- Coverage gate (🔵): CI fails below 80% overall and below 90% for `domain/` and `data/`. Generated l10n, `*.g.dart` and `*.freezed.dart` are excluded.

### Gaps
- mocktail's current version and status, and patrol's exact feature list (test isolation, sharding, permission dialogs on the current page) were not confirmed from primary pages.
- Alchemist's maintenance cadence (Betterment/Brainyoo forks appeared in the results) needs a check of the repo's last commit date.

## 3. Design system in code

### Takeaway
- Build one `ThemeData` with Material 3 (`ColorScheme.fromSeed` or a hand-specified scheme).
- Put Papo-specific tokens (semantic colors, spacing, radius, motion durations, German-word type styles) in `ThemeExtension`s, with `copyWith`/`lerp`.
- Keep components in a separate `papo_ui` package, catalogued in Widgetbook.
- Generate tokens from one JSON source (design canvas, then Style Dictionary or a small Dart generator) so code never hand-copies hex values.

### Cited Findings
- `ThemeExtension<T>` adds custom values to ThemeData. A subclass implements `copyWith` and `lerp`; `lerp` gives smooth theme transitions. — [api.flutter.dev ThemeExtension](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)
- Widgetbook 3.25.0 (widgetbook.io, MIT) builds widgets and screens "in isolation", mocks edge cases as use cases and catalogues the library. It uses `widgetbook_annotation` for generator-based setup. Cloud adds sharing, goldens across devices, themes and text scale, visual PRs, and Figma side-by-side review. — [pub.dev widgetbook](https://pub.dev/packages/widgetbook)

### Inferences
- Token layers:
  1. Primitives: raw palette, spacing scale 4/8/12/16/24/32, radii.
  2. Semantic tokens in ThemeExtensions: `PapoColors.correct/incorrect/streak`, `PapoSpacing`, `PapoRadius`, `PapoMotion` (durations that collapse to `Duration.zero` when `MediaQuery.disableAnimations` is set).
  3. Component themes: `FilledButtonThemeData` with `minimumSize: Size(48,48)`, `tapTargetSize: MaterialTapTargetSize.padded`.
- Lint gate: forbid `Color(0x…)`, `EdgeInsets.only(left/right)` and raw `TextStyle(fontSize:)` outside `papo_ui/tokens`. Use a custom lint or a `grep` CI check.
- Read tokens through a `context.tokens` extension (`Theme.of(context).extension<PapoColors>()!`). This is the documented registration and lookup pattern; the ThemeData API page was not fetched.
- Token sync: one `tokens.json` (W3C Design Tokens format), exported from the design source. Style Dictionary (amzn, has Flutter Dart formats) or a custom build_runner generator emits `papo_tokens.g.dart`. CI diffs the generated output. Not verified this session.
- Widgetbook addons to configure: Locale (ar, de), TextScale (1.0, 1.5, 2.0), Theme (light/dark), Device frames, and a custom "reduced motion" addon. Every component gets use cases for every state.

### Gaps
- Material 3 token docs (m3.material.io), Style Dictionary's Flutter output support, and Widgetbook addon names were not fetched due to the tool budget.

## 4. Localization and RTL (Arabic UI, German isolated)

### Takeaway
- Use gen-l10n with ARB, generated into source. The synthetic `package:flutter_gen` is deprecated.
- Arabic needs all six CLDR plural forms (zero, one, two, few, many, other). Every count string in `app_ar.arb` must supply them.
- Every German string inside Arabic UI must be wrapped as its own LTR run (a `Text` with `textDirection: TextDirection.ltr`, or Unicode isolates in interpolated strings), because the bidi algorithm puts neutral punctuation on the wrong side.

### Cited Findings
- gen-l10n setup:
  - `flutter_localizations` (sdk) plus `intl` in dependencies.
  - `flutter: generate: true` in pubspec.yaml.
  - `l10n.yaml` with `arb-dir`, `template-arb-file`, `output-localization-file`.
  - Generate with `flutter gen-l10n`.
  — [docs.flutter.dev internationalization](https://docs.flutter.dev/ui/internationalization)
- The synthetic `package:flutter_gen` is deprecated. The change landed in 3.28 pre and reached stable in 3.32. Localized messages are now generated into source. Migrate with `synthetic-package: false` and import from the source path. Support "would be removed in the following stable release". — [Breaking change: flutter-generate-i10n-source](https://docs.flutter.dev/release/breaking-changes/flutter-generate-i10n-source); [flutter-announce](https://groups.google.com/g/flutter-announce/c/ZWtR2h6QAZk)
- The current i18n page (as fetched, referencing Flutter 3.50) has two warnings:
  - `AppLocalizations.localizationsDelegates` still uses deprecated delegates that break non-English Material locales. Build the list yourself: `[AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]`.
  - Generated files trigger `deprecated_member_use`. Silence it with `header: '// ignore_for_file: deprecated_member_use'`.
  This is from a single fetch summary; verify against the live page.
  — [docs.flutter.dev internationalization](https://docs.flutter.dev/ui/internationalization)
- ARB syntax:
  - Plural: `{count, plural, =0{…} =1{…} =2{…} few{…} many{…} other{…}}`. `other` is required.
  - Select: `{gender, select, male{…} female{…} other{…}}`. Matching is case-sensitive.
  - `GlobalWidgetsLocalizations.delegate` sets the default text direction, and Material/Cupertino widgets mirror automatically.
  — [docs.flutter.dev internationalization](https://docs.flutter.dev/ui/internationalization)
- CLDR Arabic cardinal plurals: zero (0), one (1), two (2), few (n%100 = 3..10), many (n%100 = 11..99), other (100, 1.5, …). — [CLDR plural rules chart](https://www.unicode.org/cldr/charts/46/supplemental/language_plural_rules.html); [CLDR spec](https://cldr.unicode.org/index/cldr-spec/plural-rules); [CLDR ar grammar](https://www.unicode.org/cldr/charts/42/grammar/ar.html)
- W3C bidi basics:
  - Run order depends on base direction.
  - Neutrals (spaces, punctuation) between opposite-direction runs take the base direction, so a trailing "!" can land on the wrong side.
  - Digits are weak and don't break an RTL run.
  - Adjacent inserted values (a name followed by a number) merge unless isolated: "The bidi algorithm can't figure this out on its own".
  — [W3C UBA basics](https://www.w3.org/International/articles/inline-bidi-markup/uba-basics)

### Inferences
- Papo l10n rules:
  - Template ARB is `app_ar.arb`; German UI copy goes in `app_de.arb` if needed.
  - Every placeholder has `@` metadata with a description, which translators need.
  - Never build sentences by concatenation; use ARB placeholders.
  - Every Arabic number string includes all six plural forms. A unit test iterates counts 0, 1, 2, 3, 11, 100 and asserts that no form falls back to `other` wrongly.
- Gender: Egyptian Arabic second person differs for male and female ("انت شاطر/شاطرة"). Use ARB `select` on a user `gender` setting with a neutral `other`.
- German inside Arabic:
  - For standalone words or sentences, use a `GermanText` widget that forces `textDirection: TextDirection.ltr`, `locale: Locale('de')` (correct hyphenation and font fallback) and `semanticsLabel` with a de locale, so TalkBack/VoiceOver read it in a German voice where supported.
  - For interpolated strings (e.g. «اكتب كلمة "Hund" هنا!»), wrap the German in Unicode FSI/LRI…PDI (U+2068/U+2066 … U+2069), or use `intl`'s `BidiFormatter`. Not fetched this session.
- Layout: lint-ban `EdgeInsets.only(left:/right:)`, `Alignment.centerLeft`, `Positioned(left:)` and `TextAlign.left`. Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional` and `TextAlign.start`.
- Icons: directional icons (back, forward, send, arrow) must mirror in RTL. Use `Icons.adaptive.arrow_back`, or `Transform.flip` guarded by `Directionality.of(context)`. Checkmarks, play and media icons must not mirror. Follows Material bidirectionality guidance (not fetched).
- Numbers: decide whether Papo shows Western digits (0-9) or Arabic-Indic digits (٠-٩). Egyptian users read both. `intl` NumberFormat with locale `ar` vs `ar_EG` changes the digits. Pin it explicitly and test it. Not verified which digits `ar_EG` yields in current intl.
- Fonts: IBM Plex Sans Arabic, Cairo, Rubik and Noto Sans Arabic are on Google Fonts with open licenses. Pick one Arabic family with Latin glyphs designed to match, so German umlauts and ß render consistently. Bundle only 2–3 weights (400/500/700) as assets instead of runtime `google_fonts` fetching; offline-first requires this. Subset to Arabic plus Latin Extended-A (ÄÖÜäöüß). Arabic needs about 1.1–1.25× the line height of Latin to avoid clipped diacritics. Not sourced this session.

### Gaps
- `intl` BidiFormatter API status, and whether Flutter `Text` respects isolate characters in all engines (Impeller), were not verified.
- Material 3 bidirectionality/icon-mirroring page not fetched.
- Font subsetting tooling (pyftsubset) and font licenses not fetched.

## 5. Audio and speech

### Takeaway
- just_audio (0.10.6) is the right player for lesson audio: gapless, playlists, audio_session integration, experimental caching.
- audioplayers suits short SFX.
- Use `record` (7.2.0) for pronunciation capture.
- For portability, ship audio packs as AAC/M4A. Opus on iOS is limited: CAF from `record`, and AVPlayer support only from iOS 17 in MP4 per a forum answer. Use Opus only on Android, or transcode server-side.

### Cited Findings
- just_audio 0.10.6:
  - ExoPlayer on Android, AVFoundation on iOS/macOS.
  - Gapless playback on Android, iOS, macOS, Windows, Linux.
  - `LockCachingAudioSource` is "experimental". It works through a local HTTP proxy and needs cleartext localhost allowed.
  - `useLazyPreparation` for playlists.
  - Depends on audio_session. The default config is music, which ducks for navigation and pauses for calls; override with `AudioSessionConfiguration`.
  - M4A is recommended because it has an accurate seek table; MP3 seeking is approximate.
  - iOS strictly uses the file extension to pick the decoder.
  — [pub.dev just_audio](https://pub.dev/packages/just_audio)
- record 7.2.0:
  - Encoders on Android and iOS: aacLc, opus, wav, pcm16bits.
  - Opus requires Android API 29. On iOS, Opus is written in a CAF container that "may not play outside Apple platforms".
  - Streaming is aacLc and pcm16bits only, not Opus.
  - iOS needs `NSMicrophoneUsageDescription`, min iOS 12. Android min SDK 23. Call `hasPermission()` first.
  — [pub.dev record](https://pub.dev/packages/record)
- An Apple developer forum answer says Opus is supported only from iOS 17 and only in MP4. It is not listed in Apple's tech specs. This is a forum answer, not official documentation. — [Apple Developer Forums](https://developer.apple.com/forums/thread/759210)
- audioplayers publishes a feature parity table per platform. It is commonly used for lightweight simultaneous sound effects. — [audioplayers feature parity table](https://www.github.com/bluefireteam/audioplayers/blob/main/feature_parity_table.md)

### Inferences
- Audio packs:
  - Download per-unit zip packs of AAC-LC `.m4a` (mono, about 48–64 kbps for speech) into app support storage.
  - Play from local files through `AudioSource.file`, not `LockCachingAudioSource`, because the experimental proxy approach is fragile.
  - Verify a checksum per pack.
- Latency: call `setAudioSource`/`load()` ahead of time for the next item (pre-prepare). Keep a separate low-latency player (audioplayers in low-latency mode, or `soundpool`) for correct/incorrect SFX, so SFX never waits on the lesson player. No latency numbers were found.
- Recording for speech scoring:
  - Record PCM16 at 16 kHz mono, or stream PCM when the speech-to-text or scoring engine needs streaming.
  - Use AAC for uploads.
  - Avoid Opus on iOS because of the CAF portability issue.
  - Configure audio_session as `playAndRecord` with speech mode during speaking drills, and restore it afterwards.
- Reduced motion does not affect audio, but autoplay should respect a user "sound off" setting and the iOS silent switch (audio_session category `ambient` vs `playback`). Inference.

### Gaps
- No measured playback or recording latency figures for just_audio or record were found.
- Whether just_audio on iOS 17+ plays Opus-in-MP4 was not tested or documented.

---

## Proposed one-line rules (title states the rule)

Evidence: 🟢 primary or official source or strong consensus; 🟡 credible secondary source or partial evidence; 🔵 tunable default or team convention.

### COD (code style)
- COD-01 The project uses very_good_analysis with strict analyzer modes, and only `public_member_api_docs` is turned off outside the shared UI package 🟡
- COD-02 CI fails on any analyzer warning or info, with zero ignored lints except a commented `// ignore:` that gives a reason 🔵
- COD-03 Reusable UI pieces are StatelessWidget classes, never functions that return Widget 🟢
- COD-04 Every widget that can be const is constructed const 🟢 (rebuild short-circuit per Flutter perf docs; lint enforced)
- COD-05 `build()` does no I/O, parsing or allocation-heavy work, and setState is called at the smallest subtree that changes 🟢
- COD-06 Animated widgets pass their static subtree as `child` and never use Opacity or clipping during animation 🟢
- COD-07 Long lists use lazy builder constructors 🟢
- COD-08 A function stays at or below cyclomatic complexity 15, 50 source lines, nesting 4 and 5 parameters, and a file at or below 400 lines (DCM gates) 🔵
- COD-09 Widgets contain no business logic, and domain logic sits behind injected abstract interfaces 🟡
- COD-10 Comments explain why, never what, and every public API in the UI package has a `///` doc comment 🟡

### TST (tests)
- TST-01 Logic layers (domain and data) keep at least 90% line coverage and the app overall at least 80%, with generated code excluded 🔵
- TST-02 Every screen and component has widget tests for each of its states: loading, empty, error, offline and success 🟡
- TST-03 Every screen test runs in Arabic RTL at text scale 2.0 and asserts that no overflow exception occurs 🟢 (API exists; Papo a11y requirement)
- TST-04 Every screen test passes the androidTapTargetGuideline, iOSTapTargetGuideline, labeledTapTargetGuideline and textContrastGuideline checks 🟢
- TST-05 Golden tests use alchemist with real fonts loaded across the matrix ar-RTL × {1.0, 2.0} × {light, dark}, and golden_toolkit is not used 🟢 (golden_toolkit discontinued)
- TST-06 Critical user journeys run as Patrol end-to-end tests that include native permission and notification steps 🟡
- TST-07 Mocks use mocktail, and time and connectivity are faked, never real 🟡
- TST-08 The offline sync queue has pure-Dart tests for retry, idempotency and conflict resolution 🔵
- TST-09 A flaky test is quarantined within 24 hours and fixed or deleted within 2 weeks, and gating CI never auto-retries 🔵
- TST-10 Every Arabic plural string is tested at the counts 0, 1, 2, 3, 11 and 100 🟢 (CLDR categories)

### DSY (design system in code)
- DSY-01 All colors, spacing, radii, type and motion come from theme tokens, and literal hex values or raw font sizes outside the tokens package fail CI 🟡
- DSY-02 Papo-specific tokens live in ThemeExtension classes that implement copyWith and lerp 🟢
- DSY-03 The theme is Material 3, and component themes set a minimum interactive size of 48×48dp 🟢
- DSY-04 Motion tokens collapse to zero duration when the system's reduce-motion setting is on 🟡
- DSY-05 Every component lives in the papo_ui package with a Widgetbook use case for each state, locale and text scale 🟡
- DSY-06 Design tokens are generated from one JSON source shared with the design canvas, never copied by hand 🔵

### L10N (localization/RTL)
- L10N-01 All user-facing strings come from ARB files via gen-l10n generated into source, never the synthetic flutter_gen package 🟢
- L10N-02 Sentences are never built by concatenation, and every placeholder has a description 🟢
- L10N-03 Every Arabic count string provides all six plural forms: zero, one, two, few, many and other 🟢
- L10N-04 Strings addressed to the learner use ARB select on the learner's gender, with a neutral other 🟡
- L10N-05 Every German word or sentence renders in its own LTR, German-locale text run, or inside Unicode isolates when interpolated 🟢 (W3C bidi)
- L10N-06 Layout uses only directional APIs (EdgeInsetsDirectional, AlignmentDirectional, TextAlign.start), and left/right variants fail lint 🟢
- L10N-07 Directional icons mirror in RTL, and media, check and brand icons never mirror 🟡
- L10N-08 The digit style (Western or Arabic-Indic) is pinned explicitly and covered by a test 🔵
- L10N-09 The app bundles one Arabic+Latin font family in no more than three weights, subset to Arabic plus German characters, and never fetches fonts at runtime 🔵
- L10N-10 Arabic text styles use a taller line height than Latin so diacritics are never clipped at any text scale 🟡

### Audio (suggested for an AUD area if Papo adds one)
- Lesson audio uses just_audio, and short feedback sounds use a separate low-latency player 🟡
- Audio packs ship as AAC/M4A files downloaded and played locally, and Opus is never used on iOS 🟢 (record CAF caveat, M4A seek table)
- Recording uses the record package with PCM16 or AAC after checking permission, and the audio session switches to play-and-record only during speaking drills 🟡

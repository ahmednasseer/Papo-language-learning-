# Flutter app architecture, state, navigation, DI, models and errors for Papo (2025–2026)

Scope: code structure only. The DB and offline-first choices are covered elsewhere. Package stats were read from pub.dev on 2026-11-26. pub.dev gives relative publish dates only, and its "downloads" figure is the 30-day count shown on the page.

## Q1. Clean Architecture vs the official Flutter app-architecture guide; when is a domain/use-case layer worth it?

### Takeaway
The official guide is MVVM: a UI layer (Views + ViewModels) and a data layer (Repositories + Services), each strongly recommended, with a domain/use-case layer only *conditional* ("in most apps they add unnecessary overhead"). For Papo, use the official layering and add use cases only for the learning engine (scheduling, grading, mastery), where the logic is complex and shared.

### Cited Findings
- The page frames itself as "recommendations, not rules", with three strengths: Strongly recommend, Recommend, Conditional — [Flutter docs: Architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- Strongly recommended: clearly defined data and UI layers ("Separation of concerns is the most important architectural principle"), the repository pattern, MVVM (Views + ViewModels), no logic in widgets, unidirectional data flow, immutable models, DI, abstract repository classes, testing each layer separately and together, and fakes instead of mocks — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- The domain layer is Conditional: "Only needed if your application has exceeding complex logic… In most apps they add unnecessary overhead." — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- Commands for user events are Recommend: "Commands prevent rendering errors in your app, and standardize how the UI layer sends events to the data layer." — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- Separate API and domain models are Conditional: "adds verbosity, but prevents complexity in ViewModels and use-cases", intended for large apps — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- Naming by role is recommended (`HomeViewModel`, `UserRepository`, `ClientApiService`), as is `ui/core/` for shared widgets — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- Very Good Ventures (VGV) uses four layers: data (raw APIs), domain ("converts raw data into domain-specific models"), business logic (usually `flutter_bloc`) and presentation. A layer must not bypass its neighbour; for example, the UI never calls data APIs directly — [VGV blog: Very Good Flutter Architecture](https://verygood.ventures/blog/very-good-flutter-architecture)
- The official guide lists very_good_cli and the Very Good Engineering architecture docs as resources "with a similar structure", so the two approaches are compatible rather than rivals — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)

### Inferences
- "Clean Architecture" with full entities, a use case per action and mappers at every layer is heavier than either the official guide or VGV now recommends. Treat it as outdated advice for a small team.
- Papo's core value is learning correctness: SRS scheduling, answer grading, mastery and XP. That logic is complex, used by many screens, and should be pure Dart that can be tested without Flutter. This is exactly the guide's condition for a domain layer. So the domain layer is selective: `domain/` holds pure models plus a few use cases (e.g. `GradeAnswer`, `ScheduleNextReview`, `ComputeLessonOutcome`). Plain CRUD screens (settings, profile) go ViewModel → Repository directly.
- Abstract repositories plus fakes give dev/staging/offline/test implementations. That fits offline-first, and lets privacy-sensitive services (analytics, crash reporting) be swapped with no-op fakes.

### Gaps
- I found no official statement on how big an app should be before a domain layer pays off. The guide only says "exceeding complex logic".
- I did not fetch the UI-layer subpage that holds the guide's Command class code. Its shape (running/completed/error, `execute`) is described from the recommendations page only.

## Q2. Feature-first vs layer-first folders; multi-package monorepo (melos / pub workspaces)

### Takeaway
Use the hybrid layout from the official Compass app: the UI is grouped by feature, and data/domain are grouped by type. Keep one app package. Add pub workspaces only when a second app or package actually exists (e.g. an admin/content tool sharing the content models). Melos is optional on top.

### Cited Findings
- Compass app layout: "The data folder organizes code by type, because repositories and services can be used across different features and by multiple view models. The ui folder organizes the code by feature, because each feature has exactly one view and exactly one view model." — [Flutter docs: Compass case study](https://docs.flutter.dev/app-architecture/case-study)
- The tree is `lib/ui/<feature>/{view_models,widgets}`, `lib/ui/core/`, `lib/domain/models/`, `lib/data/{repositories,services,model}`, `lib/config`, `lib/routing`, `lib/utils`. There are flavor entry points (`main_development.dart`, `main_staging.dart`, `main.dart`), `test/` mirrors `lib/`, and a `testing/` subpackage holds the shared fakes, described as "a version of your app that you don't ship" — [Flutter docs: Compass case study](https://docs.flutter.dev/app-architecture/case-study)
- VGV groups code by feature (`posts/{bloc,models,view,widgets}`) and puts data/domain in separate packages. The article says this is most worthwhile for larger projects and overkill for small ones — [VGV blog](https://verygood.ventures/blog/very-good-flutter-architecture)
- Pub workspaces need Dart SDK ≥ 3.6. Melos 7 relies on them instead of `pubspec_overrides.yaml`, and Melos 8 dropped `melos.yaml` for the root `pubspec.yaml`. Members declare `resolution: workspace` — [Melos docs on pub.dev](https://pub.dev/documentation/melos/latest/)

### Inferences
- For a team of 1–4 people, a single package with strict import rules gives most of the benefit at no tooling cost. The rule: `ui` may import `domain` and `data` interfaces, `domain` imports nothing from Flutter, and `data` never imports `ui`. It can be enforced with lints (e.g. a custom_lint/DCM layer rule) or a CI grep.
- Splitting into packages pays off when (a) code is shared by two or more apps, (b) build_runner runs get slow, since a package limits codegen scope, or (c) the domain engine needs a hard "no Flutter" guarantee. A sensible first split is a pure-Dart `papo_core` (learning engine plus models), used by both the app and a content-authoring CLI.
- The split has no effect on app size. Tree shaking works across packages.

### Gaps
- I found no benchmark of build_runner time in a single package vs a workspace.

## Q3. State management: Riverpod 3 vs Bloc/Cubit vs Provider + ChangeNotifier vs signals

### Takeaway
Recommendation for Papo: Riverpod 3 with plain `Notifier`/`AsyncNotifier` classes. Use riverpod_generator only if the team is already paying the build_runner cost for freezed/json. Riverpod also covers DI (Q5). Bloc/Cubit is the strong runner-up and wins if the team already knows it or wants maximum ceremony and traceability. Provider + ChangeNotifier is the official sample's choice and is perfectly valid, but leaves more for you to build: async state, caching, disposal. Signals is too small a community to bet on.

### Cited Findings
- Riverpod 3.0 went stable on 2025-09-10. It adds automatic retry of failed providers, pausing of out-of-view providers by default, experimental offline persistence and mutations, `Ref.mounted`, generics and new testing utilities. `StateProvider`, `StateNotifierProvider` and `ChangeNotifierProvider` are now "legacy" in favour of `Notifier`. All provider failures are rethrown as `ProviderException`. The 2→3 migration involves breaking changes — [riverpod.dev: What's new in 3.0](https://riverpod.dev/docs/whats_new); [Riverpod 3.0 migration](https://riverpod.dev/docs/3.0_migration)
- Later 3.x releases added `ProviderContainer.test()` and mocking a Notifier's `build` without mocking the whole object — [flutter_riverpod changelog](https://pub.dev/packages/flutter_riverpod/versions/3.4.1/changelog)
- flutter_riverpod 3.5.0, published about 20 days earlier, verified publisher dash-overflow.net (Remi Rousselet): 2.92k likes, 140 pub points, 4.56M downloads — [pub.dev flutter_riverpod](https://pub.dev/packages/flutter_riverpod)
- flutter_bloc 9.1.2, published within the last day, publisher bloclibrary.dev (Felix Angelov): 8.09k likes, 160 pub points, 2.4M downloads — [pub.dev flutter_bloc](https://pub.dev/packages/flutter_bloc)
- signals 7.1.0, published about 6 months earlier, publisher rodydavis.com: 714 likes, 26.1k downloads — [pub.dev signals](https://pub.dev/packages/signals)
- The official guide marks ChangeNotifier/Listenable as Conditional ("ultimately the decision comes down to personal preference"). Compass "leans heavily on view models and ChangeNotifier, but it could've easily been written with streams, or with other libraries such as riverpod, flutter_bloc, and signals." — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations); [Compass case study](https://docs.flutter.dev/app-architecture/case-study)
- VGV's business logic layer is "usually flutter_bloc" — [VGV blog](https://verygood.ventures/blog/very-good-flutter-architecture)

### Inferences
| Criterion | Riverpod 3 | Bloc/Cubit | Provider + ChangeNotifier | signals |
|---|---|---|---|---|
| Testability | Very high (`ProviderContainer.test`, overrides; no widget tree needed) | Very high (`bloc_test`, explicit events and states) | High with fakes, but you hand-write async/error state | Medium (fewer test utilities) |
| Boilerplate | Low–medium (codegen optional) | Medium–high (Bloc), low (Cubit) | Low, but async/loading/error is hand-rolled | Lowest |
| Codegen | Optional (riverpod_generator) | None | None | None |
| Learning curve | Medium–high (ref, auto-dispose, families, 3.0 changes) | Medium (simple model, more files) | Lowest | Low |
| Community | Large; very high downloads | Largest likes; VGV backing | Flutter-team endorsed via samples | Small |
- Why Riverpod for Papo: (1) one tool for state, DI and async caching. `AsyncValue` gives loading/error/data on every screen, which fits offline-first sync states. (2) Overrides make fakes trivial, a strongly recommended practice in the official guide. (3) Pausing out-of-view providers and auto-dispose help low-end Android memory and CPU.
- Cost: the 2.x→3.x churn shows that the API moves. Pin major versions and use only the `Notifier` family. Avoid legacy providers and experimental persistence/mutations until they are stable.
- Bloc wins if the team values explicit event logs, for example for audit of learner events. Wrapping Riverpod notifiers with a logging `ProviderObserver` gives most of that.
- Map the official MVVM onto Riverpod: one `Notifier` acts as the ViewModel for each screen, and Commands become notifier methods that return `Future<Result>`. Use the official names (`LessonViewModel`) so the docs' guidance carries over.
- Neither Riverpod nor Bloc adds a meaningful amount to app size (pure Dart, tree-shaken). This is inference; I found no size measurement.

### Gaps
- I found no 2025–26 survey of state-management usage share (the Flutter developer survey was not fetched).
- I found no measured cold-start or app-size difference between these libraries.

## Q4. Navigation: go_router vs auto_route; deep links; typed routes

### Takeaway
Use go_router, the official recommendation published by flutter.dev. It is now "feature-complete" (bug-fix and stability mode), which is a plus for stability. Use its type-safe routes (go_router_builder) if build_runner is already in the project; otherwise use string constants in a single `routing/` file. auto_route is healthy, but it is third-party and needs codegen.

### Cited Findings
- Recommend: "Go_router is the preferred way to write 90% of Flutter applications". Use the Navigator API directly for cases it doesn't cover — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- go_router 18.1.4, published about 16 days earlier by flutter.dev, 5.8k likes, 5.78M downloads. It is "considered feature-complete"; the team focuses on bug fixes and stability, active feature development is not planned, and community contributions are welcome — [pub.dev go_router](https://pub.dev/packages/go_router)
- The package lives in flutter/packages; the original standalone repo is archived — [go_router source](https://flutter.googlesource.com/mirrors/packages/+/refs/heads/main/packages/go_router/)
- One commentary reads maintenance mode as maturity rather than neglect. This is opinion — [8th Light](https://8thlight.com/insights/flutter-navigation-is-gorouter-still-the-best-choice)
- auto_route 11.2.0, published about 2 months earlier, publisher codeness.ly, 3.42k likes, 417k downloads — [pub.dev auto_route](https://pub.dev/packages/auto_route)

### Inferences
- go_router's major versions come often (14→18 in roughly two years, per the version list), so expect small breaking upgrades. Pin it and upgrade deliberately.
- Deep links: notification taps such as "review now" must land on a route that rebuilds its state from IDs, not from in-memory objects. Pass IDs in path/query, never personal data in URLs (privacy tenet).
- RTL and Arabic have no bearing on the router choice.

### Gaps
- I did not verify go_router_builder's current version or status.

## Q5. Dependency injection: Riverpod as DI vs get_it/injectable vs constructor injection with Provider

### Takeaway
Use constructor injection everywhere: repositories take services, ViewModels take repositories. Riverpod providers are the composition root that wires them. Don't add get_it/injectable; a service locator duplicates Riverpod and hides dependencies.

### Cited Findings
- DI is Strongly recommend: it "Prevents your app from having globally accessible objects". The guide's sample uses `package:provider` — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations); [Compass case study](https://docs.flutter.dev/app-architecture/case-study)
- get_it 9.3.0, publisher flutter-it.dev, 4.73k likes, 2.59M downloads (the README still shows `^8.0.2`) — [pub.dev get_it](https://pub.dev/packages/get_it)

### Inferences
- A global locator (`GetIt.I<Foo>()`) is the "globally accessible object" the guide warns against, unless it is used only at the root.
- Keep classes framework-free (plain constructors) so they can be tested with fakes and moved into a pure-Dart `papo_core` later. Only the provider file knows about Riverpod.

### Gaps
- No primary source compares the testability of Riverpod-as-DI with get_it.

## Q6. Immutable models: freezed + json_serializable vs dart_mappable vs macros; build_runner cost

### Takeaway
Macros are cancelled for good (January 2025). Dart 3.13 made primary constructors stable, which removes much of the reason for freezed. Recommendation: use Dart 3 sealed classes and primary constructors by hand for domain models and unions. Use freezed 4 (or json_serializable alone) only for DTOs that need `copyWith`/`==`/JSON, and keep all codegen in one package. dart_mappable is a reasonable alternative but not needed.

### Cited Findings
- Macros were cancelled on 2025-01-29. Semantic introspection added large compile-time costs that slowed editing, analysis and hot reload. Dart will not ship macros "in the foreseeable future". Instead it plans bespoke data-serialization features, augmentations as a separate feature, and build_runner improvements — [Dart blog: An update on Dart macros & data serialization](https://dart.dev/go/macros)
- Dart 3.13 made primary constructors stable (they were experimental in 3.12) — [Announcing Dart 3.13](https://dart.dev/blog/announcing-dart-3-13); [Code With Andrea: primary constructors](https://codewithandrea.com/articles/dart-primary-constructors/)
- freezed 4.0.3, publisher dash-overflow.net, about 4.53k likes, about 3.07M downloads. Freezed 3.0.0 (2025-02-25) moved unions to `sealed class` and Dart `switch`/if-case; `when`/`map` are "Legacy". It supports "plain classes", where it generates only `copyWith`/`==`/`toString` and JSON goes through `@JsonSerializable`. Per the page, primary constructors mean Freezed no longer needs to generate them — [pub.dev freezed](https://pub.dev/packages/freezed)
- Official guide: immutable models are Strongly recommend. freezed or built_value is Recommend, with the warning "These code generation packages can add significant build time." — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)
- dart_mappable 4.x offers JSON plus data classes with generics and inheritance, and incremental migration from freezed. It also uses build_runner — [pub.dev dart_mappable](https://pub.dev/packages/dart_mappable)
- `fast_build_runner` (third-party) claims 1.7–6.7× faster incremental rebuilds, using benchmarks from one private app; its Rust engine is experimental. I found no official build_runner speed-up announcement — [pub.dev fast_build_runner](https://pub.dev/packages/fast_build_runner)

### Inferences
- Codegen cost for a small team: slower CI and iteration, merge conflicts in `*.g.dart`/`*.freezed.dart`, and a hard dependency on one maintainer (freezed and Riverpod share a publisher, so there is bus-factor risk).
- Runtime cost is low: generated code is plain Dart and tree-shaken. App size is not a deciding factor. This is inference.
- Suggested policy: JSON for content packs and the sync API via json_serializable (or hand-written `fromJson` for very stable schemas). Domain unions such as `AnswerOutcome` and `LessonState` are hand-written `sealed` classes. Never use legacy `when`/`map`.

### Gaps
- Whether Dart has shipped augmentations or a built-in data-class feature by late 2026 was not verified. One third-party 2026 post says the promised features are only partly delivered, and I did not use it as a source.
- I found no independent build-time benchmark of freezed vs dart_mappable.

## Q7. Error handling: Result/Either vs exceptions; logging; typed failures

### Takeaway
Use the official `Result<T>` pattern: a sealed `Ok`/`Error` class of about 30 lines that you own, returned from services and repositories and unwrapped with an exhaustive `switch` in ViewModels. Combine it with a small sealed `AppFailure` hierarchy. Avoid fpdart's full functional style, which is a large learning cost for the team for little gain. Exceptions stay inside services and are converted at that boundary.

### Cited Findings
- Official guidance: "A Result is a sealed class that can either subclass Ok or the Error class". The reason given is that Dart exceptions are unchecked, so callers forget to catch them, while a Result makes failure part of the type. It also simplifies fallback flows, such as trying the API, then the DB, without nested try/catch. Services wrap `try/on Exception` into `Result`, repositories return `Future<Result<T>>`, and ViewModels `switch` on the result — [Flutter docs: Result pattern](https://docs.flutter.dev/app-architecture/design-patterns/result)
- The page lists ready-made packages: `result_dart`, `result_type`, `multiple_result` — [Flutter docs: Result pattern](https://docs.flutter.dev/app-architecture/design-patterns/result)
- Riverpod 3 rethrows provider failures as `ProviderException` and auto-retries failed providers — [riverpod.dev: What's new](https://riverpod.dev/docs/whats_new)

### Inferences
- Typed failures matter for learner-facing copy. Map `AppFailure.offline`, `.syncConflict`, `.contentMissing`, `.storageFull` and `.unknown` to friendly Arabic messages that never blame the learner, rather than showing raw exception strings.
- Riverpod's automatic retry should be turned off or bounded for user-triggered writes such as answer submission or a purchase restore. Silent retries can double-apply. Rely on `Result` there instead.
- Logging: use a single `AppLogger` interface, with a console implementation in debug and a crash-reporter sink in release. Logs must strip personal data: no names, emails, free-text answers or voice. That follows the privacy tenet, which outranks developer comfort. Choosing logger vs talker is secondary; wrap whichever you pick behind the interface.
- Leave `Error`s (programming bugs) uncaught by `Result`. Catch them with `FlutterError.onError` and `PlatformDispatcher.instance.onError` for crash reporting.

### Gaps
- I did not fetch pub.dev stats or the current status of fpdart, logger or talker.

## Q8. What do production codebases actually do?

### Takeaway
The Flutter team's Compass sample uses MVVM, ChangeNotifier, provider for DI, Result, Command, go_router, a hybrid folder layout, a `testing/` fakes package and high coverage. VGV uses layered packages with Bloc and feature folders. Both converge on repositories, immutable state, DI, fakes and no logic in widgets. Papo should adopt that common core and swap ChangeNotifier/provider for Riverpod.

### Cited Findings
- Compass: MVVM + ChangeNotifier, DI via provider, the Command pattern, a hybrid layout, flavors and "high test coverage" — [Flutter docs: Compass case study](https://docs.flutter.dev/app-architecture/case-study)
- VGV: layered architecture, Bloc, packages for data/domain, and no layer skipping — [VGV blog](https://verygood.ventures/blog/very-good-flutter-architecture)
- The official guide points to Compass and very_good_cli as references — [Flutter docs: recommendations](https://docs.flutter.dev/app-architecture/recommendations)

### Inferences
- The industry consensus is about layers and testability, not about the state library. Choosing Riverpod over ChangeNotifier is a local decision that doesn't break alignment with the official docs, as long as the View/ViewModel/Repository/Service naming is kept.

### Gaps
- No public, well-known production Flutter codebase (e.g. a Duolingo-scale app) was examined. The Very Good Engineering architecture page returned 404.

---

## Proposed rules (areas ARC and COD; no existing ARC/COD rules found in INDEX.md)

ARC — architecture
- ARC-01: Papo code has two required layers, UI (View + ViewModel) and Data (Repository + Service), and data flows one way, from data to UI. 🟢 (official guide, Strongly recommend)
- ARC-02: Widgets hold no business logic, only layout, animation, show/hide and simple routing. 🟢
- ARC-03: A domain layer of pure-Dart use cases exists only for the learning engine (grading, scheduling, mastery, XP); CRUD screens call repositories directly. 🟡 (guide says Conditional; the scope is our call)
- ARC-04: The UI is grouped by feature and data/domain by type, following the Compass layout. 🟢
- ARC-05: Papo stays one package until a second consumer exists; then the learning engine moves to a pure-Dart `papo_core` in a pub workspace. 🔵
- ARC-06: State and DI use Riverpod 3 `Notifier`/`AsyncNotifier` only; legacy providers and experimental features are banned until they are stable. 🟡
- ARC-07: Every dependency comes in through a constructor and is wired only in provider files; no service locator, no globals. 🟢
- ARC-08: Navigation uses go_router, and deep links carry only IDs, never personal data. 🟢 for go_router / 🔵 for the ID-only part (privacy tenet)
- ARC-09: Every repository has an abstract interface and a fake in `testing/`, and tests use fakes rather than mocks. 🟢

COD — code
- COD-01: All models and state are immutable; a change creates a new instance. 🟢
- COD-02: Domain unions are hand-written Dart 3 `sealed` classes read with exhaustive `switch`; legacy freezed `when`/`map` is not used. 🟡
- COD-03: Code generation (freezed/json_serializable/riverpod_generator) is used only where it removes real boilerplate (DTOs and JSON), and generated files are never hand-edited. 🔵
- COD-04: Services and repositories return `Result<T>` (sealed Ok/Error) and never throw across a layer boundary. 🟢 (official Result pattern)
- COD-05: Failures are a sealed `AppFailure` type, and each case maps to a kind, non-blaming Arabic message. 🔵
- COD-06: Automatic retry is off for user-triggered writes such as answer submission or purchases, so nothing applies twice. 🔵
- COD-07: All logging goes through one `AppLogger`, which strips personal data and learner free-text before any sink. 🔵 (privacy tenet)
- COD-08: Every ViewModel, Repository and Service has unit tests, and every View has widget tests covering routing and DI. 🟢
- COD-09: Class names state their role (`LessonViewModel`, `ProgressRepository`, `ContentApiService`). 🟢
- COD-10: Major versions of Riverpod, go_router and freezed are pinned and upgraded on purpose, with a migration note. 🔵

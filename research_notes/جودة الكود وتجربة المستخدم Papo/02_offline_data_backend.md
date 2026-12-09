# Offline-first local database, event-log sync and backend for Papo (Flutter, Egypt/Gulf first), as of Nov 2026

Context already decided (not re-researched): learning runs fully offline on-device; sync is an append-only event log (no CRDTs); the server is authoritative for streak, XP and subscription; AI features go through a server proxy. Budget: app 30–40 MB, cold start ≤2 s on low-end Android.

## 1. Which on-device database? (drift vs isar vs sqflite vs ObjectBox vs Realm vs sembast/hive_ce)

### Takeaway
Use **drift** (SQLite ORM). It is MIT-licensed, actively released (2.35.x in late 2026), runs on every Flutter platform including web, and has built-in migrations, compile-time-checked SQL and reactive query streams. Avoid Realm (end of life September 2025) and original Isar/Hive (unmaintained). ObjectBox is fast and maintained, but it adds native size, its core is not open source, it has no web target, and its migration story is weaker.

### Cited Findings
- **drift**: latest 2.35.4 (published ~17 days before fetch), verified publisher simonbinder.eu, 2.5k likes, 160 pub points, ~2.1M downloads. Platforms: Android, iOS, Linux, macOS, Web, Windows. MIT. Built-in schema migrations. Any SQL query can become an auto-updating stream, including multi-table queries. — [pub.dev/packages/drift](https://pub.dev/packages/drift)
- Drift and sqflite are MIT on top of public-domain SQLite. Floor and Drift are ORMs on SQLite. — [greenrobot/ObjectBox Flutter DB matrix, Feb 2025](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm) (vendor-published by ObjectBox's company, so read with bias)
- **Isar / Hive**: the same matrix says of Isar and Hive that "both libs are not maintained anymore". — [greenrobot matrix 2025](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm)
- Isar GitHub README warns "ISAR V4 IS NOT READY FOR PRODUCTION USE" and tells users to stay on v3. The repo showed 173 open issues and 12 open PRs, with no releases listed. — [github.com/isar/isar](https://github.com/isar/isar)
- A third-party adapter README says the original `isar` 3.1.0 "is abandoned and predates Dart 3; it no longer builds with current SDKs and analyzers" and points to **isar_community** as the maintained fork with the same API. — [flutter_db_inspector_isar on pub.dev](https://pub.dev/packages/flutter_db_inspector_isar)
- **isar_community** is published by verified publisher isar-community.dev (3.3.x). Its changelog has a Rust toolchain update, a libmdbx update and a breaking rename to `isar_community`. — [pub.dev/packages/isar_community](https://pub.dev/packages/isar_community), [changelog](https://pub.dev/packages/isar_community/changelog). Other forks (`isar_plus`, `isar_db`) are less established. `isar_plus` v4 is itself not production-ready. — [isar_plus](https://pub.dev/packages/isar_plus), [isar_db](https://pub.dev/packages/isar_db)
- **Realm**: MongoDB deprecated the Atlas Device SDKs and Device Sync in Sept 2024, with end of life on **30 Sept 2025**. The on-device DB continues only as a community open-source project. — [MongoDB deprecation doc](https://www.mongodb.com/docs/atlas/device-sdks/deprecation.md). realm_common docs point to v20 or a "community branch" for a sync-free realm-dart. — [pub.dev realm_common](https://pub.dev/documentation/realm_common/latest/index.html). The matrix lists Realm as "Deprecated, End of life in Sep 2025". — [greenrobot matrix](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm)
- **ObjectBox** size: Play download grows ~2.3 MB if a native lib is packed for every ABI, ~0.6 MB with ABI splits/AAB, and the raw APK/AAB grows ~6.1 MB (minSdk 23). Supported platforms are Android, iOS, Linux, Windows and macOS, with no web listed. Renaming a class or property without a UID drops and re-adds it, so migrations need UID annotations. — [ObjectBox FAQ](https://docs.objectbox.io/faq)
- ObjectBox **bindings** are Apache-2.0. The matrix lists only the bindings as open source, which implies the core is not, and it lists built-in sync as a feature. — [greenrobot matrix](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm)
- **Sembast**: BSD-3-Clause document NoSQL, by the sqflite author. — [greenrobot matrix](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm)
- **Performance**: PowerSync's independent-ish benchmark (May 2023, OnePlus Nord N10 Android 11, iPhone 7, Linux) found "with some exceptions, all the evaluated databases give similar performance". Transactions and batching matter more than the DB choice, and SQLite WAL mode helps many small writes. ObjectBox was noticeably worse on an indexed "between" query. Caveats: the tests are derived from SQLite's benchmarks, the author works on sqlite_async, and sqflite was tested via sqflite_ffi. — [PowerSync blog](https://powersync.com/blog/flutter-database-comparison-sqlite-async-sqflite-objectbox-isar), raw data at [journeyapps/flutter-database-benchmarks](https://github.com/journeyapps/flutter-database-benchmarks/tree/main)
- ObjectBox's own benchmarks claim ObjectBox and Hive beat sqflite on all CRUD operations, up to 70× on create/update. Drift was not benchmarked ("likely similar to sqflite"). — [ObjectBox/dev.to](https://dev.to/objectbox/flutter-databases-sqlite-sqflite-moor-hive-objectbox-4m5m) (vendor claim, older)

### Inferences
- For Papo's workload (a few hundred lesson items, an SRS queue, an append-only event table with maybe tens of thousands of rows), any of these DBs is fast enough. Per PowerSync's conclusion, batching writes in one transaction and enabling WAL matter more than the engine. Vendor speed claims should not decide the choice.
- drift wins on what does matter for a small team: SQL with type-safe codegen, first-class versioned migrations with schema-dump tests, reactive streams for the UI (streak and queue counters), MIT license, web support for a future web/PWA, and a single, actively releasing maintainer with a long track record. The bus factor is one maintainer, but the SQLite engine underneath is public domain and universal, so the exit cost is low.
- Size: drift bundles SQLite natively through `sqlite3_flutter_libs`, adding roughly 1–2 MB per ABI. This is not sourced here; measure it in the first build. That fits a 30–40 MB budget when shipping an AAB, so Play serves one ABI per device.
- An append-only event log, the outbox and server reconciliation are naturally relational (ordered table, unique index on event_id, `WHERE synced=0`). A SQL DB fits better than a key-value or object store.
- isar_community is acceptable only for a project already on Isar. Starting a new app on a fork of an abandoned codebase adds risk for no benefit. hive_ce was not covered by any source I fetched (see Gaps).
- Cold start: open the DB lazily or on a background isolate (drift supports `NativeDatabase.createInBackground`). Do not run migrations on the first frame's critical path if they are long. This is an engineering inference; verify it against the 2 s budget on a low-end device.

### Gaps
- No 2025–2026 independent benchmark on a low-end Android (e.g. 2–3 GB RAM, Helio/Unisoc) was found. The best data is PowerSync 2023 on a mid-range OnePlus Nord N10.
- Exact APK size added by drift + sqlite3_flutter_libs was not found in sources. Measure with `flutter build appbundle --analyze-size`.
- hive_ce maintenance status and license were not verified (not in the fetched sources).
- Exact last-commit date of github.com/isar/isar was not visible on the fetched page. The "abandoned" claim rests on third-party statements plus the README warning.

## 2. Patterns for append-only event-log sync from mobile (outbox, idempotency, ordering, retries, background, clock skew, reconciliation)

### Takeaway
Use a local **outbox table**. Each learning event (answer, lesson complete, review) is written in the same transaction as the local state change, with a client-generated UUID as its idempotency key and a per-device monotonic sequence number. Upload in ordered batches, retry with backoff, and mark events synced only after the server acks. The server deduplicates on event_id, recomputes streak and XP from events in the user's timezone using server-received time as a sanity bound, and returns the authoritative totals that the client overwrites locally. Background sync is opportunistic: reliable enough on Android with WorkManager, never guaranteed on iOS. Always also sync on app open and resume, and after a lesson ends.

### Cited Findings
- PowerSync's write path is the same pattern as a reference: writes go to local SQLite and also into an **ordered upload queue**. The SDK calls your `uploadData()`. Only after your backend responds successfully do you call `complete()` to remove them. On a retryable error the function throws, and **later writes wait behind the failed one** (strict ordering). Uploads wait while offline. If the server rejects or changes a write, the synced server result replaces the local change. — [PowerSync docs: writing client changes](https://docs.powersync.com/installation/app-backend-setup/writing-client-changes)
- The backend write endpoint must apply writes to the source DB before responding and is responsible for authentication and authorization. — [PowerSync docs](https://docs.powersync.com/installation/app-backend-setup/writing-client-changes)
- **workmanager** (Flutter): 0.10.10, verified publisher fluttercommunity.dev, published ~2 months before fetch. It uses BGTaskScheduler on iOS. On macOS, tasks run only while the app is running or backgrounded. — [pub.dev/packages/workmanager](https://pub.dev/packages/workmanager)
- iOS BGTaskScheduler: the fetched Apple page returned no body text. The summary below comes from general knowledge and is **not verified from the page**: the system decides when tasks run, with no guarantee. `earliestBeginDate` is only a lower bound. BGAppRefreshTask gets a short runtime. BGProcessingTask can run longer, with network or power conditions. — [Apple BGTaskScheduler](https://developer.apple.com/documentation/backgroundtasks/bgtaskscheduler) (flagged as unverified)

### Inferences (design synthesis, standard practice, not individually sourced)
- **Outbox schema (drift):** `events(id TEXT PK /*UUIDv7*/, device_id, seq INTEGER /*per-device monotonic*/, type, payload JSON, schema_v INTEGER, client_ts_utc, client_tz TEXT /*IANA, e.g. Africa/Cairo*/, client_monotonic_ms, status /*pending|sent|acked|rejected*/, attempts, last_error)`. Write the event and the local projection (e.g. lesson progress) in **one transaction** so they cannot diverge.
- **Idempotency:** the server table has `UNIQUE(user_id, event_id)` and inserts with `ON CONFLICT DO NOTHING`. Retries and duplicate uploads are then harmless, so at-least-once delivery becomes effectively exactly-once.
- **Ordering:** order by (device_id, seq). The server stores `last_seq` per device and can detect gaps. Across devices, order by server receive time. With append-only events and server-computed aggregates, cross-device order rarely matters, which is the main reason CRDTs are unnecessary here.
- **Batching:** upload 50–200 events per request, ack per batch with the list of accepted, duplicate and rejected IDs. Rejected events (e.g. bad schema) go to a dead-letter status. They must not block the queue forever, unlike PowerSync's strict head-of-line blocking.
- **Retries:** exponential backoff with jitter (e.g. 2 s, 4 s, 8 s… capped at ~15 min). Reset on connectivity change, app resume or lesson end. Use WorkManager's `NetworkType.connected` constraint for the periodic Android job (Android's periodic minimum is 15 min, a known platform rule not covered by the fetched page).
- **Clock skew:** never trust the client clock for streak or anti-cheat. Send `client_ts_utc`, `client_tz` and a monotonic elapsed counter. The server records `received_at`. For a streak day, accept the client local date only if it falls within a bound, e.g. `received_at - client_ts ≤ 72 h` and not in the future beyond +10 min. Otherwise clamp to received_at. Offline learners in Egypt with poor connectivity need a generous window, so grace-window length is a tunable.
- **Reconciliation:** the server recomputes XP as the sum of event XP by rules the server owns, and the streak from distinct local dates. It returns `{xp, streak, freeze_count, entitlement}` plus a `server_version`. The client shows optimistic local values marked as pending until the ack, then overwrites them with server values. Duolingo-style "your streak was saved" messages should come from the server's answer.
- **Background sync:** treat it as best-effort. Foreground triggers (app open, resume, lesson complete, a manual "sync now" in settings) are the primary path, especially on iOS. Aggressive OEM battery savers (Xiaomi, Oppo, Transsion, common in Egypt) can kill WorkManager jobs. This is widely reported but not sourced here.

### Gaps
- No law-firm-quality or primary engineering source was fetched for a canonical "mobile outbox" write-up. The pattern above is synthesized from PowerSync's documented queue plus standard practice.
- iOS background limits were not verified from Apple's page text (the page rendered empty).
- No data was found on WorkManager reliability on Egyptian-market OEM devices.

## 3. Existing sync solutions (PowerSync, ElectricSQL, Supabase Realtime, Firebase offline persistence): fit for an append-only log?

### Takeaway
None is needed for the upload direction. An append-only event log is the simplest sync problem: one HTTP batch endpoint plus an outbox covers it. PowerSync is the best-fitting off-the-shelf option if Papo later needs server-to-device sync of many rows (e.g. multi-device SRS state). It has a Flutter SDK on SQLite, an ordered upload queue, a Postgres/Supabase source and an open-source self-host edition. But it adds a second vendor and its own SQLite layer that would replace drift for synced tables. Firebase's Firestore offline cache is not a real offline-first DB for a learning app. Realm Device Sync is dead.

### Cited Findings
- PowerSync Cloud plans: **Free** $0 (2 GB synced/month, 500 MB hosted, 50 peak concurrent clients, deactivated after 1 week of inactivity). **Pro** from $49/month (30 GB synced, 10 GB hosted, 1,000 concurrent clients; overage $1/GB and $30 per 1,000 clients). **Team** from $599/month. A **self-hosted Open Edition** is free and open source. Sources supported: Postgres, MongoDB, MySQL, SQL Server. It reads a CDC stream from the DB. — [powersync.com/pricing](https://www.powersync.com/pricing)
- PowerSync writes go through your own backend via `uploadData()`, and Supabase's PostgREST can serve as the write endpoint. — [PowerSync docs](https://docs.powersync.com/installation/app-backend-setup/writing-client-changes)
- Realm Atlas Device Sync reached end of life on 30 Sept 2025. — [MongoDB](https://www.mongodb.com/docs/atlas/device-sdks/deprecation.md)
- ObjectBox advertises built-in data sync (a commercial product). — [greenrobot matrix](https://greenrobot.org/wordpress/wp-content/uploads/2025_02_13flutter_databases_comparison_matrix.htm)

### Inferences
- The download direction for Papo is small: content packs (versioned files from storage/CDN) plus a few server-authoritative values (streak, XP, entitlement) returned in the sync response. Neither needs a CDC sync engine.
- ElectricSQL and Supabase Realtime are read-path, Postgres-to-client streams. Realtime is an online push channel, not an offline store. Neither solves the upload outbox. (Not fetched this round, see Gaps.)
- Firestore offline persistence caches documents but gives no relational queries, no explicit outbox control, and per-document write pricing. Each answer as a document scales cost with engagement. Its region set does include Dammam and Doha, though (see section 4).
- Recommendation: build the custom outbox (≈200–400 lines of Dart plus one endpoint). Revisit PowerSync only if multi-device bidirectional state becomes a requirement.

### Gaps
- ElectricSQL's current (2025–2026) status, Flutter support and pricing were not fetched.
- Supabase Realtime limits and pricing were not fetched.
- Firebase Firestore per-operation pricing in me-central2 was not fetched.

## 4. Backend: Supabase vs Firebase vs custom (Serverpod / Dart Frog / Node): auth, RLS, functions, storage, pricing, regions, data law, lock-in, self-hosting

### Takeaway
**Supabase Pro in Frankfurt (eu-central-1)** is the best default for a small team. You get Postgres (SQL plus RLS, a natural fit for an event table and server-side streak/XP functions), Auth with 100k MAU included on Pro, Storage for audio packs, Edge Functions as the AI proxy, $25/month base, and an open-source self-host path that removes lock-in. Its gap is that it has **no Middle East region**. Firebase/GCP has Dammam (me-central2) and Doha (me-central1), so it is the option if Saudi in-Kingdom storage becomes mandatory. Saudi SDAIA published draft amendments in Oct 2026 proposing in-Kingdom storage. Egypt's law requires a licence for cross-border transfer, with a compliance deadline around Nov 2026. Serverpod (Dart full-stack) is viable, but more for the team to operate.

### Cited Findings
**Supabase**
- Regions: there is **no Middle East region**. The closest options are Frankfurt `eu-central-1`, Zurich, Paris, Stockholm and Mumbai `ap-south-1`. A project's region cannot be changed after creation; moving means migrating to a new project. — [Supabase regions docs](https://supabase.com/docs/guides/platform/regions)
- Pricing: **Free** $0 (50,000 MAU, 500 MB DB, 1 GB storage, 5 GB egress, 500k Edge Function invocations; paused after 1 week inactive; max 2 projects). **Pro** from $25/month (100,000 MAU included then $0.00325/MAU; 8 GB disk then $0.125/GB; 100 GB storage then $0.0213/GB; 250 GB egress then $0.09/GB; 2M function invocations then $2 per million). — [supabase.com/pricing](https://supabase.com/pricing)
- Supabase has written about regional network blocks (relevant to MENA ISP filtering). — [Supabase blog](https://supabase.com/blog/navigating-regional-network-blocks) (not read in full)

**Firebase / Google Cloud**
- Firestore regions include **me-central1 (Doha), me-central2 (Dammam), me-west1 (Tel Aviv)**. These are regional only, with a 99.99% SLA and no multi-region option. The location cannot be changed after provisioning. — [Firestore locations](https://firebase.google.com/docs/firestore/locations)
- Auth: Tier-1 methods (email, phone, social, anonymous) are free up to ~49,999–50,000 MAU, then **$0.0055/MAU** for 50k–99,999, stepping down to $0.0025 at 10M+. SMS is billed per message by region (first 10/day free). Phone/MFA requires the Identity Platform upgrade. — [Google Identity Platform pricing](https://cloud.google.com/identity-platform/pricing), [Logto summary 2026](https://blog.logto.io/firebase-authentication-pricing) (third-party)

**Custom: Serverpod**
- Serverpod 4.1: an open-source, full-stack Dart framework. Type-safe ORM on Postgres/SQLite with versioned migrations, a generated client-side DB, built-in auth (Google, Apple, email, passkeys, anonymous…), file storage to S3/GCS/DB, WebSocket streams, persistent scheduled tasks, and Redis caching. Deploy to Serverpod Cloud or self-host (Docker/Terraform), with "no vendor lock-in". The license was not stated on the fetched page. — [docs.serverpod.dev](https://docs.serverpod.dev/)

**Data law**
- **Saudi PDPL**: in force and enforceable since Sept 2024. — [Clyde & Co 2024](https://www.clydeco.com/en/insights/2024/09/saudi-arabia-s-personal-data-protection-law-become). SDAIA issued amended Data Transfer Regulations (Aug/Sept 2024; sources differ on the date) plus the first Standard Contractual Clauses. Transfers abroad are allowed under conditions and safeguards, with limited exceptions such as performing a contract with the data subject. — [Baker McKenzie](https://insightplus.bakermckenzie.com/bm/data-technology/saudi-arabia-updates-data-transfer-regulations-and-introduces-the-first-set-of-standard-contractual-clauses), [King & Spalding](https://www.kslaw.com/news-and-insights/international-personal-data-transfers-under-saudi-arabias-data-protection-law), [DLA Piper](https://www.dlapiper.com/en-th/insights/publications/2024/02/saudi-arabias-new-personal-data-protection-law-in-force), [Mayer Brown](https://www.mayerbrown.com/en/insights/publications/2024/10/updates-to-saudi-arabias-personal-data-protection-regulations-sccs-guidelines-and-more)
- The PDPL applies to processing of data on people residing in KSA even when the processor is abroad. — [King & Spalding](https://www.kslaw.com/news-and-insights/international-personal-data-transfers-under-saudi-arabias-data-protection-law)
- **Oct 2026: SDAIA published draft amendments** to the PDPL implementing regulations that would **require controllers to store personal data within the Kingdom**, while still permitting transfers abroad. This is a consultation draft, not law. — [Clyde & Co, Oct 2026](https://www.clydeco.com/es/insights/2026/10/sdaia-publishes-draft-amendments-to-the-pdpl)
- **Egypt Law 151/2020**: the Executive Regulations were issued **1 Nov 2025** (CMS cites Ministerial Decision 816/2025; Kennedys says Prime Ministerial Decree). There is a **one-year compliance window**, putting the deadline around Nov 2026. Cross-border transfer requires a protection level no lower than Egypt's and a **licence/permit from the Data Protection Center**, with supplementary licences for transfers. Contract-necessity is mentioned as a ground. Breaches must be notified within 72 h. Further PDPC guidance on transfers is expected. — [CMS](https://cms.law/en/are/legal-updates/egypt-s-pdpl-executive-regulations-issued-one-year-compliance-countdown-begins), [Kennedys 2026](https://www.kennedyslaw.com/en/thought-leadership/article/2026/egypt-s-personal-data-protection-law-the-compliance-countdown-has-begun), [Clyde & Co Jan 2026](https://www.clydeco.com/en/insights/2026/01/egypt-regulatory-update-on-data-privacy), [Baker McKenzie 2020](https://insightplus.bakermckenzie.com/bm/data-technology/egypt-and-united-arab-emirates-egypt-issues-new-data-protection-law)

### Inferences
- **Cost at 10k MAU**: Supabase Free technically covers 50k MAU, but it pauses after inactivity and has a 500 MB DB, so it is unsuitable for production. Pro at ~$25/month plus compute add-ons covers it. Firebase Auth is free at 10k, and Firestore cost depends on reads and writes.
- **Cost at 100k MAU**: Supabase Pro includes 100k MAU, so auth costs ~$0 extra. Total is roughly $25 base plus a larger compute add-on plus storage/egress for audio. Egress is the risk: 100k users × 50 MB of audio = 5 TB ≈ $430 at $0.09/GB. Serve audio packs from a CDN or R2-style zero-egress storage, or cache aggressively on device. Firebase Auth at 100k MAU ≈ (100k − 50k) × $0.0055 ≈ **$275/month** for auth alone, plus Firestore operations. These figures are arithmetic on the cited rates; verify them.
- **Residency**: Egyptian users' data in Frankfurt would need an Egyptian transfer licence (Germany/EU likely qualifies as "adequate protection", but the licence is still required). Saudi users' data in Frankfurt is allowed today under the PDPL transfer rules with safeguards (SCCs), but the Oct 2026 draft could force in-Kingdom storage. A design hedge: keep personal data minimal (pseudonymous user ID, events, no names), and keep the backend portable (plain Postgres plus SQL migrations), so a KSA-hosted Postgres (self-hosted Supabase, or GCP Dammam) can be stood up for Saudi users if required. Supabase's open-source self-host plus Postgres makes that migration feasible. Firebase lock-in makes it hard to leave GCP, but GCP already has Dammam.
- **RLS**: with clients writing through Supabase, enable RLS on every table. Better: let the client insert only into `events` (RLS `user_id = auth.uid()`, insert-only), and compute XP and streak in `SECURITY DEFINER` Postgres functions or Edge Functions, so the client can never write xp or streak directly. That matches "server authoritative". (General Supabase knowledge, not fetched this round.)
- **AI proxy**: Supabase Edge Functions (Deno) can hold the LLM key and enforce per-user quotas. 2M invocations are included on Pro.
- **Subscriptions**: store-receipt validation (Google Play / App Store server notifications), possibly via RevenueCat, should write entitlements server-side. Not researched here.
- **Serverpod**: an all-Dart stack is attractive for a Flutter team and has no lock-in, but the team must run Postgres, backups, auth emails and scaling. For a 1–3 person team, managed Supabase saves operations time. Dart Frog and Node were not researched.

### Gaps
- Supabase's ISP and network reachability in Egypt and KSA, and latency from Cairo/Riyadh to Frankfurt versus Mumbai, were not measured.
- Supabase compute add-on prices, which are needed for a full 100k MAU estimate, were not fetched.
- Firestore and Cloud Functions pricing for me-central2 was not fetched.
- Whether Supabase Storage can sit behind a third-party CDN with zero egress was not researched.
- Dart Frog maintenance status and the Serverpod license were not verified.
- No UAE/Bahrain residency rules were researched. The Gulf scope here is KSA only.

## 5. Server-side schema migrations and API versioning with old app versions still installed

### Takeaway
Version the **event schema** (`schema_v` on each event) and the **sync API** (`/v1/events`), not the database. The server must accept every event version a supported app can emit. Use expand-then-contract (additive) Postgres migrations, plus a server-enforced minimum app version with a forced-update screen as the last resort. Migrations in drift (client) and Supabase/Serverpod (server) are both versioned, tested files.

### Cited Findings
- drift has built-in schema migrations. — [pub.dev/packages/drift](https://pub.dev/packages/drift)
- Serverpod ships schema changes as versioned migrations. — [Serverpod docs](https://docs.serverpod.dev/)
- A Supabase project region is immutable, so moving means migrating to a new project. Firestore location is also immutable. — [Supabase regions](https://supabase.com/docs/guides/platform/regions), [Firestore locations](https://firebase.google.com/docs/firestore/locations)
- PowerSync Team tier offers "version locking", showing that sync vendors treat client/server version skew as a real concern. — [PowerSync pricing](https://www.powersync.com/pricing)

### Inferences
- **Server DB**: make only additive changes while old clients exist. Add nullable columns, then backfill, then switch readers, and drop old columns only after the minimum supported version passes. Keep migrations in git (`supabase/migrations/*.sql`) and run them in CI against a staging project.
- **Events**: never change the meaning of an existing event type or version. Add `lesson_completed` v2 alongside v1, and the server upcasts v1 to v2 on ingest. Unknown future versions are stored raw and processed later, not rejected, so a newer client against an older server still works.
- **API**: put the version in the path (`/v1/sync`), send an `X-App-Version` header, and have the server return `min_supported_version` in the sync response. Below it, show a blocking update screen. Below a "soft" version, show a dismissible nudge. Keep at least N−2 releases supported, because Egyptian users update slowly on low-storage phones (inference, not sourced).
- **Client DB**: drift `schemaVersion` with step-by-step migrations and generated schema-snapshot tests. Never let a migration delete the unsynced outbox. Flush or carry pending events across migrations.
- **Content packs**: use separate versioning (`pack_id@version` plus hash), downloaded from storage. The app keeps working with the old pack until a new one is fully downloaded and verified, which is atomic swap per offline-first practice.

### Gaps
- No primary source was fetched on mobile API deprecation policy (e.g. Google/Stripe API versioning guides). The items above are standard practice.

---

## Proposed one-line rules (title states the rule)

These are draft rules for `papo-brain/rules/`. Evidence: 🟢 strong/primary-sourced, 🟡 moderate/partly sourced or engineering consensus, 🔵 tunable default.

### DAT (data / sync)
- **DAT-01 Learning data lives in drift (SQLite) on the device; isar, hive and Realm are not used** 🟢 (drift active and MIT with web, migrations and streams; Isar/Hive unmaintained; Realm EOL Sept 2025)
- **DAT-02 Every learning action is written as an event to an outbox table in the same transaction as the local state change** 🟡
- **DAT-03 Every event carries a client-generated UUID, and the server ignores duplicates of the same ID** 🟡
- **DAT-04 Events are sent in order of a per-device sequence number, and an event leaves the outbox only after server acknowledgement** 🟢 (same model as the PowerSync ordered upload queue)
- **DAT-05 A rejected event moves to a dead-letter status and does not block the rest of the queue** 🟡
- **DAT-06 Failed sends retry with exponential backoff plus jitter, capped at 15 minutes, and restart immediately when the network returns or the app opens** 🔵
- **DAT-07 Sync runs on app open, on resume and at the end of every lesson; background sync is a bonus, not a guarantee** 🟡 (iOS BGTaskScheduler gives no guarantee; the Android OEM battery issue is unsourced)
- **DAT-08 The device clock is never trusted for streak; an event's day is accepted only within a time window around its server arrival time** 🔵 (window 72 h is tunable)
- **DAT-09 Streak, XP and subscription shown on the device are overwritten by the server's values after every sync, and are marked pending until then** 🟢 (follows the already-decided server-authority rule; mechanism is PowerSync-style "server result replaces local")
- **DAT-10 Writes are grouped into a single transaction and the database runs in WAL mode** 🟢 (PowerSync benchmark: batching matters more than the engine)
- **DAT-11 The database opens and migrates outside the first frame's path, so cold start stays under 2 seconds** 🔵
- **DAT-12 A database migration never deletes events not yet synced** 🟡
- **DAT-13 No third-party sync engine (PowerSync/Firebase/Realm) is used while sync is only an append-only event log** 🟡

### BAK (backend)
- **BAK-01 The default backend is Supabase Pro (Postgres, Auth, Storage, Edge Functions) in Frankfurt until a law requires storage in the region** 🟡 (pricing and regions sourced; choice is a judgment)
- **BAK-02 The backend stays portable: plain SQL migrations, no feature that prevents moving to self-hosted Postgres** 🟡
- **BAK-03 The client can only insert into the events table; XP, streak and entitlement are computed only in server functions** 🟡
- **BAK-04 Every table has row-level security enabled, scoped to the user's ID** 🟡
- **BAK-05 Every AI call goes through a server function that holds the key and enforces a per-user quota** 🟢 (already decided; Edge Functions included on Pro)
- **BAK-06 Audio packs are served from a CDN or cached storage and downloaded once, never streamed on every play** 🟡 (egress $0.09/GB on Supabase Pro)
- **BAK-07 The app stores the minimum personal data (pseudonymous ID, no name, no phone unless required)** 🟢 (Egypt licence requirement and Saudi PDPL transfer rules)
- **BAK-08 Before launch in Egypt, a cross-border transfer licence is obtained from the Data Protection Center if data is stored outside Egypt** 🟢 (Law 151/2020 plus Executive Regulations Nov 2025)
- **BAK-09 The final status of the Saudi in-Kingdom storage draft is checked before launch in Saudi Arabia, and there is a ready plan to move Saudi data to a Dammam region** 🟡 (Oct 2026 draft, not final)
- **BAK-10 Database changes are additive only while an older app version is still supported** 🟡
- **BAK-11 Every event carries its schema version, and the server accepts every version a supported app can send** 🟡
- **BAK-12 The sync response carries a minimum supported app version, and below it the app shows a forced-update screen** 🟡
- **BAK-13 Content packs are versioned with a hash and swapped atomically after a full, verified download** 🟡

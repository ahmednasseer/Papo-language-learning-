# Papo يتبني صح من أول سطر كود

الخلاصة: Papo محتاج قبل كود v1 **135 قاعدة مقترحة برقم جديد**: **77 جديدة تمامًا** و**58 بتكمّل أو بتغيّر قاعدة موجودة**، وفوقهم **13 قاعدة موجودة فعلًا** في الـ 181 ومكفّية. القواعد دي بتتلخص في 4 حاجات. **أولًا:** كود بطبقتين على طريقة دليل Flutter الرسمي (MVVM + Repository + `Result`)، وRiverpod 3، وgo_router، وdrift على الموبايل، وoutbox لسجل الأحداث، وSupabase كباك إند قابل للنقل. **ثانيًا:** بوابات جودة بيطبّقها الـ CI بدل ما نعتمد على حسن النية: very_good_analysis، واختبارات عربي RTL بتكبير 200%، وفحوصات الإتاحة الأربعة، وgoldens بـ alchemist، وعتبات الـ crash والـ ANR بتاعة Google Play. **ثالثًا:** تجربة "premium" معناها الثبات وقلة الزحمة، مش الزينة. **رابعًا:** ربح أخلاقي: عرض Plus بعد أول قيمة، وفوترة المتجر، وطلب تقييم بالنافذة الأصلية بس، ورسايل رجوع من غير ذنب. البحث طلّع **4 تعارضات مع القواعد الحالية**، ومحتاجين قرار من صاحب المنتج قبل الكود. (1) «التعلم أوفلاين» و«السرعة والحجم» بيقولوا الصوت Opus، والأدلة بتقول AAC/M4A أضمن على iOS. (2) Supabase ما عندهاش region في الشرق الأوسط، ولائحة القانون المصري 151/2020 بتطلب ترخيص نقل، ومسودة SDAIA السعودية (أكتوبر 2026) ممكن تفرض التخزين جوه المملكة. (3) مهلة target API 36 على Google Play عدّت. (4) شوية ممارسات ربح وإحالة منتشرة في السوق بتكسر قواعد ECO وNTF وHAB و«طرق الدفع». أهمية ده إن أغلب حذف التطبيق بيحصل في **أول يوم** ([AppsFlyer 2025](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/))، وإن الثبات هو أوضح رافعة للتقييم، وإن تطبيقات التعليم هي الفئة اللي **أقل ناس فيها بيدفعوا يوم التثبيت** ([RevenueCat SOSA 2026 Education](https://www.revenuecat.com/state-of-subscription-apps-2026-education)). يعني الجودة الهندسية والصبر في الربح هما نفسهم طريق الاحتفاظ. والتطبيق ده بيتبني لسوق أغلبه أندرويد رخيص: Samsung وXiaomi وRealme وOppo وTranssion هما تقريبًا كل الشحنات في مصر ([Business Today Egypt / Canalys](https://www.businesstodayegypt.com/amp/4/4723/Egypt-leads-North-African-smartphone-market-in-Q1-2024-displaying)).

> **مفتاح قوة الدليل:** 🟢 مصدر رسمي أو أولي أو إجماع قوي · 🟡 مصدر ثانوي أو vendor أو ارتباط · 🔵 افتراضي قابل للضبط أو اختيار مننا · ⚖️ محتاج محامي.
> **المبادئ المرتبة («ترتيب المبادئ وقت التعارض»)** اللي بتحسم التعارض: أمان المتعلم وخصوصيته > صحة التعليم > الإتاحة > الحماس واللعب > الشكل > راحة المبرمجين.

## الستاك اللي بنختاره: اختيارات مملة ومدعومة رسميًا

القاعدة اللي ماشيين عليها في الجدول بسيطة: لما يبقى فيه اختيار رسمي من فريق Flutter، ناخده، إلا لو فيه سبب واضح نسيبه. وكل مكتبة طرف تالت لازم يكون لها ناشر موثّق وإصدار حديث. الأرقام من pub.dev يوم 2026-11-26.

| المجال | اختيارنا | البديل التاني | ليه |
|---|---|---|---|
| المعمارية | MVVM الرسمي: طبقة UI (View + ViewModel) وطبقة Data (Repository + Service)، وطبقة domain لمحرك التعلم بس | Clean Architecture كاملة، أو VGV بـ 4 طبقات في packages | الدليل الرسمي بيعتبر الـ domain «Conditional» وبيقول إنه في أغلب التطبيقات «unnecessary overhead» ([Flutter docs](https://docs.flutter.dev/app-architecture/recommendations)). ومحرك FSRS والتصحيح هو الاستثناء اللي منطقه معقد فعلًا |
| الحالة | Riverpod 3 (`Notifier`/`AsyncNotifier` بس) | flutter_bloc 9.1 | أداة واحدة للحالة والـ DI والـ async. والـ overrides بتسهّل الـ fakes. والـ 3.0 بقت stable في 2025-09-10 ([riverpod.dev](https://riverpod.dev/docs/whats_new)). Bloc أحسن لو الفريق عارفه أو عايز سجل events صريح |
| التنقل | go_router 18 | auto_route 11 | ناشره flutter.dev، و«feature-complete» يعني بيتصلح بس ومفيش ميزات جديدة ([pub.dev](https://pub.dev/packages/go_router))، والدليل بيقول عليه «90% of Flutter applications» |
| الـ DI | الاعتمادات بتدخل من الـ constructor، والـ providers بتاعة Riverpod هي المكان الوحيد اللي بيوصّلهم | get_it/injectable | الدليل بيعتبر الـ DI «Strongly recommend» عشان يمنع الـ objects اللي بيوصلها أي حد ([Flutter docs](https://docs.flutter.dev/app-architecture/recommendations)). والـ locator هو بالظبط النوع ده من الـ objects |
| الموديلات | sealed classes وprimary constructors في Dart 3 مكتوبين باليد، وjson_serializable أو freezed 4 للـ DTO بس | dart_mappable 4 | الـ macros اتلغت نهائي ([Dart blog](https://dart.dev/go/macros))، والـ primary constructors بقت stable في 3.13 ([Dart 3.13](https://dart.dev/blog/announcing-dart-3-13)) |
| الأخطاء | `Result<T>` بتاعنا (Ok/Error) مع `AppFailure` sealed | fpdart أو result_dart | ده النمط الرسمي: الـ exceptions في Dart unchecked، والفشل لازم يبقى جزء من النوع ([Flutter docs](https://docs.flutter.dev/app-architecture/design-patterns/result)) |
| الداتابيز على الموبايل | drift 2.35 (SQLite) | ObjectBox | ترخيص MIT، وفيه migrations وreactive streams وبيشتغل على web ([pub.dev](https://pub.dev/packages/drift)). Isar مكتوب عليه «NOT READY FOR PRODUCTION» ([GitHub](https://github.com/isar/isar))، وRealm انتهى دعمه في سبتمبر 2025 ([MongoDB](https://www.mongodb.com/docs/atlas/device-sdks/deprecation.md)) |
| المزامنة | outbox بتاعنا وendpoint واحد بيستقبل batches | PowerSync | سجل أحداث بيتضاف عليه بس هو أبسط مشكلة مزامنة. وPowerSync معقول لو احتجنا بعدين مزامنة حالة من السيرفر لكذا جهاز ([PowerSync pricing](https://www.powersync.com/pricing)) |
| الباك إند | Supabase Pro في Frankfurt (⚖️ مشروط، شوف القرار 2) | Firebase/GCP في Dammam (me-central2) | Postgres وRLS وAuth فيه 100k MAU، وبيبدأ من $25 في الشهر ([Supabase pricing](https://supabase.com/pricing))، وينفع self-host. بس ما فيهوش region في الشرق الأوسط ([Supabase regions](https://supabase.com/docs/guides/platform/regions)) |
| الـ lints | very_good_analysis 11 وبوابات DCM | flutter_lints | أصرم، وكل قاعدة مقفولة فيه مكتوب سببها ([pub.dev](https://pub.dev/packages/very_good_analysis)) |
| الاختبارات | flutter_test وfakes، وalchemist 0.14 للـ goldens، وPatrol 4.12 للـ E2E | golden_toolkit (متوقف)، أو integration_test لوحده | golden_toolkit متعلّم discontinued ([pub.dev](https://pub.dev/packages/golden_toolkit)). وPatrol بيتحكم في dialogs الصلاحيات والإشعارات ([pub.dev](https://pub.dev/packages/patrol)) |
| نظام التصميم في الكود | Material 3، وtokens في `ThemeExtension`، وpackage اسمها `papo_ui` معروضة في Widgetbook 3.25 | `ThemeData` لوحده من غير catalog | الـ `ThemeExtension` بتدعم `lerp` فالانتقال بين الثيمات بيبقى ناعم ([api.flutter.dev](https://api.flutter.dev/flutter/material/ThemeExtension-class.html)) |
| الترجمة واللغة | gen-l10n وملفات ARB بتتولد جوه السورس، والقالب `app_ar.arb` | ما اتقيّمش بديل جاد | الـ synthetic `flutter_gen` بقى deprecated ([breaking change](https://docs.flutter.dev/release/breaking-changes/flutter-generate-i10n-source)) |
| الصوت | just_audio 0.10.6 وملفات AAC-LC `.m4a`، وrecord 7.2 للتسجيل، وplayer منفصل سريع للـ SFX | Opus على أندرويد بس | M4A فيه seek table دقيق ([just_audio](https://pub.dev/packages/just_audio)). والـ Opus على iOS بيتكتب في CAF ([record](https://pub.dev/packages/record)) |
| الحركة | Rive لوحده (0.14 أو أحدث) | Lottie | runtime واحد بدل اتنين. وRive بيزوّد حوالي 2.4MB تنزيل على arm64 ([Rive](https://rive.app/docs/runtimes/runtime-sizes.md)). ونسخ 0.13 كانت بمحاذاة 4KB ([DEV](https://dev.to/uianimation/psa-for-flutter-developers-using-rive-animations-fixing-google-plays-new-16kb-page-size-error-lnd)) |
| الـ CI/CD | GitHub Actions على Linux للـ PRs، وCodemagic لبناء iOS للإصدار | Bitrise | دقيقة macOS على GitHub بتتحسب بـ 10 دقايق ([Codemagic](https://codemagic.io/codemagic-vs-github-actions)، vendor)، وCodemagic بيدّي 500 دقيقة M1 ببلاش ([Marketplace](https://www.github.com/marketplace/codemagic-ci-cd)) |
| تقارير الأعطال | Crashlytics ورا واجهة `AppLogger` | Sentry | Crashlytics ببلاش وبسيط. وSentry أوسع (tracing وbreadcrumbs)، بس أغلب المقارنات Sentry نفسها اللي كاتباها ([Sentry](https://sentry.io/resources/sentry-vs-crashlytics-mobile-developers-guide)). والواجهة بتخلي التبديل رخيص 🔵 |
| التحليلات | أحداث بتاعتنا ماشية في نفس سجل الأحداث للسيرفر، حسب «أسماء الأحداث» | PostHog أو Firebase Analytics | ما اتبحثوش في الجولة دي (فجوة). والخصوصية فوق راحة المبرمجين، فالأقل في الشركات الخارجية أحسن 🔵 |
| الـ Feature flags | قيم جاية مع رد المزامنة من السيرفر بتاعنا | Firebase Remote Config | ما اتبحثش (فجوة). وده استنتاج إن رد المزامنة بيوصل كده كده 🔵 |
| Code push | Shorebird لإصلاحات Dart بس | إصدار من المتجر بس | بيصلّح Dart بس، ومش بيلمس الـ assets ولا الـ native ([Shorebird FAQ](https://docs.shorebird.dev/code-push/faq/)، vendor) |

## أربع قرارات محتاجة صاحب المنتج قبل أول commit

دي تعارضات حقيقية بين البحث والقواعد الحالية. وحسب CLAUDE.md و«ترتيب المبادئ وقت التعارض»، بنسمّي القاعدة اللي بتتعارض قبل أي تنفيذ، والمبادئ المرتبة هي اللي بتحسم.

| # | التعارض | القاعدة الحالية | البحث بيقول | التوصية (حسب «ترتيب المبادئ وقت التعارض») |
|---|---|---|---|---|
| 1 | صيغة الصوت | «التعلم أوفلاين» و«السرعة والحجم»: «الصوت Opus» | record على iOS بيكتب Opus في CAF «may not play outside Apple platforms» ([record](https://pub.dev/packages/record)). وإجابة في منتدى Apple بتقول إن Opus مدعوم من iOS 17 بس وجوه MP4 بس ([Apple Forums](https://developer.apple.com/forums/thread/759210)، مش وثيقة رسمية). وjust_audio بينصح بـ M4A عشان الـ seek ([just_audio](https://pub.dev/packages/just_audio)) | نعدّل «التعلم أوفلاين» و«السرعة والحجم»: باقات الصوت AAC-LC `.m4a` على المنصتين، أو Opus على أندرويد وAAC على iOS بتحويل على السيرفر. القرار ده من مرتبة «صحة التعليم» (الصوت لازم يشتغل) فوق «راحة المبرمجين». ومعاه ADR |
| 2 | مكان البيانات | «تصاريح نقل البيانات»: ما نطلقش من غير تصريح نقل، و«أسماء الأحداث»: التحليلات «في أوروبا أو عندنا» | Supabase ما عندهاش region في الشرق الأوسط، والـ region ما يتغيرش بعد ما المشروع يتعمل ([Supabase](https://supabase.com/docs/guides/platform/regions)). لائحة مصر صدرت 1 نوفمبر 2025 بمهلة سنة، والنقل لبرا محتاج **ترخيص** من مركز حماية البيانات ([CMS](https://cms.law/en/are/legal-updates/egypt-s-pdpl-executive-regulations-issued-one-year-compliance-countdown-begins)، [Kennedys](https://www.kennedyslaw.com/en/thought-leadership/article/2026/egypt-s-personal-data-protection-law-the-compliance-countdown-has-begun)). ومسودة SDAIA في أكتوبر 2026 بتقترح **تخزين البيانات جوه المملكة** ([Clyde & Co](https://www.clydeco.com/es/insights/2026/10/sdaia-publishes-draft-amendments-to-the-pdpl)). أما GCP فعندها Dammam وDoha ([Firestore locations](https://firebase.google.com/docs/firestore/locations)) | نبدأ بـ Frankfurt **بشرط** ترخيص مصري قبل الإطلاق. ونخلّي الباك إند Postgres عادي وSQL migrations عشان نقدر نقيم نسخة في السعودية (Supabase self-hosted أو GCP Dammam) لو المسودة بقت قانون. والبيانات الشخصية أقل حاجة ممكنة. ده من مرتبة «أمان المتعلم وخصوصيته»، أعلى مبدأ ⚖️ |
| 3 | الـ target API في Play | مفيش قاعدة | API 36 مطلوب للتطبيقات الجديدة والتحديثات من 31 أغسطس 2026، والتمديد كان لحد 1 نوفمبر 2026 ([Play Console Help](https://support.google.com/googleplay/android-developer/answer/11926878)). **الاتنين عدّوا** (النهارده 2026-11-26) | `targetSdk 36` من أول build يترفع على Play. والكلام عن متطلب الـ 16KB متضارب: مقال بيقول نوفمبر 2025 ([DEV](https://dev.to/michaelchiew08/flutter-migration-guide-preparing-your-android-app-for-google-plays-16-kb-page-size-requirement-10j0))، والصفحة الرسمية بتقول التحديثات من غيره تتمنع من 1 فبراير 2027 ([Android Developers](https://developer.android.com/16kb-page-size)). نمشي على الرسمي ونتأكد من Play Console، وأي package native لازم يكون بمحاذاة 16KB |
| 4 | ممارسات ربح وإحالة | «الجواهر على تعلّم حقيقي»، «السعر ظاهر وثابت»، «ممنوع العداد وبيع حماية السلسلة»، «إشعارات من غير ذنب»، «Papo عمره ما يحسّس بالذنب»، «طرق الدفع» | (أ) Duolingo بيدّي 100 جوهرة على مشاركة الكارت ([Android Authority](https://www.androidauthority.com/duolingo-year-in-review-2025-3621782)). (ب) الـ paywall الصلب بيرفع التحويل لـ 12.11% قصاد 2.18% ([Adapty](https://adapty.io/blog/freemium-to-premium-conversion-techniques)). (ج) «Dead Duo» اتقدّم كحملة نمو ([Duolingo Q1 2025](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000098/q1fy25duolingo3-31x25share.htm)). (د) «review gating». (هـ) Egypt وKSA مش في User Choice Billing ([Google](https://support.google.com/googleplay/android-developer/answer/13821247?hl=en)) | (أ) **مرفوضة**: بتكسر «الجواهر على تعلّم حقيقي» (الجواهر من تعلّم حقيقي بس). (ب) **مرفوض**: بيكسر «شكل التسعير» و«ممنوع العداد وبيع حماية السلسلة» و«السعر ظاهر وثابت». (ج) **مرفوض**: بيكسر «إشعارات من غير ذنب» و«Papo عمره ما يحسّس بالذنب». (د) **مرفوض**: ضد سياسة Google. (هـ) «طرق الدفع» محتاجة تتعدل: الاشتراك جوه التطبيق بفوترة المتجر بس، وPaymob وFawry على الويب بس ⚖️ |

### التعارض الرابع بيستاهل كلام أكتر

مفيش ممارسة من دول ليها رقم أثر معلن يخلّينا نتردد. أثر «Dead Duo» اتوصف إنه «a meaningful lift» من غير أي رقم ([Duolingo Q1 2025](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000098/q1fy25duolingo3-31x25share.htm)). والـ paywall الصلب بيجيب مبيعات أكتر، بس بيجيب كمان **نسبة استرداد أعلى بحوالي 70%** (5.8% قصاد 3.4%، تحليل ثانوي ما اتأكدش من الأصل). واحتفاظه بالمشتركين السنويين بعد سنة 27% قصاد 28% للـ freemium، وده فرق RevenueCat نفسها بتسميه مهمل ([Airbridge](https://www.airbridge.io/en/blog/hard-paywall-vs-freemium-2026)). يعني الضغط بيشتري تحويل بيرجع على شكل استرداد.

فيه كمان تعارض اقتصادي هادي. «شكل التسعير» بتحط سعر مصر عند 25–35% من سعر الخليج، و«ميزانية الـ AI» مبنية على اشتراك مصري مفترض بـ 3–5 دولار. بس Duolingo Super في مصر حوالي **EGP 64.99 في الشهر (حوالي $1.28)**، وده أرخص بلد في العالم ([OpenTheRank](https://opentherank.com/education-pricing/duolingo/)، مصدر استرشادي). لو سعرنا قرّب من الرقم ده، يبقى سقف تكلفة الـ AI (أقل من 30% من الإيراد) لازم يتحسب تاني لسوق مصر بالذات. ده قرار لصاحب المنتج، ومش حاجة المهندس يحسمها.

وآخر نقطة: دفع الحصص اللايف بالفلوس. الملاحظات بتقول إن قاعدة Apple عنه جاية من معرفة سابقة ومش متأكدة. وحجزها بالجواهر (ADR-0004) بيبعّد السؤال ده خالص، فما نضيفش دفع كاش للحصص الجماعية قبل ما نراجع السياسة.

## الكود بطبقتين واتجاه واحد، والمحرك وحده بياخد domain

أكتر حاجة الكود الاحترافي بيتفق عليها هي الطبقات وقابلية الاختبار، مش مكتبة الحالة. نموذج Compass الرسمي ماشي بـ MVVM وChangeNotifier وprovider وResult وCommand، والدليل نفسه بيقول إنه كان ممكن يتكتب بـ riverpod أو flutter_bloc أو signals ([Compass case study](https://docs.flutter.dev/app-architecture/case-study)). وVGV ماشية بطبقات وBloc ومن غير ما طبقة تتخطى اللي جنبها ([VGV](https://verygood.ventures/blog/very-good-flutter-architecture)). الاتنين بيتفقوا على نفس النواة: repositories، وحالة immutable، وDI، وfakes، ومفيش منطق في الـ widgets. فاختيار Riverpod بدل ChangeNotifier قرار محلي مش بيبعّدنا عن الدليل الرسمي، **طول ما الأسماء فاضلة زي ما هي** (`LessonViewModel` و`ProgressRepository`).

**الاستثناء الوحيد هو محرك التعلم.** «نموذج الذاكرة FSRS» (FSRS) و«إمتى المهارة تبقى متقنة» (الإتقان) و«XP عادل» (XP عادل) منطق معقد بتستخدمه شاشات كتير. وده بالظبط الشرط اللي الدليل بيحطه عشان طبقة domain تستاهل. فبيتكتب Dart صافي من غير Flutter، وبيتختبر بنسبة 95% أو أكتر. وشاشات الـ CRUD (الإعدادات والبروفايل) بتكلم الـ Repository على طول. ولو جه مستهلك تاني (أداة كتابة المحتوى مثلًا)، المحرك يطلع لـ `papo_core` في pub workspace. والـ workspaces محتاجة Dart 3.6 أو أحدث ([Melos docs](https://pub.dev/documentation/melos/latest/)).

بالنسبة للأخطاء، كل Service بيحوّل الـ exceptions لـ `Result`، وكل ViewModel بيعمل `switch` شامل. وكل حالة في `AppFailure` (offline وsyncConflict وcontentMissing وstorageFull) ليها رسالة عربي ما بتلومش المتعلم، وده امتداد لـ «التعليق على الشغل مش الشخص». ونقطة مهمة: Riverpod 3 **بيعيد المحاولة تلقائي على الـ providers اللي فشلت** ([riverpod.dev](https://riverpod.dev/docs/whats_new)). ده لازم يتقفل على أي كتابة من المستخدم، زي تسليم إجابة أو استرجاع شرا، عشان ما تتسجلش مرتين.

## التعلّم أوفلاين محتاج outbox صارم وسيرفر بيكتب الرقم الأخير

drift هو الاختيار اللي يقلل المخاطرة. حسب benchmark PowerSync، الأداء بين قواعد البيانات «similar» تقريبًا، والـ transactions والـ batching بيفرقوا أكتر من نوع الداتابيز ([PowerSync](https://powersync.com/blog/flutter-database-comparison-sqlite-async-sqflite-objectbox-isar)). فالمقارنة بتتحسم بالحاجات اللي حوالين الأداء: الـ migrations، والـ streams للواجهة، والترخيص، وإن المكتبة لسه حية. وفي النقطة الأخيرة Isar وHive خسروا، وRealm انتهى.

المزامنة نفسها ماشية على نموذج طابور PowerSync. الكتابة بتروح الداتابيز المحلية وطابور مرتب في نفس الوقت، وما تتشالش من الطابور غير بعد ما السيرفر يرد بنجاح، ولو السيرفر رفض أو غيّر حاجة، نتيجته هي اللي بتتكتب ([PowerSync docs](https://docs.powersync.com/installation/app-backend-setup/writing-client-changes)). عندنا ثلاث إضافات. **الأولى:** كل حدث ليه UUID والسيرفر بيعمل `ON CONFLICT DO NOTHING`، فالإرسال المتكرر ما بيأذيش. **التانية:** الحدث المرفوض بيروح dead-letter بدل ما يوقف الطابور كله زي ما PowerSync بيعمل. **التالتة:** ساعة الموبايل مش مصدقة في السلسلة، ويوم الحدث بيتقبل بس جوه نافذة حوالين وقت وصوله للسيرفر (72 ساعة افتراضي 🔵) عشان اللي النت عندهم بيقطع في مصر. والمزامنة في الخلفية **مكسب مش ضمان**: workmanager بيستخدم BGTaskScheduler على iOS ([pub.dev](https://pub.dev/packages/workmanager))، والنظام هو اللي بيقرر إمتى ينفّذ. فالطريق الأساسي هو المزامنة عند فتح التطبيق والرجوع له وآخر كل درس.

على السيرفر، الموبايل يقدر **يضيف في جدول `events` بس**. الـ XP والسلسلة والاشتراك بيتحسبوا في دوال السيرفر، وRLS شغّال على كل جدول. ده تطبيق مباشر لـ «التعلم أوفلاين» «السيرفر حاكم». وفيه خطر مالي واضح: الـ egress على Supabase Pro بـ $0.09 للجيجا بعد 250GB ([Supabase pricing](https://supabase.com/pricing)). يعني 100 ألف مستخدم × 50MB صوت ≈ 5TB ≈ حوالي 430 دولار (حسبة على السعر المنشور). فالصوت لازم ييجي من CDN ويتنزل مرة واحدة. وعشان النسخ القديمة اللي لسه متثبتة: تغييرات الداتابيز إضافة بس، وكل حدث شايل `schema_v`، ورد المزامنة فيه `min_supported_version`.

## بوابات الجودة: الـ CI بيمنع، مش المراجِع

الجودة اللي بتعتمد على ذاكرة المراجِع بتتآكل، فالقواعد هنا كلها بوابات أوتوماتيك. very_good_analysis مقفول فيها 39 قاعدة بس، وكل واحدة مكتوب سببها ([pub.dev](https://pub.dev/packages/very_good_analysis)). وDCM **ما بيحددش أي عتبات افتراضية** ([dcm.dev](https://dcm.dev/docs/metrics/))، والأداة القديمة كانت بتستخدم تعقيد 20 و50 سطر ([dart_code_metrics](https://pub.dev/packages/dart_code_metrics/versions/4.3.1)). فاخترنا سقف أصرم 🔵: تعقيد 15 أو أقل، وتداخل 4، وملف 400 سطر. قواعد الأداء الرسمية ملزمة كمان: widget مش function، و`build()` رخيص، و`setState` على أصغر جزء، وchild ثابت للـ AnimatedBuilder ([Flutter perf](https://docs.flutter.dev/perf/best-practices)).

الاختبارات بتشتغل في ظروف المتعلم الحقيقي. كل شاشة بتتختبر **عربي RTL بتكبير `TextScaler.linear(2.0)`** وبتعدّي فحوصات `meetsGuideline` الأربعة: `androidTapTargetGuideline` (48×48)، و`iOSTapTargetGuideline` (44×44)، و`labeledTapTargetGuideline`، و`textContrastGuideline` (4.5:1) ([Flutter a11y testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing)). والـ goldens بخطوط حقيقية، لأن خط الاختبار الافتراضي Ahem بيخلي فروق البكسل ملهاش معنى في العربي ([golden_matrix](https://pub.dev/documentation/golden_matrix/latest/)). وتعارض صغير بين ملاحظتين في البحث: واحدة بتقترح mocktail، والدليل الرسمي بيقول «fakes instead of mocks». الحسم: الـ fakes هي الأساس للـ repositories، وmocktail بس على حدود الـ plugins. وسقف الـ coverage (80% للتطبيق و90% للمنطق 🔵) أقل من الـ 100% بتاعة VGV، واللي VGV نفسها بتقول إنها «does not mean your code is 100% bug-free» ([VGV](https://engineering.verygood.ventures/development/testing/testing_overview.md)).

نظام التصميم بيترجم «إجراء رئيسي واحد» لـ «الوضع الفاتح والإتاحة» لكود. أي hex أو `fontSize` خام برا الـ tokens بيوقّع الـ CI، وكمان أي `EdgeInsets.only(left:)` أو `TextAlign.left`. وفيه تعارض صغير: ملاحظة البحث بتقترح إن الحركة تبقى صفر في «تقليل الحركة»، بس «مدد الحركة» بتقول fade لحد 150ms، فـ «مدد الحركة» هي اللي ماشية. في الترجمة، العربي محتاج **ستة أشكال جمع** (zero وone وtwo وfew وmany وother) ([CLDR](https://www.unicode.org/cldr/charts/46/supplemental/language_plural_rules.html)). وأي ألماني جوه جملة عربي محتاج يتعزل، لأن خوارزمية الـ bidi بتحط علامات الترقيم في الناحية الغلط، و«The bidi algorithm can't figure this out on its own» ([W3C](https://www.w3.org/International/articles/inline-bidi-markup/uba-basics)). «اتجاه الواجهة» بتقول ده كمبدأ، والقواعد الجديدة بتحدد طريقته في Flutter: widget اسمه `GermanText` بـ `TextDirection.ltr` و`Locale('de')`، وUnicode isolates لما الكلمة تتحط جوه نص. وفي الصوت: just_audio من ملفات محلية وAAC، ومن غير `LockCachingAudioSource` لأنه «experimental» ([just_audio](https://pub.dev/packages/just_audio)). وتمارين الكلام بتشغّل الـ audio session كـ playAndRecord وقت التمرين بس.

## موبايل مصري رخيص، ومتجرين بقواعد بتتشد

الأداء لازم يتقاس على موبايلين، مش واحد. Impeller هو الافتراضي على Android API 29 وأحدث **لو الجهاز فيه Vulkan**، وغير كده بيرجع لـ OpenGL ([Flutter Impeller](https://docs.flutter.dev/perf/impeller)). والـ Vulkan المطلوب 1.1 بامتدادات معينة ([engine docs](https://flutter.googlesource.com/mirrors/engine/+/refs/heads/main/impeller/docs/android.md)). فنفس الـ build ممكن يشتغل بمسار مختلف على موبايلين Xiaomi مختلفين. القياس في profile mode بس، والميزانية 16ms للـ frame. وأي package جديد يتقاس بـ `--analyze-size` قبل ما يدخل ([Flutter app size](https://docs.flutter.dev/perf/app-size)). وده مش ترف: المساحة من أهم 3 أسباب لحذف التطبيقات (32% في استطلاع و20% في CleverTap) ([MarketingProfs](https://marketingprofs.com/charts/2023/49361/why-people-delete-apps-from-their-phones)، [CleverTap](https://clevertap.com/blog/uninstall-apps/)). فـ «السرعة والحجم» بيتمد لحد أقصى لكاش الصوت، وشاشة يشوف فيها المتعلم المساحة اللي التطبيق واخدها ويمسحها.

الإصدار بيمشي على عتبات Google نفسها: **crash 1.09% وANR 0.47%** على مستوى التطبيق، و8% لكل موديل جهاز. ولو عدّيناهم ممكن التطبيق يبان أقل في Play ويظهر تحذير على صفحته ([Android vitals](https://developer.android.com/vitals)). فالإطلاق على مراحل وبيقف قبل العتبات دي. وعلى iOS فيه phased release على 7 أيام (1→2→5→10→20→50→100%) ([App Store Connect](https://developer.apple.com/help/app-store-connect/update-your-app/release-a-version-update-in-phases/)). والـ symbols بترتفع من الـ CI، لأن من غيرها الـ stack traces مش هتتقري، وأي كود بيعتمد على `runtimeType.toString()` بيبوظ مع الـ obfuscation ([Flutter obfuscate](https://docs.flutter.dev/deployment/obfuscate)).

الأمان بيبدأ من جملة رسمية: الـ obfuscation «does not protect secrets»، و«Storing API keys… is a poor security practice» ([Flutter obfuscate](https://docs.flutter.dev/deployment/obfuscate)). وده بيدعم قرار الـ AI من السيرفر بس. وPlay Integrity بيتطبق على مستويات (Allow أو Allow with limits أو Deny)، و**نقيس الأول قبل ما نمنع**، وحصته الافتراضية 10 آلاف طلب في اليوم ([Play Integrity](https://developer.android.com/google/play/integrity/overview)). والموبايل اللي ما فيهوش GMS (زي Huawei) بياخد حصة AI أقل بدل ما يتحظر، عشان ما نقفلش الباب على متعلمين حقيقيين. وقدّام المتجرين: مسح الحساب من جوه التطبيق ومن صفحة ويب، وده موجود في «مسح الحساب» ([Play](https://support.google.com/googleplay/android-developer/answer/13327111)). وزرار بلاغ على ردود الـ AI ([Play AI content](https://support.google.com/googleplay/android-developer/answer/14094294))، وده موجود في «مسح الحساب» و«أمان الرسايل». وأسئلة تصنيف العمر الجديدة في Apple (13+ و16+ و18+، ومعاها أسئلة عن مساعدات الـ AI) كان لازم تتجاوب قبل 31 يناير 2026 وإلا التحديثات تتوقف ([Apple](https://developer.apple.com/news/?id=ks775ehf))، وده بيكمّل «Papo AI من 18 سنة». وملف `PrivacyInfo.xcprivacy` مطلوب من مايو 2024 ([Apple](https://developer.apple.com/documentation/bundleresources/privacy-manifest-files)).

## الاحتفاظ والإحساس بالجودة: Papo بيكسب بالثبات وبالتقدم اللي باين، مش بالحيل

الاحتفاظ بيتحسم في أول يوم. معدل حذف تطبيقات أندرويد في 30 يوم كان 46.1% في 2024، و«Most uninstalls happen on Day 1»، والسبب الأول إن التجربة ما بتطابقش الوعد ([AppsFlyer 2025](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/)). والحذف أعلى بحوالي 22% عند المستخدمين اللي جم من إعلانات مدفوعة، فالاحتفاظ لازم يتقاس لكل مصدر تنزيل لوحده (امتداد لـ «الرجوع ومعاه حراس»). وفي الفئة كلها، احتفاظ تطبيقات التعليم بعد 30 يوم بين 2% و8% حسب المصدر ([Business of Apps](https://www.businessofapps.com/?p=98187)، [Getstream](https://getstream.io/blog/app-retention-guide))، والمصادر مختلفة فما نقتبسش رقم واحد. «أول درس قبل الحساب» و«أول قيمة في 90 ثانية» بيستهدفوا المشكلة دي، والإضافة الجديدة إن كلام المتجر ما يوعدش غير باللي أول جلسة بتديه فعلًا.

بعد كده الرافعة الأخلاقية هي التقدم الحقيقي والذاكرة. Praktika شافت **+24% في احتفاظ اليوم الأول** بعد ما ضافت ذاكرة طويلة للمدرس ([OpenAI](https://openai.com/index/praktika))، ودي case study من الـ vendor بس بتدعم «Papo AI بيفتكرك» الموجودة. وفي المقابل، أثر التلعيب بيضعف بعد حوالي 4 أسابيع ([Rodrigues et al.](https://www.doi.org/10.1186/s41239-021-00314-6)). ودراسة على 9 سنين من منتديات Duolingo وثّقت «gamification misuse»، يعني ناس بتجري ورا الـ XP بدل التعلم ([arXiv](https://arxiv.org/abs/2203.16175)). فإشارات التقدم لازم تغيّر شكلها مع الوقت: محطة، وبعدين «أقدر أعمل»، وبعدين امتحان تجريبي. وده امتداد لـ «محطات قريبة باينة» و«فتور A2 وB1» و«مؤشر الجاهزية». ومثال Duolingo نفسه بيأكد ده: لما فصلوا السلسلة عن هدف الـ XP اليومي، احتفاظ اليوم الـ 14 زاد 3.3% ([Duolingo blog](https://blog.duolingo.com/improving-the-streak)). أي إن تسهيل العادة كسب أكتر من تصعيب الهدف.

الإحساس بإن التطبيق "premium" بييجي من حاجتين: الثبات والهدوء. Google بتقول إن الرد على مراجعة سلبية **بيرفع تقييمها 0.7 نجمة في المتوسط** ([Play Console](https://play.google.com/console/about/reviews/)). وفي case study لـ Gram Games، تصليح الأعطال قلّل تقييمات النجمة الواحدة حوالي 50% ([Google Play](https://play.google.com/console/about/gramgames-casestudy/)). وInstabug بتربط حد 3 نجوم بحوالي 99.7% جلسات من غير crash ([Instabug](https://www.instabug.com/mobile-app-stability-outlook-2023))، وده ارتباط ومن vendor. عشان كده حطينا عتبة 99.8% 🔵 كشرط للنشر. والاهتزاز ماشي على Apple: «Avoid overusing haptics» ([Apple HIG](https://developer.apple.com/design/human-interface-guidelines/playing-haptics))، يعني 3 أنماط نظام بس، ومن غير اهتزاز غلط في تمارين الكلام (امتداد لـ «الكلام من غير X أحمر»). والـ skeleton بيظهر في أول تحميل للصفحة بس، وNN/g بتقول إنه «do not replace performance-optimization» ([NN/g](https://nngroup.com/articles/skeleton-screens/)). أما جوه الدرس فما يظهرش تحميل خالص.

في الإتاحة، Papo أعلى من WCAG 2.2 AA في حجم اللمس (48dp قصاد 24px) وفي التكبير. والجديد قاعدتين. **الأولى:** الدخول من غير اختبار ذاكرة حسب معيار 3.3.8، يعني passkey أو Google/Apple أو لينك، واللصق مسموح في الكود ([Deque](https://www.deque.com/blog/what-wcag-2-2-means-for-native-mobile-accessibility/)). **التانية:** خيارات تباعد بدل «خط الديسلكسيا». meta-analysis في 2026 ما لقاش أثر ثابت للخطوط الخاصة ([Azzarello et al.](https://strathprints.strath.ac.uk/97732/1/Azzarello-etal-AD-2026-Does-font-improve-reading-in-dyslexic-children-meta-analysis.pdf))، والتحسن اللي ظهر قبل كده كان من **التباعد** ([Reading Rockets](https://www.readingrockets.org/blogs/shanahan-on-literacy/what-about-special-fonts-kids-dyslexia-or-other-reading-problems)). وخلط العربي بالألماني معروف إنه بيلخبط قارئ الشاشة ([Mozilla Bugzilla](https://bugzilla.mozilla.org/show_bug.cgi?id=1468960))، فكل ألماني بيتعلّم بلغة `de`. بس ده ما اتجربش على TalkBack بالعربي، فلازم يتجرب عندنا على Samsung وXiaomi وiPhone.

## ربح بيستنى أول قيمة، وإحالة بتكافئ النتيجة، ورجوع من غير ذنب

بيانات التعليم بتقول إن الصبر أذكى. 78.5% من التجارب بتبدأ يوم التثبيت، وده أقل رقم بين كل الفئات، و**28.5% بس من التحويلات بتحصل يوم التثبيت**. وأغلب الإيراد من الاشتراك السنوي، والمتوسط $44.99 في السنة ([RevenueCat SOSA 2026 Education](https://www.revenuecat.com/state-of-subscription-apps-2026-education)). فعرض Plus يظهر بعد أول درس أو نتيجة «اعرف مستواك»، ومعاه زرار قفل باين دايمًا. وطول التجربة: على السنوي، تجربة 5–9 أيام بتتحول 33% وأول تجديد 25.3%، وتجربة 10–16 يوم بتتحول 43% وأول تجديد 36.4% ([RevenueCat](https://www.revenuecat.com/blog/growth/free-trial-length)). بس ده ارتباط، فالافتراضي 7 أيام 🔵، والـ 14 يوم تجربة A/B بس. وباقة الامتحان شرا لمدة محددة من غير تجديد، فمفيش تجديد يفاجئ حد. وعند الإلغاء نعرض إيقاف مؤقت كبديل، لأن RevenueCat لقت إن الإيقاف بيجيب رجوع أعلى ([RevenueCat](https://www.revenuecat.com/blog/growth/20-of-your-churned-users-will-come-back-but-are-you-ready))، من غير ما يعطّل الإلغاء بلمسة («الثقة في الدفع»).

الدفع في السوقين بيعدّي من المتجر. مصر والسعودية مش في برنامج User Choice Billing ([Google](https://support.google.com/googleplay/android-developer/answer/13821247?hl=en))، بس على Play في مصر فيه دفع من فاتورة الموبايل عند Vodafone وe& ([The Paypers](https://thepaypers.com/mobile-payments/tpay-mobile-vodafone-egypt-roll-out-digital-payments-on-google-play--1242121)، [Zawya](https://www.zawya.com/en/press-release/companies-news/bango-tpay-and-etisalat-egypt-launch-direct-carrier-billing-with-google-nima8ohv)). فاللي ما معاهوش كارت يقدر يدفع من جوه التطبيق. وPaymob بيدعم اشتراكات بتتجدد أوتوماتيك، وشغّال مع Shahid بالمحافظ ([Paymob](https://developers.paymob.com/paymob-docs/payments-and-features/core-features/subscriptions)). ده بينفع لصفحة ويب، مش لزرار جوه التطبيق. والتقسيط (BNPL) مرفوض لأنه بيقدّم الاشتراك كدين، ودي ملهاش داتا، موقف أخلاقي 🔵.

الإحالة ليها أساس قوي: العميل اللي جه بإحالة **قيمته أعلى بـ 16% على الأقل**، وميزة الاحتفاظ بتفضل حتى لما فرق الهامش يقل ([Schmitt, Skiera & Van den Bulte](https://faculty.wharton.upenn.edu/wp-content/uploads/2012/04/Schmitt-Skiera-vandenBulte-2011-Referral-Programs-Customer-Value.pdf)). «الدعوات» فيها الشكل الصح أصلًا: الطرفين ياخدوا 7 أيام، والمكافأة بعد أول درس. والجديد إن المشاركة نفسها ملهاش مكافأة (القرار 4أ)، وإن اللينكات على دومين بتاعنا، لأن Firebase Dynamic Links اتقفلت في 25 أغسطس 2025 ([Firebase FAQ](https://firebase.google.com/support/dynamic-links-faq.md.txt)). وطلب التقييم بالنافذة الأصلية بس، ومن غير سؤال «عاجبك التطبيق؟» قبلها، ومن غير زرار ([Android In-App Review](https://developer.android.com/guide/playcore/in-app-review)). وApple بتعرضه 3 مرات بالكتير في السنة ([Apple forum](https://developer.apple.com/forums/thread/827331)).

الرجوع بيحصل لما الاحتياج نفسه يرجع، مش لما الرسالة توصل. حوالي 20% من اللي لغوا الشهري بيرجعوا خلال سنة، وحوالي 5% بس من السنوي ([RevenueCat](https://www.revenuecat.com/blog/growth/20-of-your-churned-users-will-come-back-but-are-you-ready)). والـ fresh start بيرفع الالتزام عند بداية أسبوع أو شهر أو ترم ([Dai, Milkman & Riis](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)). فرسايل الرجوع تتظبط على بداية الأسبوع في مصر والسعودية (السبت أو الأحد) وعلى مواعيد Goethe. وسؤال ميعاد الامتحان في التهيئة بيبني سبب للرجوع بعدين. وفيه تعارض بين الملاحظات و«تقليل الإشعارات المتجاهلة». الملاحظات بتقترح رسايل عند 3 أيام، وبعدين 10–14 يوم، وبعدين أول الشهر. و«تقليل الإشعارات المتجاهلة» فيها جدول مبني على Yancey & Settles: رسالة واحدة دافية بعد 7 أيام، وبعدها رسالة كل أسبوع، والسكوت بعد 30 يوم. **«تقليل الإشعارات المتجاهلة» هي اللي ماشية**، لأن الاقتراح التاني ملوش benchmark. والإضافة الوحيدة: الرسالة الأسبوعية تيجي أول الأسبوع، وتذكير ميعاد الامتحان يفضل بعد الـ 30 يوم لو المتعلم طلبه بنفسه.

## الخلاصة

النتيجة الأهم: الهندسة والأخلاق في Papo **بتشد في نفس الاتجاه**، مش ضد بعض. الـ outbox والسيرفر الحاكم بيقفلوا باب الغش، وفي نفس الوقت بيحموا السلسلة من الضياع بسبب النت. والـ CI اللي بيختبر عربي بتكبير 200% بيرفع الإتاحة، وفي نفس الوقت بيمنع الأعطال اللي بتنزّل التقييم. والصبر على عرض الاشتراك بيقلل الاسترداد. كل الممارسات اللي رفضناها (الـ paywall الصلب، و«Dead Duo»، وجواهر المشاركة، وفلترة التقييمات) ملهاش رقم أثر منشور يبرر إننا نتنازل عن مبدأ. يعني الالتزام بالقواعد مش بيكلّفنا أي حاجة مثبتة بالأرقام.

اللي اتغير في فهمنا إن أكبر خطر على v1 قانوني وسياسات متاجر، مش تقني. مهلة API 36 عدّت، ومهلة توفيق الأوضاع في مصر خلصت، ومسودة السعودية ممكن تقلب مكان التخزين. عشان كده قرار الباك إند لازم يتاخد على أساس **إن الحاجة ممكن تتنقل بعدين**، مش على أساس الأداء. والخطوة الجاية قبل أي كود: صاحب المنتج يحسم القرارات الأربعة، وكل قاعدة هنا تتكتب في ملف لوحدها في `papo-brain/rules/` ومعاها ADR («سجل قرار لكل تغيير»)، و«التعلم أوفلاين» و«السرعة والحجم» و«طرق الدفع» يتعدلوا. وفيه حاجات لسه محتاجة بحث: الـ feature flags، وأداة التحليلات، وتسعير Sentry، وسياسة Apple للحصص اللايف المدفوعة، وتجربة TalkBack بالعربي والألماني.

---

## ملحق: القايمة الكاملة للقواعد المقترحة

> المجالات الجديدة (ARC، COD، DAT، BAK، TST، DSY، LOC، AUD، PRF، OPS، CRF، ACC) بتبدأ من 01. والمجالات الموجودة بتاخد الرقم اللي بعد آخر رقم: «مفيش أسرار في التطبيق»، «توقيت عرض Plus»، «أول جلسة زي وعد المتجر»، «إشارات تقدم بتتغير»، «الاحتفاظ لكل مصدر»، «مواعيد رسايل الرجوع». والقواعد اللي «موجودة» مكتوبة برقمها الحالي.

### ARC — المعمارية (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «طبقتين في الكود» | الكود طبقتين إجباري: واجهة (View + ViewModel) وبيانات (Repository + Service)، والبيانات ماشية في اتجاه واحد | 🟢 | جديدة |
| «Widget من غير منطق» | الـ Widget ما فيهوش منطق: شكل وحركة وإظهار وتنقل بسيط بس | 🟢 | جديدة |
| «domain لمحرك التعلم» | طبقة domain من Dart صافي لمحرك التعلم بس (تصحيح، FSRS، إتقان، XP)، وشاشات الـ CRUD بتكلم الـ Repository على طول | 🟡 | بتكمّل «مخزن حالة المتعلم»، «نموذج الذاكرة FSRS» |
| «تقسيم حسب الميزة» | الواجهة متقسمة حسب الميزة، والبيانات والـ domain متقسمين حسب النوع (شكل Compass) | 🟢 | جديدة |
| «باكدج واحد» | باكدج واحد لحد ما يبقى فيه مستهلك تاني، وساعتها المحرك يطلع لـ `papo_core` في pub workspace | 🔵 | جديدة |
| «Riverpod 3» | الحالة والـ DI بـ Riverpod 3 بـ `Notifier`/`AsyncNotifier` بس، والـ providers الـ legacy والتجريبية ممنوعة | 🟡 | جديدة |
| «الاعتماديات من الـ constructor» | كل اعتماد بيدخل من الـ constructor وبيتوصّل في ملفات الـ providers بس، ومن غير service locator ولا globals | 🟢 | جديدة |
| «التنقل بـ go_router» | التنقل بـ go_router، والـ deep link بيشيل IDs بس ومفيش فيه بيانات شخصية | 🟢 / 🔵 | جديدة |
| «interface وfake لكل Repository» | كل Repository ليه interface وfake في `testing/`، والاختبارات بالـ fakes مش بالـ mocks | 🟢 | جديدة |

### COD — الكود (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «كل حاجة immutable» | كل الموديلات والحالة immutable، وأي تغيير بيعمل نسخة جديدة | 🟢 | جديدة |
| «sealed classes» | الـ unions بـ sealed classes مكتوبة باليد وبتتقري بـ `switch` شامل، ومن غير `when`/`map` | 🟡 | جديدة |
| «codegen للـ JSON بس» | الـ codegen للـ DTO والـ JSON بس، والملفات المتولدة عمرها ما تتعدل باليد | 🔵 | جديدة |
| «Result بدل exceptions» | الـ Services والـ Repositories بترجع `Result<T>`، وعمرها ما ترمي exception من طبقة لطبقة | 🟢 | جديدة |
| «أخطاء AppFailure» | الأخطاء نوع `AppFailure` مقفول، وكل حالة ليها رسالة عربي لطيفة ما بتلومش المتعلم | 🔵 | بتكمّل «التعليق على الشغل مش الشخص» |
| «مفيش إعادة تلقائية للكتابة» | مفيش إعادة محاولة تلقائية على كتابة من المستخدم (إجابة أو شرا) عشان ما تتسجلش مرتين | 🔵 | جديدة |
| «لوج من غير بيانات شخصية» | كل اللوج بيعدّي من `AppLogger` واحد بيشيل البيانات الشخصية والنص الحر قبل ما يوصل لأي مكان | 🔵 | بتكمّل «أسماء الأحداث» |
| «very_good_analysis» | المشروع على very_good_analysis بالأوضاع الصارمة، و`public_member_api_docs` مقفولة بس برا `papo_ui` | 🟡 | جديدة |
| «الـ CI بيقع على التحذير» | الـ CI بيقع على أي تحذير من الـ analyzer، وأي `// ignore:` لازم معاه سبب | 🔵 | جديدة |
| «Widget class مش function» | أي جزء واجهة بيتكرر يبقى StatelessWidget class، مش function بترجع Widget | 🟢 | جديدة |
| «const وbuild خفيف» | أي widget ينفع يبقى const بيتعمل const، و`build()` من غير I/O ولا شغل تقيل، و`setState` على أصغر جزء بيتغير | 🟢 | جديدة |
| «حدود حجم الدالة» | الدالة تعقيدها 15 بالكتير، و50 سطر، وتداخل 4، و5 بارامترات، والملف 400 سطر بالكتير (بوابات DCM) | 🔵 | جديدة |
| «التعليق بيقول ليه» | التعليق بيقول «ليه» مش «إيه»، وكل API عام في `papo_ui` ليه تعليق `///` | 🟡 | جديدة |
| «اسم الكلاس بدوره» | اسم الكلاس بيقول دوره (`LessonViewModel`، `ProgressRepository`، `ContentApiService`) | 🟢 | جديدة |
| «تثبيت الإصدارات الكبيرة» | الإصدارات الكبيرة لـ Riverpod وgo_router وfreezed متثبتة، وبتترقّى بقرار ومعاها ملاحظة ترحيل | 🔵 | جديدة |

### DAT — البيانات والمزامنة (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «drift على الموبايل» | بيانات التعلم على الموبايل في drift (SQLite)، ومفيش Isar ولا Hive ولا Realm | 🟢 | بتكمّل «التعلم أوفلاين» |
| «outbox في نفس الـ transaction» | كل فعل تعلّم بيتكتب حدث في جدول outbox في نفس الـ transaction اللي فيها تغيير الحالة المحلية | 🟡 | بتكمّل «سجل إجابات ما يتعدّلش» |
| «UUID لكل حدث» | كل حدث ليه UUID معمول على الموبايل، والسيرفر بيتجاهل أي حدث مكرر بنفس الرقم | 🟡 | بتكمّل «سجل إجابات ما يتعدّلش» |
| «ترتيب الأحداث» | الأحداث بتتبعت بترتيب رقم تسلسل لكل جهاز، وما تخرجش من الـ outbox غير بعد تأكيد السيرفر | 🟢 | جديدة |
| «dead-letter» | الحدث المرفوض بيروح dead-letter وما بيوقفش باقي الطابور | 🟡 | جديدة |
| «إعادة المحاولة بـ backoff» | إعادة المحاولة بـ exponential backoff وjitter لحد 15 دقيقة، وبتبدأ على طول لما النت يرجع أو التطبيق يفتح | 🔵 | جديدة |
| «مواعيد المزامنة» | المزامنة بتحصل عند فتح التطبيق والرجوع له وآخر كل درس، والمزامنة في الخلفية مكسب مش ضمان | 🟡 | جديدة |
| «ساعة الموبايل مش مصدقة» | ساعة الموبايل مش مصدقة في السلسلة، ويوم الحدث بيتقبل بس جوه نافذة حوالين وقت وصوله (72 ساعة) | 🔵 | بتكمّل «التعلم أوفلاين»، «حماية السلسلة» |
| «رقم السيرفر يكسب» | السلسلة والـ XP والاشتراك على الموبايل بيتكتب فوقهم رقم السيرفر بعد كل مزامنة، وقبلها متعلّمين «لسه بيتأكد» | 🟢 | بتكمّل «التعلم أوفلاين» |
| «transaction واحدة وWAL» | الكتابة متجمعة في transaction واحدة، والداتابيز شغالة في وضع WAL | 🟢 | جديدة |
| «الـ migration برا أول frame» | الداتابيز بتفتح وبتعمل migration برا مسار أول frame، عشان فتح التطبيق يفضل تحت 2 ثانية | 🔵 | بتكمّل «السرعة والحجم» |
| «الـ migration ما تمسحش أحداث» | الـ migration عمرها ما تمسح أحداث لسه ما اتزامنتش | 🟡 | جديدة |
| «مفيش sync engine خارجي» | مفيش sync engine خارجي (PowerSync أو Firebase أو Realm) طول ما المزامنة سجل أحداث بيتضاف عليه بس | 🟡 | جديدة |

### BAK — الباك إند (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «الباك إند على AWS» | الباك إند الافتراضي Supabase Pro في Frankfurt، لحد ما قانون يطلب تخزين في المنطقة | 🟡 ⚖️ | جديدة (قرار 2) |
| «باك إند قابل للنقل» | الباك إند قابل للنقل: SQL migrations عادية، ومفيش ميزة تمنع النقل لـ Postgres self-hosted | 🟡 | جديدة |
| «السيرفر بيحسب XP والسلسلة» | الموبايل يقدر يضيف في جدول `events` بس، والـ XP والسلسلة والاشتراك بيتحسبوا في دوال السيرفر بس | 🟡 | بتكمّل «التعلم أوفلاين» |
| «user ID من التوكن» | RLS شغّال على كل جدول ومقيّد بالـ user ID | 🟡 | جديدة |
| «ميزانية الـ AI» | كل نداء AI بيعدّي من السيرفر بميزانية لكل باقة | 🟢 | موجودة |
| «الصوت من CDN» | باقات الصوت جاية من CDN أو تخزين بكاش، وبتتنزل مرة واحدة ومش بتتبث مع كل تشغيل | 🟡 | جديدة |
| «أقل بيانات شخصية» | التطبيق بيخزن أقل بيانات شخصية: ID مستعار، ومن غير اسم ولا رقم موبايل إلا لو لازم | 🟢 | بتكمّل «أسماء الأحداث»، «تصاريح نقل البيانات» |
| «تصاريح نقل البيانات» | قبل الإطلاق في مصر لازم ترخيص نقل من مركز حماية البيانات لو التخزين برا مصر | 🟢 ⚖️ | موجودة |
| «خطة السعودية» | قبل الإطلاق في السعودية بنتأكد من حالة مسودة التخزين جوه المملكة، ومعانا خطة جاهزة ننقل بيانات السعوديين لـ Dammam | 🟡 ⚖️ | بتكمّل «تصاريح نقل البيانات» |
| «الداتابيز بتتغير بالإضافة بس» | تغييرات الداتابيز إضافة بس طول ما فيه نسخة قديمة من التطبيق لسه مدعومة | 🟡 | جديدة |
| «نسخة schema في كل حدث» | كل حدث شايل رقم نسخة الـ schema، والسيرفر بيقبل أي نسخة ممكن تطلع من تطبيق مدعوم | 🟡 | بتكمّل «سجل إجابات ما يتعدّلش» |
| «شاشة التحديث الإجباري» | رد المزامنة فيه أقل نسخة مدعومة من التطبيق، وتحتها بتظهر شاشة تحديث إجباري | 🟡 | جديدة |
| «باقات المحتوى بـ hash» | باقات المحتوى ليها نسخة وhash، وبتتبدل مرة واحدة بعد تنزيل كامل اتأكدنا منه | 🟡 | بتكمّل «المحتوى المعتمد بس يوصل» |

### TST — الاختبارات (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «نسبة الـ coverage» | طبقات المنطق coverage بتاعها 90% أو أكتر، والتطبيق كله 80% أو أكتر، من غير الكود المتولد | 🔵 | جديدة |
| «اختبار كل حالة شاشة» | كل شاشة ومكوّن ليه widget tests لكل حالة: تحميل، وفاضي، وغلط، وأوفلاين، ونجاح | 🟡 | بتكمّل «تعريف التمام» |
| «اختبار RTL بتكبير 2» | كل اختبار شاشة بيشتغل عربي RTL بتكبير 2.0، ولازم ما يطلعش overflow | 🟢 | بتكمّل «مقاسات الخط» |
| «فحوصات الإتاحة الأربعة» | كل اختبار شاشة بيعدّي فحوصات حجم اللمس والـ label والتباين الأربعة | 🟢 | بتكمّل «حجم اللمس 48»، «أدوار الألوان» |
| «الـ goldens» | الـ goldens بـ alchemist بخطوط حقيقية على مصفوفة ar-RTL × {1.0، 2.0} × {فاتح، غامق}، ومن غير golden_toolkit | 🟢 | جديدة |
| «E2E بـ Patrol» | الرحلات الأساسية بتتختبر E2E بـ Patrol، ومعاها خطوات الصلاحيات والإشعارات | 🟡 | جديدة |
| «الوقت والنت fake» | الوقت والنت في الاختبارات fake دايمًا، وmocktail بس على حدود الـ plugins | 🟡 | جديدة |
| «اختبارات طابور المزامنة» | طابور المزامنة ليه اختبارات Dart صافي للـ retry والـ idempotency والترتيب | 🔵 | جديدة |
| «الاختبار المتقلب» | الاختبار المتقلب بيتعزل في 24 ساعة وبيتصلح أو يتمسح في أسبوعين، والـ CI اللي بيمنع الدمج عمره ما يعيد الاختبار | 🔵 | جديدة |
| «اختبار الجمع العربي» | كل نص جمع عربي بيتختبر على 0 و1 و2 و3 و11 و100 | 🟢 | جديدة |

### DSY — نظام التصميم في الكود (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «كل حاجة من الـ tokens» | كل لون ومسافة وزاوية وخط وحركة من الـ tokens، وأي hex أو مقاس خط خام برا باكدج الـ tokens بيوقّع الـ CI | 🟡 | بتكمّل «حجم اللمس 48»، «أدوار الألوان» |
| «ThemeExtension» | الـ tokens الخاصة بـ Papo في كلاسات `ThemeExtension` فيها `copyWith` و`lerp` | 🟢 | جديدة |
| «Material 3» | الثيم Material 3، وثيمات المكونات حدها الأدنى للمس 48×48dp | 🟢 | بتكمّل «حجم اللمس 48» |
| «tokens تقليل الحركة» | tokens الحركة بتتحول لـ fade 150ms بالكتير لما «تقليل الحركة» يبقى شغال | 🟡 | بتكمّل «مدد الحركة» |
| «Widgetbook» | كل مكوّن في `papo_ui` وليه use case في Widgetbook لكل حالة ولغة وتكبير | 🟡 | جديدة |
| «tokens من مصدر واحد» | الـ tokens بتتولد من مصدر JSON واحد مشترك مع كانفاس التصميم، ومش بتتنسخ باليد | 🔵 | بتكمّل «التصميم والقاعدة يتعدلوا سوا» |

### LOC — الترجمة والاتجاه (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «النصوص من ARB» | كل نص بيشوفه المستخدم جاي من ملفات ARB عن طريق gen-l10n متولد في السورس، ومش من الـ synthetic `flutter_gen` | 🟢 | جديدة |
| «من غير لزق نصوص» | الجمل ما تتبنيش بلزق نصوص في بعض، وكل placeholder ليه وصف | 🟢 | جديدة |
| «ستة أشكال للعدد» | كل نص فيه عدد بالعربي فيه الستة أشكال: zero وone وtwo وfew وmany وother | 🟢 | جديدة |
| «select على النوع» | النصوص اللي بتكلم المتعلم بتستخدم `select` على النوع، ومعاها `other` محايد | 🟡 | بتكمّل «طبقتين لغة» |
| «الألماني LTR لوحده» | أي كلمة أو جملة ألماني بتتعرض في جزء لوحده LTR بلغة de، أو جوه Unicode isolates لما تتحط جوه نص عربي | 🟢 | بتكمّل «اتجاه الواجهة» |
| «APIs اتجاهية» | الـ layout بـ APIs اتجاهية بس (`EdgeInsetsDirectional`، `TextAlign.start`)، وleft وright بيوقّعوا الـ lint | 🟢 | بتكمّل «اتجاه الواجهة» |
| «اتجاه الواجهة» | الأيقونات الاتجاهية بتتعكس، وأيقونات الميديا واللوجو لا | 🟢 | موجودة |
| «شكل الأرقام متثبّت» | شكل الأرقام متثبّت صراحة حسب البلد، وعليه اختبار | 🔵 | بتكمّل «الأرقام حسب البلد» |
| «خط واحد جوه التطبيق» | التطبيق جواه عيلة خط واحدة عربي ولاتيني بـ 3 أوزان بالكتير، مقصوصة على العربي وحروف الألماني، وعمرها ما بتتنزل وقت التشغيل | 🔵 | بتكمّل «السرعة والحجم» |
| «مقاسات الخط» | ارتفاع سطر العربي أعلى من اللاتيني عشان التشكيل ما يتقصّش | 🟡 | موجودة |

### AUD — الصوت (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «صيغة AAC mono» | باقات الصوت AAC-LC `.m4a` mono، والـ Opus عمره ما يتستخدم على iOS | 🟢 | بتغيّر «التعلم أوفلاين»، «السرعة والحجم» (قرار 1) |
| «just_audio وplayer للأصوات» | صوت الدرس بيشتغل بـ just_audio من ملفات محلية، وأصوات الصح والغلط من player تاني سريع | 🟡 | جديدة |
| «checksum للصوت» | كل باقة صوت ليها checksum بنتأكد منه بعد التنزيل، ومن غير `LockCachingAudioSource` | 🟡 | بتكمّل «التعلم أوفلاين» |
| «تجهيز الصوت الجاي» | الصوت اللي بعده بيتجهز قبل ما ييجي دوره | 🔵 | بتكمّل «السرعة والحجم» |
| «التسجيل بـ record» | التسجيل بـ record بصيغة PCM16 16kHz أو AAC بعد ما نتأكد من الصلاحية، والـ audio session بتبقى play-and-record وقت تمارين الكلام بس | 🟡 | بتكمّل «الصلاحية في وقتها»، «الصوت من غير بصمة» |
| «احترام الصامت» | الصوت اللي بيشتغل لوحده بيحترم إعداد «الصوت مقفول» وزرار الصامت في iOS | 🔵 | بتكمّل «الوضع الفاتح والإتاحة» |

### PRF — الأداء (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «القياس على أرخص موبايل» | الأداء بيتقاس في profile mode على أرخص موبايل مستهدف بس، مش في debug ولا على emulator | 🟢 | بتكمّل «السرعة والحجم» |
| «Vulkan وOpenGL» | قبل كل إصدار بنجرب على موبايل أندرويد 10+ شغال بـ Impeller-Vulkan، وموبايل بيرجع لـ OpenGL | 🟢 | جديدة |
| «16ms للـ frame» | كل frame بيتبني ويترسم في 16ms أو أقل (8ms على الشاشات 120Hz) | 🟢 | بتكمّل «السرعة والحجم» |
| «قوايم lazy» | كل قايمة طويلة بتتبني lazy بـ `ListView.builder` أو slivers | 🟢 | جديدة |
| «حركة من غير saveLayer» | الحركة بـ `AnimatedOpacity` و`borderRadius` بدل `Opacity` والـ clipping، ومن غير saveLayer، والجزء الثابت بيتبعت `child` | 🟢 | جديدة |
| «قياس حجم أي package» | أي package جديد بيتقاس بـ `--analyze-size` قبل ما يدخل، قصاد ميزانية 30–40MB | 🟢 | بتكمّل «السرعة والحجم» |
| «Rive بس» | Papo بيستخدم runtime حركة واحد بس (Rive 0.14 أو أحدث)، مش Rive وLottie مع بعض | 🟡 | بتغيّر «السرعة والحجم» |
| «محاذاة 16KB» | أي package native لازم يدعم محاذاة 16KB قبل ما يدخل | 🟢 | جديدة |
| «الشغل التقيل في isolate» | الشغل التقيل (JSON كبير، معالجة صوت) بيشتغل في isolate، عمره ما يشتغل على الـ UI thread | 🟡 | جديدة |
| «أول شاشة من الكاش» | أول شاشة عند فتح التطبيق من الصفر بتعرض بيانات من الكاش، وتهيئة الـ SDKs بتستنى لبعد أول frame | 🔵 | بتكمّل «السرعة والحجم» |

### OPS — الـ CI/CD والإصدار والمراقبة (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «بوابة الـ CI» | مفيش PR يتدمج إلا لما الـ analyze والـ format والاختبارات والـ golden diffs تعدّي في الـ CI | 🟡 | بتكمّل «تعريف التمام» |
| «flavors» | فيه flavors لـ dev وstaging وprod بـ applicationId مختلف لكل واحد، وبتتقري من `appFlavor` | 🟢 | جديدة |
| «إعدادات مش سرية بس» | `--dart-define-from-file` للإعدادات اللي مش سرية بس، لأن أي حاجة فيه بتتقري من التطبيق | 🟢 | جديدة |
| «CI على Linux» | الـ CI بتاع أندرويد على Linux، وmacOS لبناء iOS للإصدار بس | 🟡 | جديدة |
| «إصدار أندرويد على مراحل» | كل إصدار أندرويد بينزل على مراحل، وبيقف لو الـ crash قرّب من 1.09% أو الـ ANR قرّب من 0.47% | 🟢 / 🔵 | جديدة |
| «إصدار iOS على 7 أيام» | كل إصدار iOS بينزل بـ phased release على 7 أيام | 🟢 | جديدة |
| «Shorebird بحدود» | Shorebird لإصلاحات Dart اللي ما بتغيّرش غرض التطبيق بس، والمحتوى والأصول جاية من السيرفر | 🟡 | جديدة |
| «رفع الـ symbols» | الـ symbols بتاعة كل إصدار بتترفع للـ crash reporter أوتوماتيك من الـ CI | 🟢 | جديدة |
| «بوابة الـ crash» | الإصدار ما ينزلش إلا والجلسات اللي من غير crash 99.8% أو أكتر، والـ ANR تحت حد Google Play | 🟡 / 🔵 | بتكمّل «الرجوع ومعاه حراس» |
| «أسماء الأحداث» | كل حدث تحليلات اسمه object_action ومن غير بيانات شخصية | 🟡 | موجودة |

### SAF — الأمان والمتاجر (المجال موجود، الرقم الجاي 07)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «مفيش أسرار في التطبيق» | مفيش سر ولا مفتاح AI جوه التطبيق، وكل نداء AI بيعدّي من السيرفر | 🟢 | بتكمّل «ميزانية الـ AI» |
| «فحص Play Integrity» | طلبات الـ AI الحساسة بتتفحص بـ Play Integrity وApp Attest على السيرفر، بمستويات، وبنقيس الأول قبل ما نمنع | 🟢 | جديدة |
| «حصة أقل مش حظر» | الجهاز اللي ما بيطلعلوش verdict (زي اللي من غير GMS) بياخد حصة أقل، مش حظر | 🟡 | جديدة |
| «مفيش كشف root» | مفيش كشف root أو jailbreak على الموبايل، والاعتماد على فحص السيرفر | 🟡 | جديدة |
| «التوكنز في Keystore» | التوكنز متخزنة في Keystore وKeychain بس (flutter_secure_storage)، عمرها ما تتخزن في SharedPreferences | 🟡 | جديدة |
| «certificate pinning بحذر» | مفيش certificate pinning إلا ومعاه backup pin وطريقة آمنة للتحديث | 🔵 | جديدة |
| «أحدث API level» | Papo بيستهدف أحدث API level بيطلبه Google Play (API 36 من أول رفع) | 🟢 | جديدة (قرار 3) |
| «مسح الحساب» | مسح الحساب من التطبيق ومن صفحة ويب، وزرار بلاغ على كل رد من الـ AI | 🟢 | موجودة |
| «تصنيف العمر وData safety» | أسئلة تصنيف العمر في Apple (ومعاها الـ AI) وData safety في Play بيتحدّثوا مع كل ميزة بتجمع بيانات أو بتضيف AI | 🟢 | بتكمّل «Papo AI من 18 سنة» |
| «ملف خصوصية iOS» | نسخة iOS فيها `PrivacyInfo.xcprivacy` كامل بكل API محتاج سبب وكل SDK | 🟢 | جديدة |

### ACC — الإتاحة (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «حجم اللمس 48» | أي حاجة بتتلمس 48dp أو أكتر | 🟢 | موجودة |
| «مقاسات الخط» | النص بيكبر لـ 200% من غير ما حاجة تتقص | 🟡 | موجودة |
| «شكل الرد على الإجابة» | المعنى عمره ما يكون باللون لوحده | 🟡 | موجودة |
| «ممنوع العداد وبيع حماية السلسلة» | مفيش وقت محدد ولا عداد تنازلي على أي تمرين | 🟢 | موجودة |
| «الألماني بلغة de» | كل نص ألماني جوه الواجهة متعلّم بلغة de (LocaleSpan أو accessibilityLanguage)، عشان قارئ الشاشة ينطقه ألماني | 🟡 | بتكمّل «اتجاه الواجهة» |
| «اختيار التباعد» | التطبيق بيدّي اختيار تباعد للحروف والكلمات والسطور بدل «خط الديسلكسيا» | 🟢 | جديدة |
| «دخول من غير باسورد» | الدخول من غير اختبار ذاكرة: passkey أو Google/Apple أو لينك، واللصق مسموح في الكود | 🟢 | جديدة |
| «صوت للتعليمات» | كل تعليمات التمرين ليها صوت، عشان الكبار واللي قرايتهم ضعيفة | 🔵 | بتكمّل «المسموع يظهر مكتوب» |
| «تجربة TalkBack وVoiceOver» | كل شاشة بتتجرب بـ TalkBack وVoiceOver بالعربي على Samsung وXiaomi وiPhone قبل ما تتحسب خلصانة | 🔵 | بتكمّل «تعريف التمام» |

### CRF — الإتقان والإحساس بالجودة (جديد)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «3 أنماط اهتزاز» | الاهتزاز بـ 3 أنماط نظام بس (اختيار، صح، غلط ناعم)، وقصير، وليه مفتاح لوحده بعيد عن الصوت | 🟢 | بتكمّل «شكل الرد على الإجابة»، «الوضع الفاتح والإتاحة» |
| «الكلام من غير صوت غلط» | مفيش اهتزاز غلط ولا صوت غلط في تمارين الكلام | 🔵 | بتكمّل «الكلام من غير X أحمر» |
| «الدرس من غير تحميل» | الدرس عمره ما يظهر فيه تحميل، كل حاجة بتتجهز قبله | 🟡 | بتكمّل «السرعة والحجم» |
| «شريط تنزيل حقيقي» | الـ skeleton بيظهر في أول تحميل للصفحة بس، والتنزيلات ليها شريط بنسبة حقيقية، والرفع ليه زرار إلغاء | 🟡 | جديدة |
| «كل حالة مكتوبة» | كل حالة فاضية أو غلط أو أوفلاين مكتوبة، وفيها الخطوة الجاية | 🔵 | بتكمّل «تعريف التمام»، «التصحيح بيقول الخطوة الجاية» |
| «حد للكاش» | كاش الصوت والتنزيلات ليه حد أقصى، والمتعلم يشوف المساحة اللي التطبيق واخدها ويقدر يمسحها | 🟡 | بتكمّل «السرعة والحجم» |
| «مدد الحركة» / «احتفال قصير» | الحركة قصيرة وبتحترم «تقليل الحركة»، والاحتفال 1.5 ثانية بالكتير | 🟢 | موجودة |

### الاحتفاظ (جوه مجالات موجودة)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «أول جلسة زي وعد المتجر» | أول جلسة بتدّي بالظبط اللي كلام المتجر وعد بيه (مسار الامتحان، والشرح بالعربي) | 🟢 | بتكمّل «أول درس قبل الحساب»، «أول قيمة في 90 ثانية» |
| «السؤال عن ميعاد الامتحان» | التهيئة بتسأل عن ميعاد الامتحان عشان يبقى فيه سبب للرجوع بعدين | 🟡 | بتكمّل «محطة لكل مستوى»، «5 أسئلة بالكتير» |
| «إشارات تقدم بتتغير» | إشارات التقدم بتغيّر شكلها مع الوقت (محطة، وبعدين «أقدر أعمل»، وبعدين امتحان تجريبي)، مش نفس عداد الـ XP | 🟡 | بتكمّل «محطات قريبة باينة»، «فتور A2 وB1»، «مؤشر الجاهزية» |
| «الاحتفاظ لكل مصدر» | الاحتفاظ في D1 وD7 وD30 وD90 بيتقاس لكل مصدر تنزيل لوحده (عضوي قصاد مدفوع) | 🟢 | بتكمّل «الرجوع ومعاه حراس» |
| «Papo AI بيفتكرك» | Papo AI بيفتكر المتعلم، والذاكرة دي سبب أساسي للرجوع | 🟡 | موجودة |
| «تذكير واحد في اليوم» / «تقليل الإشعارات المتجاهلة» | الإشعارات بتقل لما المتعلم يتجاهلها، لأن كترتها سبب للحذف | 🟡 | موجودة |

### NTF — رسايل الرجوع (المجال موجود، الرقم الجاي 07)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «مواعيد رسايل الرجوع» | رسايل الرجوع بتتبعت في بدايات طبيعية: أول الأسبوع (السبت أو الأحد)، وأول الشهر، وقبل ميعاد الامتحان | 🟡 | بتكمّل «تقليل الإشعارات المتجاهلة»، «رجوع اللي غاب» |
| «سكوت بعد 30 يوم» | بعد 30 يوم سكوت تام، إلا تذكير ميعاد امتحان طلبه المتعلم بنفسه | 🔵 | بتكمّل «تقليل الإشعارات المتجاهلة» |
| «إشعارات من غير ذنب» / «رجوع اللي غاب» / «سلسلة بتسامح» | رسالة الرجوع من غير ذنب ولا «خسرت السلسلة»، وفيها خطوة صغيرة من مكان ما وقف | 🟢 | موجودة |

### BIZ — الربح والدفع والإحالة والتقييم (المجال موجود، الرقم الجاي 08)
| الرقم | القاعدة | الدليل | الحالة |
|---|---|---|---|
| «توقيت عرض Plus» | عرض Plus بيظهر بعد أول لحظة قيمة مش عند التثبيت، ودايمًا فيه زرار قفل | 🟡 | بتكمّل «شكل التسعير»، «ممنوع العداد وبيع حماية السلسلة» |
| «التجربة المجانية» | التجربة المجانية الافتراضية 7 أيام على السنوي، والـ 14 يوم كتجربة A/B بس | 🔵 | بتكمّل «شكل التسعير» |
| «صفحة السعر واضحة» | صفحة السعر فيها المبلغ الكلي وتاريخ التحصيل جنب السعر الشهري، وتاريخ نهاية التجربة مكتوب بكلام واضح | 🟡 | بتكمّل «السعر ظاهر وثابت»، «الثقة في الدفع» |
| «باقة الامتحان من غير تجديد» | باقة الامتحان شرا لمدة محددة من غير تجديد تلقائي | 🔵 | بتكمّل «شكل التسعير» |
| «إيقاف مؤقت بدل الإلغاء» | الإلغاء بيعرض إيقاف مؤقت من شهر لـ 3 شهور كبديل، من غير ما يعطّل الإلغاء بلمسة | 🟡 | بتكمّل «الثقة في الدفع» |
| «فوترة المتجر جوه التطبيق» | الاشتراك جوه التطبيق في مصر والسعودية بفوترة المتجر بس، والدفع المحلي على الويب بس | 🟢 ⚖️ | بتغيّر «طرق الدفع» (قرار 4هـ) |
| «سعر مصر» | سعر مصر بيتحدد قصاد سعر Duolingo المحلي، مش بالتحويل من الدولار | 🔵 | بتكمّل «شكل التسعير» (تعارض مع حسبة «ميزانية الـ AI») |
| «مفيش تقسيط» | مفيش تقسيط (BNPL) على الاشتراكات | 🔵 | جديدة |
| «الدعوات» | مكافأة الدعوة بتتحسب لما الصاحب يخلّص أول درس، والاتنين ياخدوا نفس الحاجة | 🟡 | موجودة |
| «المشاركة من غير مكافأة» | المشاركة نفسها ملهاش مكافأة، والكارت شايل إنجاز حقيقي ورايح واتساب الأول، ومفيش ترتيب لأكتر ناس بيدعوا | 🟡 | بتكمّل «كروت المشاركة»، «الجواهر على تعلّم حقيقي» |
| «لينكات على دومينا» | لينكات Papo على دومين بتاعنا بـ App Links وUniversal Links، مش Firebase Dynamic Links | 🟢 | بتكمّل «كروت المشاركة» |
| «طلب التقييم بعد نجاح» | طلب التقييم بالنافذة الأصلية بس، بعد نجاح حقيقي، من غير سؤال قبلها ولا زرار ولا فلترة للمبسوطين | 🟢 | جديدة |
| «التقييم مرة في الشهر» | طلب التقييم مرة في الشهر بالكتير، وعمره ما ييجي بعد غلطة أو دفع | 🔵 | جديدة |
| «الرد على التقييمات الوحشة» | بنرد على كل تقييم من 1 لـ 3 نجوم في 48 ساعة، بلهجة صاحبه وبخطوة واضحة | 🟢 / 🔵 | جديدة |

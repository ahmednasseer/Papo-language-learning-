# Recon map: Duolingo (Android) → تطبيق تعلم الألمانية للعرب
> اسم التطبيق: **Papo** — والشخصية الرئيسية ببغان اسمه Papo (Rive). المواصفات في `rive/characters.md`.

Scope: حلقة التعلم الأساسية فقط — تسجيل/دخول، التهيئة، مسار الوحدات، الدروس بأنواع تمارينها، السلسلة اليومية (streak) والـ XP، المراجعة، الدوري الأسبوعي، الملف الشخصي والإعدادات، الخروج. لغة واحدة: الألمانية لمتحدثي العربية.
For: منتج المستخدم الخاص (تطبيق Android أولاً) لمتحدثي العربية اللي عايزين يتعلموا ألماني (سفر، دراسة، شغل، امتحانات Goethe A1–B1).
Date: 2026-11-22

> قاعدة: بنعيد بناء **الوظائف وأنماط الـ UX** بس. لا لوجو، لا البومة، لا الألوان الخضراء المميزة، لا أسماء الشخصيات، لا نصوص الدروس. كل الشخصيات أصلية ومتصممة في Rive.

## Sources

| # | source | URL | notes |
| --- | --- | --- | --- |
| 1 | Google Play listing | https://play.google.com/store/apps/details?id=com.duolingo | الوصف، الميزات المعلنة (دروس قصيرة، speaking/listening/reading/writing، leagues، streak، Super/Max)، المراجعات |
| 2 | Play reviews (عامة) | نفس الرابط | شكاوى حديثة: "نقطة طاقة لكل سؤال"، حذف شروحات القواعد (grammar tips)، ترتيب الدروس غير منطقي |
| 3 | Help center | https://support.duolingo.com | streak freeze، الدوريات، الـ XP، الإعدادات (للرجوع وقت التفاصيل) |
| 4 | Web app | https://www.duolingo.com | نفس الحلقة على الويب |
| 5 | حساب المستخدم | — | لم يُستخدم بعد. لو عندك حساب، ممكن تفتحه وأنت موجود ونقرأ الشاشات سوا |

لم تُحفظ لقطات شاشة في `replica/screens/` بعد — التصميمات كلها أصلية ومش منقولة من لقطات.

## Core loop

افتح التطبيق ← اختار الدرس التالي في المسار ← حل 10–15 تمرين قصير ← خد XP وكمّل السلسلة اليومية ← ارجع بكرة.

## Screens

| ID | screen | how to reach | purpose | key components | states |
| --- | --- | --- | --- | --- | --- |
| S01 | Splash | فتح التطبيق | تحميل + الشخصية | mascot (Rive idle) | loading |
| S02 | Welcome | بعد splash لزائر | ابدأ / عندي حساب | Button primary/secondary, mascot wave | default |
| S03 | Onboarding: الهدف | ابدأ | ليه بتتعلم ألماني | OptionCard list, ProgressBar | none selected, selected |
| S04 | Onboarding: المستوى | بعد S03 | مبتدئ أو اختبار تحديد مستوى | OptionCard | selected |
| S05 | Onboarding: الهدف اليومي | بعد S04 | 5/10/15/20 دقيقة | OptionCard, mascot speech | selected |
| S06 | إنشاء حساب | بعد S05 أو من S07 | حفظ التقدم | TextField, Google button, Button | empty, filled, error (إيميل مستخدم), loading |
| S07 | تسجيل الدخول | "عندي حساب" | دخول | TextField, password toggle, Google | empty, error, loading |
| S08 | نسيت كلمة السر | من S07 | إرسال رابط | TextField, Toast | sent, error |
| S09 | الرئيسية (المسار) | بعد الدخول، tab 1 | مسار الوحدات والدروس | TopStats bar, UnitHeader, PathNode, BottomNav | locked, current, done, chest |
| S10 | دليل الوحدة / القواعد | زر "📖" في UnitHeader | شرح القواعد بالعربي (نقطة تفوق) | GrammarCard, audio chip, table | default |
| S11 | تمرين: اختيار بالصور | داخل الدرس | معنى كلمة | ImageChoiceCard x4, CheckButton | none, selected, correct, wrong |
| S12 | تمرين: ترجمة بالكلمات | داخل الدرس | ترتيب جملة | WordChip bank, answer line | empty, partial, filled |
| S13 | تمرين: استماع | داخل الدرس | اكتب اللي سمعته | AudioButton (normal/slow), TextArea | empty, typing |
| S14 | تمرين: نطق | داخل الدرس | قول الجملة | Mic button, waveform | idle, listening, result, mic denied |
| S15 | تمرين: توصيل أزواج | داخل الدرس | ربط كلمات | PairTile grid | selected, matched, wrong |
| S16 | شريط النتيجة | بعد "تحقق" | صح/غلط + الإجابة الصحيحة + سبب القاعدة | FeedbackSheet | correct, wrong |
| S17 | نهاية الدرس | آخر تمرين | XP، الدقة، الوقت | StatTile x3, mascot celebrate | perfect, normal |
| S18 | احتفال السلسلة | بعد أول درس في اليوم | streak +1 | StreakCounter, week dots | day 1, milestone |
| S19 | التدريب | tab 2 | مراجعة الأخطاء والكلمات الضعيفة | PracticeCard list | empty (مفيش أخطاء), filled |
| S20 | قاموسي | من S19 | كل الكلمات اللي اتعلمتها | SearchField, WordRow (der/die/das ملوّنة) | empty, filled, search no results |
| S21 | الدوري | tab 3 | ترتيب أسبوعي بالـ XP | LeagueBadge, RankRow, promotion zones | before first lesson (locked), active |
| S22 | التحديات اليومية | tab 4 | 3 مهام يومية | QuestCard + progress | in progress, done |
| S23 | الملف الشخصي | tab 5 | إحصائيات، إنجازات، أصدقاء | Avatar, StatTile, AchievementBadge | own |
| S24 | الاشتراك المميز | من الأعلى أو S23 | خطة Plus | PlanCard, feature list | monthly/yearly selected |
| S25 | الإعدادات | ⚙ في S23 | حساب، تذكيرات، صوت، مظهر | SettingsRow, Toggle | default |
| S26 | تأكيد الخروج | "تسجيل الخروج" في S25 | تأكيد | Dialog | default |
| S27 | خرجت بنجاح | بعد S26 | رجوع لـ Welcome | mascot wave bye | default |
| S28 | قائمة القصص | P5 · من المسار | حوارات قصيرة لكل وحدة | StoryCard (متاحة/مقفولة/خلصت) | available, locked, done |
| S29 | مشغّل القصة | S28 | حوار لينا وكريم سطر سطر + أسئلة فهم | DialogueLine (راوي/لينا/كريم)، ترجمة عند الطلب، QuestionCard، Dialog خروج | line, question wrong/right, quit confirm |
| S30 | نهاية القصة | آخر سطر | XP + كلمات جديدة | StatTile، WordChip | default |
| S31 | تفاصيل السلسلة | P6 · من أيقونة النار | تقويم الشهر + التجميد + الوسام الجاي | CalendarGrid (ذاكرت/تجميد/فوّت/النهارده)، FreezeCard | default |
| S32 | المتجر | P6 · من رصيد الجواهر | شرا تجميد / ضعف XP / إصلاح | ShopItem، PriceButton، ConfirmSheet، Toast | enough, not enough, maxed, active timer |
| S33 | صندوق المكافأة | P6 · عقدة صندوق في المسار | فتح صندوق كل 5 دروس | Chest (مقفول/بيتهز/مفتوح)، Reward | closed, opening, open, claimed |
| S34 | الأصدقاء | P7 · من حسابي | متابعة + بحث + دعوة | SearchField، FriendRow، FollowButton | following, suggested, search no results |
| S35 | ملف صديق | S34 | إحصائياته ومقارنة الأسبوع + تشجيع | Avatar، StatTile x3، CompareBars | following / not, cheered |
| S36 | الأوسمة | P7 | كل الأوسمة ومستواها | BadgeHex، progress، detail sheet | locked, in progress, earned |
| S37 | الإشعارات | P7 | سلسلة في خطر، الدوري، متابعين، تشجيع | NotificationRow، follow-back | unread, read, empty |
| S38 | مقدمة اختبار المستوى | P8 · من S04 أو المسار | تبدأ من الأول ولا تختبر | Button x3، mascot | default |
| S39 | اختبار المستوى | S38 | 6 أسئلة A1→B1 + "مش عارف" | OptionCard (a/b/c)، ProgressBar | none selected, selected |
| S40 | نتيجة المستوى | آخر سؤال | المستوى ومنين تبدأ | LevelPill | A1 unit 1, A1 unit 3, A2, B1 |
| S41 | خطة Goethe | P8 | الجاهزية لكل جزء + موعد الامتحان | LevelToggle، Stepper، ModuleRow | A1/A2/B1 |
| S42 | امتحان تجريبي Hören | S41 | سؤال استماع بتوقيت وسماع مرتين | Timer، AudioButton (limit 2)، OptionCard، explanation | running, time low, submitted right/wrong |

## Flows

```
F01 زائر جديد يبدأ أول درس
    S01 -> S02 -> S03 -> S04 -> S05 -> S11..S15 (درس أول بدون حساب) -> S17 -> S06 -> S18 -> S09
    happy path taps: ~22 (منهم 12 داخل الدرس)
    edge: خروج من الدرس في النص (تأكيد "هتخسر التقدم")، مفيش نت، الميكروفون مرفوض

F02 مستخدم راجع يسجل دخول
    S02 -> S07 -> S09
    happy path taps: 4
    edge: باسورد غلط، حساب Google، نسي الباسورد (S08)

F03 درس يومي
    S09 -> (S10 اختياري) -> S11..S16 -> S17 -> S18 -> S09
    happy path taps: ~15
    edge: كل الإجابات غلط (لا نقفل المستخدم — نعيد الأسئلة الغلط في آخر الدرس)

F04 مراجعة الأخطاء
    S09 -> S19 -> S11..S16 -> S17

F05 متابعة الدوري والتحديات
    S09 -> S21 / S22

F06 تعديل الإعدادات والخروج
    S09 -> S23 -> S25 -> S26 -> S27 -> S02
    happy path taps: 4
```

F07 قراءة قصة
    S09 -> S28 -> S29 (10 خطوات منهم سؤالين) -> S30 -> S09
    edge: إجابة غلط (يعيد السؤال من غير عقاب)، خروج في النص (تأكيد)
F08 حماية السلسلة
    S09 -> S31 -> S32 -> تأكيد -> S31
    edge: الرصيد مش كفاية، التجميد مكتمل 2/2
F09 مستخدم عارف ألماني
    S04 -> S38 -> S39 x6 -> S40 -> S09 (أو S41)
F10 تحضير Goethe
    S41 -> S42 -> S41 (الجاهزية بتزيد)
F11 اجتماعي
    S23 -> S34 -> S35 (تابع/شجّع) ; S37 follow-back ; S36 وسام "اجتماعي" عند 5 متابعات

## Design status (2026-11-22)
الكانفس: https://claude.ai/artifact/FJ5pSnDayfq3eWJWJT85tn — 8 صفحات تفاعلية (P1–P8) بتغطي S01–S42.
P1 S01–S08 · P2 S09–S18 · P3 S19–S22 · P4 S23–S27 · P5 S28–S30 · P6 S31–S33 · P7 S34–S37 · P8 S38–S42.
الروابط: S04 "عارف شوية" ← S38 · علم ألمانيا في S09 ← P8 · النار والجواهر في S09 ← P6 · تدريب S19 ← القصص P5 وGoethe P8 · حسابي S23 ← الجرس والأصدقاء والأوسمة P7.

أرقام مشتركة بين الصفحات (localStorage `papo.shared.v1`): الجواهر (P2، P6)، السلسلة (P2، P4، P6)، XP الكلي (P2، P4، P5)، التجميد (P6)، الإشعارات المقروءة والممسوحة (P4، P7). زرار "صفّر أرقام التجربة" في إعدادات P4.

البار اللي تحت (5 تابات): الرئيسية P2 · تدريب P3 · Papo AI P9 (في النص) · الدوري P3 (فيه تبويب التحديات) · حسابي P4. مش في البار: المتجر والسلسلة (عدادات الرئيسية ← P6)، الإشعارات والأصدقاء والأوسمة (حسابي ← P7)، القصص وGoethe (تدريب ← P5 وP8)، الإعدادات (حسابي). التفاصيل في لوحة A-Map على الكانفس.

حصص لايف (ميزة جديدة مش في دولينجو): البار بقى الرئيسية · تدريب · Papo AI · لايف P10 · حسابي، والدوري والتحديات بقوا كارت في تدريب. P10 للطالب: الحصص والحجز بالجواهر، وغرفة الحصة (المنصة، رفع الإيد، السبورة، تحدي الفريقين، الشكر بالجواهر)، وشاشة النهاية. P11 للمدرس: الجدول وحصة جديدة، والتجهيز قبل البث، والتحكم وقت البث، والملخص.

## Components

| component | variants | states | used on |
| --- | --- | --- | --- |
| Button | primary, secondary, ghost, danger, google | default, pressed, disabled, loading | all |
| TextField | text, email, password | empty, focus, filled, error | S06 S07 S08 S20 |
| OptionCard | icon+text, radio | default, selected | S03 S04 S05 S24 |
| ProgressBar | lesson, onboarding, quest | 0–100% | S03–S05 S11–S15 S22 |
| TopStats | streak, XP/gems, hearts-free | default | S09 S19 S21 |
| PathNode | lesson, review, chest, test | locked, current, done | S09 |
| UnitHeader | per-unit color | default | S09 |
| WordChip | bank, placed | default, used | S12 |
| ImageChoiceCard | — | default, selected, correct, wrong | S11 |
| PairTile | de, ar | default, selected, matched, wrong | S15 |
| FeedbackSheet | correct, wrong | — | S16 |
| StatTile | xp, accuracy, time, streak | — | S17 S23 |
| RankRow | promote, stay, demote, me | — | S21 |
| QuestCard | — | in progress, done | S22 |
| ArticleTag | der (أزرق), die (أحمر/برتقالي), das (أخضر مزرق) + شكل مختلف | — | S10 S20 |
| BottomNav | 5 tabs | active | S09 S19 S21 S22 S23 |
| Dialog | confirm, danger | — | S26 |
| Mascot (Rive) | Papo (ببغان) + Lena + Karim | idle, talk, happy, sad, think, celebrate, wave | everywhere |

## Inferred data model

```
User          id, email, display_name, avatar, native_lang('ar'), created_at, daily_goal_minutes, reason, reminder_time
              evidence: S03 S05 S06 S25 | confidence: high
Course        id, from_lang('ar'), to_lang('de'), title | high
Unit          id, course_id, order, title, cefr_level(A1..B1), color, grammar_guide(md) | high (guide = إضافة مننا)
Lesson        id, unit_id, order, type(lesson|review|test|chest) | high
Exercise      id, lesson_id, kind(image_choice|translate_bank|listen_type|speak|match_pairs),
              prompt, answer, accept_variants(json), audio_url, image, grammar_ref | high
Word          id, course_id, lemma, article(der|die|das|null), plural, ar_meaning, audio_url | high
UserLessonProgress  user_id, lesson_id, completed_at, xp, accuracy, duration_s | high
UserWord      user_id, word_id, strength(0..1), last_seen, next_review_at (spaced repetition) | medium
Mistake       user_id, exercise_id, answer_given, created_at | medium
Streak        user_id, current, longest, last_active_date, freezes | high
League        id, tier(1..10), week_start ; LeagueMember league_id, user_id, xp_week | high
Quest         id, kind, target ; UserQuest user_id, quest_id, date, progress | medium
Achievement   id, kind, threshold ; UserAchievement | medium
Subscription  user_id, plan(monthly|yearly), status, renews_at, store('google_play') | high
```

Relationships: Course 1-n Unit 1-n Lesson 1-n Exercise; User 1-n UserLessonProgress; User n-n Word (UserWord); League 1-n LeagueMember; User 1-1 Streak.

## Feature matrix

See `features.csv`. Must: 22, should: 13, could: 11, skip: 6.

## Out of scope (cannot or should not be cloned)

- البراند والشخصيات والأصوات والرسومات والنصوص بتاعتهم — كلها هتبقى أصلية.
- محتوى الكورس نفسه (الجمل والتمارين) — هنكتب منهج ألماني A1–B1 بتاعنا.
- شبكة المستخدمين (الدوري والأصدقاء بيحتاجوا مستخدمين حقيقيين — هنبدأ بدوري بأرقام قليلة).
- كورسات Math/Music/Chess، ومكالمة الفيديو بالـ AI (Max) — خارج النطاق دلوقتي.
- نظام "الطاقة لكل سؤال" — مش هننسخه عن قصد؛ ده أكتر حاجة الناس بتشتكي منها.

## Size

Screens 42، flows 11، entities 14. Hard parts: (1) التعرف على النطق بالألماني (speech-to-text + تقييم)، (2) تحريك الشخصيات بـ Rive وربطها بحالات الدرس، (3) كتابة المحتوى نفسه (منهج + صوت لكل جملة) + التكرار المتباعد. Size: **L** (ربع سنة) لـ MVP بوحدتين محتوى؛ المحتوى الكامل A1–B1 شغل مستمر.

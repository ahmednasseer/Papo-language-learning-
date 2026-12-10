// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Papo';

  @override
  String homeUnitLabel(int unit, String level) {
    return 'الوحدة $unit · $level';
  }

  @override
  String homeLessonsDone(int done, int total) {
    return '$done من $total دروس';
  }

  @override
  String get homeNodeStart => 'ابدأ';

  @override
  String homeNodeDone(int number) {
    return 'درس $number، خلص. دوس تعيده';
  }

  @override
  String homeNodeCurrent(int number) {
    return 'درس $number، ابدأ';
  }

  @override
  String homeNodeLocked(int number) {
    return 'درس $number، بيتفتح بعد الدرس اللي قبله';
  }

  @override
  String homeNodeSoon(int number) {
    return 'درس $number، جاي قريب';
  }

  @override
  String homeChest(int gems, int freezes) {
    return 'صندوق الوحدة: $gems جوهرة و$freezes تجميدة. بيتفتح لما تخلص الوحدة';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'السلسلة: $count يوم',
      many: 'السلسلة: $count يوم',
      few: 'السلسلة: $count أيام',
      two: 'السلسلة: يومين',
      one: 'السلسلة: يوم واحد',
      zero: 'السلسلة: ولا يوم لسه',
    );
    return '$_temp0';
  }

  @override
  String gemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جوهرة',
      many: '$count جوهرة',
      few: '$count جواهر',
      two: 'جوهرتين',
      one: 'جوهرة واحدة',
      zero: 'مفيش جواهر لسه',
    );
    return '$_temp0';
  }

  @override
  String xpCount(String count) {
    return '$count XP';
  }

  @override
  String get pendingSync => 'لسه بيتأكد';

  @override
  String get lessonClose => 'اخرج من الدرس';

  @override
  String lessonProgress(int done, int total) {
    return 'خلصت $done من $total';
  }

  @override
  String get lessonRetryBadge => 'سؤال غلطت فيه قبل كده';

  @override
  String get exPickImageTitle => 'اختر الصورة الصحيحة';

  @override
  String get exWordBankTitle => 'ترجم هذه الجملة';

  @override
  String get exWordBankEmpty => 'اضغط على الكلمات بالأسفل لتكوين الجملة';

  @override
  String exWordBankRemove(String word) {
    return 'شيل $word';
  }

  @override
  String get exListenTitle => 'اكتب ما تسمعه';

  @override
  String get exListenPlay => 'اسمع';

  @override
  String get exListenSlow => 'بطيء';

  @override
  String get exListenField => 'إجابتك بالألمانية';

  @override
  String get exListenCantHear => 'مش قادر أسمع دلوقتي';

  @override
  String get exListenWritten => 'اكتب هذه الجملة:';

  @override
  String get exListenAudioMissing =>
      'لم يُحمَّل صوت هذا الدرس بعد، فاقرأ الجملة واكتبها.';

  @override
  String get check => 'تحقّق';

  @override
  String get continueAction => 'متابعة';

  @override
  String get tryAgain => 'جرّب تاني';

  @override
  String get fbCorrectTitle => 'برافو! إجابة صح';

  @override
  String get fbCorrectMeaning => 'معناها:';

  @override
  String get fbHintTitle => 'مش مظبوطة لسه';

  @override
  String get fbHintLabel => 'تلميح:';

  @override
  String get fbNearMissTitle => 'قرّبت أوي!';

  @override
  String get fbNearMissBody => 'فيه حرف واحد مختلف. بص على الكلمة تاني وصلّحه.';

  @override
  String lessonInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صح ورا بعض',
      many: '$count صح ورا بعض',
      few: '$count صح ورا بعض',
      two: 'صحّين ورا بعض',
      one: 'صح واحدة',
      zero: 'لسه مفيش صح ورا بعض',
    );
    return '$_temp0';
  }

  @override
  String get doneNextTalkTitle => 'اتكلم مع Papo عن اللي اتعلمته';

  @override
  String get doneNextTalkBody =>
      'جرّب الكلمات الجديدة في كلام حقيقي، وPapo بيصحح غلطة واحدة في المرة.';

  @override
  String get doneNextLiveTitle => 'حصة لايف مع مدرّس';

  @override
  String get doneNextLiveBody => '6 متعلمين بالكتير، والمدرّس عارف غلطاتك.';

  @override
  String get fbRevealTitle => 'قربت جداً!';

  @override
  String get fbRevealAnswer => 'الإجابة الصح:';

  @override
  String get fbWhy => 'ليه؟';

  @override
  String get fbNextTime => 'المرة الجاية:';

  @override
  String get fbComesBack => 'هنرجعله تاني في آخر الدرس.';

  @override
  String get quitTitle => 'تحب توقف هنا؟';

  @override
  String quitBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضلك $count سؤال. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.',
      many: 'فاضلك $count سؤال. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.',
      few: 'فاضلك $count أسئلة. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.',
      two: 'فاضلك سؤالين. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.',
      one: 'فاضلك سؤال واحد. تقدر تكمّله دلوقتي أو في أي وقت تاني.',
      zero: 'خلصت كل الأسئلة.',
    );
    return '$_temp0';
  }

  @override
  String get quitContinue => 'كمّل الدرس';

  @override
  String get quitExit => 'اخرج';

  @override
  String doneTitle(String perfect) {
    String _temp0 = intl.Intl.selectLogic(perfect, {
      'true': 'خلصت الدرس من غير ولا غلطة!',
      'other': 'خلصت الدرس!',
    });
    return '$_temp0';
  }

  @override
  String doneCanNow(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'female': 'بقيتي تقدري:',
      'male': 'بقيت تقدر:',
      'other': 'بقيت تقدر:',
    });
    return '$_temp0';
  }

  @override
  String doneXp(int xp) {
    return '+$xp XP';
  }

  @override
  String doneWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count كلمة تقدر تستخدمها',
      many: '+$count كلمة تقدر تستخدمها',
      few: '+$count كلمات تقدر تستخدمها',
      two: '+كلمتين تقدر تستخدمهم',
      one: '+كلمة واحدة تقدر تستخدمها',
      zero: 'مفيش كلمات جديدة',
    );
    return '$_temp0';
  }

  @override
  String get donePendingNote => 'الـ XP والسلسلة بيتأكدوا أول ما يبقى فيه نت.';

  @override
  String get doneOk => 'تمام';

  @override
  String get failureStorage =>
      'تعذّر الحفظ على الهاتف الآن. أغلق التطبيق وافتحه مجددًا، وتقدّمك السابق محفوظ.';

  @override
  String get failureContent => 'هذا الدرس غير موجود على هاتفك بعد.';

  @override
  String get failureOffline =>
      'لا يوجد اتصال بالإنترنت الآن. الدروس تعمل دون إنترنت.';

  @override
  String get failureAudio => 'لم يُحمَّل الصوت بعد.';

  @override
  String get failureUnexpected =>
      'حدث خطأ غير متوقع من جهتنا، وليس منك. حاول مرة أخرى.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get backHome => 'العودة إلى الرئيسية';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabPractice => 'تدريب';

  @override
  String get tabAi => 'Papo AI';

  @override
  String get tabLive => 'لايف';

  @override
  String get tabMe => 'حسابي';

  @override
  String get homeCourseLabel => 'الكورس: ألماني. المستوى وتحضير Goethe';

  @override
  String get plusTitle => 'Papo Plus';

  @override
  String homeLevelPercent(int percent, String level) {
    return '$percent% من طريقك لـ $level';
  }

  @override
  String homeLevelUnderOne(String level) {
    return 'أول خطوة في طريقك لـ $level';
  }

  @override
  String homeTodayMinutes(int done, int goal) {
    return 'النهارده $done من $goal دقايق';
  }

  @override
  String homeGuide(int unit) {
    return 'دليل الوحدة $unit';
  }

  @override
  String get homeGrammarLabel => 'درس قواعد:';

  @override
  String homeGrammarWhy(int minutes) {
    return '$minutes دقايق · ليه بنقول Ich bin müde';
  }

  @override
  String get homeGrammarDone => 'خلصته · اتضاف لـ«قواعدي»';

  @override
  String homeGrammarCard(String title, int minutes) {
    return 'درس قواعد $title، $minutes دقايق';
  }

  @override
  String get homeNextOpen => 'اتفتحت!';

  @override
  String get homeNextLocked => 'بتتفتح بعد الوحدة دي';

  @override
  String homeChestReady(int gems, int freezes) {
    return 'صندوق الوحدة جاهز: $gems جوهرة و$freezes تجميدة. دوس تفتحه';
  }

  @override
  String homeChestReward(int gems, int freezes) {
    return '$gems جوهرة + $freezes تجميدة';
  }

  @override
  String lessonPlayLine(String meaning) {
    return 'اسمع: $meaning';
  }

  @override
  String get lessonRuleLabel => 'القاعدة';

  @override
  String get lessonGotIt => 'فهمت، كمّل';

  @override
  String get lessonLetsPractice => 'يلا نتمرن';

  @override
  String get reviewNothingDue =>
      'مفيش كلمات محتاجة مراجعة دلوقتي. كلماتك ثابتة، وهترجعلك لما ييجي ميعادها.';

  @override
  String get exSpeakTitle => 'أجب بصوتك';

  @override
  String exSpeakPlayPrompt(String meaning) {
    return 'اسمع سؤال Papo: $meaning';
  }

  @override
  String exSpeakPromptMeaning(String meaning) {
    return '$meaning (دوس تسمع)';
  }

  @override
  String get exSpeakSay => 'قول:';

  @override
  String get exSpeakHearModel => 'اسمع الجملة';

  @override
  String get exSpeakMicWhy => 'محتاجين الميكروفون علشان نسمع نطقك';

  @override
  String get exSpeakReassure =>
      'الغلط هنا طبيعي ومفيد، ومحدش سامعك غيري. صوتك بيتحفظ على موبايلك بس.';

  @override
  String get exSpeakMicAllow => 'تمام، افتح الميكروفون';

  @override
  String get exSpeakMicLater => 'بعدين';

  @override
  String get exSpeakSilentHelp =>
      'من غير ميكروفون: اسمع الجملة وقولها في سرّك، وبعدين دوس.';

  @override
  String get exSpeakHearSentence => 'اسمع الجملة';

  @override
  String get exSpeakSaidIt => 'قلتها';

  @override
  String get exSpeakRecord => 'سجّل صوتك';

  @override
  String get exSpeakStop => 'وقّف التسجيل';

  @override
  String get exSpeakRecording => 'بسمعك… دوس تاني لما تخلص';

  @override
  String get exSpeakTapToTalk => 'دوس على المايك وقول الجملة';

  @override
  String get exMatchTitle => 'صِل كل كلمة بمعناها';

  @override
  String get fbPracticeTitle => 'حلو! كمّل كده';

  @override
  String get fbPracticeModel => 'الجملة:';

  @override
  String get failureContentCorrupt =>
      'في ملف الدروس مشكلة، فلم نستخدمه. سيُحمَّل من جديد عند الاتصال بالإنترنت.';

  @override
  String get failurePermission =>
      'نحتاج إذنك لهذه الخطوة. يمكنك منحه من إعدادات الهاتف في أي وقت.';

  @override
  String get failureSignInCancelled =>
      'لم يكتمل الدخول، ولا مشكلة. يمكنك المتابعة دون حساب وحفظ تقدّمك لاحقًا.';

  @override
  String get failureSignIn =>
      'تعذّر الدخول الآن. جرّب طريقة أخرى أو بعد قليل، وتقدّمك محفوظ على هاتفك.';

  @override
  String get papoName => 'Papo، جرو الديب اللي بيعلمك ألماني';

  @override
  String onbStep(int step, int total) {
    return 'خطوة $step من $total';
  }

  @override
  String get onbHello => 'أنا بابو، وهعلمك ألماني';

  @override
  String get onbPitchTitle => 'اتعلم ألماني في 10 دقايق في اليوم';

  @override
  String get onbPitchBody =>
      'دروس قصيرة، وشرح قواعد بالعربي، ونطق حقيقي من أول يوم.';

  @override
  String get onbStart => 'يلا نبدأ';

  @override
  String get onbHaveAccount => 'عندي حساب بالفعل';

  @override
  String get onbNext => 'متابعة';

  @override
  String get onbSeePlan => 'شوف خطتك';

  @override
  String get onbReasonQ => 'بتتعلم ألماني ليه؟';

  @override
  String get onbReasonFamily => 'فيزا لمّ الشمل';

  @override
  String get onbReasonWork => 'شغل أو Ausbildung';

  @override
  String get onbReasonStudy => 'دراسة في ألمانيا';

  @override
  String get onbReasonGoethe => 'امتحان Goethe';

  @override
  String get onbReasonSelf => 'لنفسي';

  @override
  String get onbLevelQ => 'عايز توصل لأنهي مستوى؟';

  @override
  String get onbExperienceQ => 'وتعرف قد إيه ألماني؟';

  @override
  String get onbExpNew => 'أول مرة أتعلم ألماني';

  @override
  String get onbExpNewSub => 'نبدأ من الحروف والتحيات، مستوى A1';

  @override
  String get onbExpSome => 'عارف شوية';

  @override
  String get onbExpSomeSub => 'اعرف مستواك في دقيقتين، ونبدأ من مكانك';

  @override
  String get onbMinutesQ => 'هتذاكر قد إيه كل يوم؟';

  @override
  String get onbChangeLater => 'تقدر تغيّره بعدين';

  @override
  String onbMinutes(int minutes) {
    return '$minutes دقايق';
  }

  @override
  String get onbMinLight => 'خفيف';

  @override
  String get onbMinNormal => 'عادي · الأنسب';

  @override
  String get onbMinSerious => 'جد';

  @override
  String get onbMinIntense => 'مكثف';

  @override
  String get onbAnchorQ => 'بعد إيه هتعمل درس Papo؟';

  @override
  String get onbAnchorFajr => 'بعد الفجر';

  @override
  String get onbAnchorCommute => 'في المواصلات';

  @override
  String get onbAnchorWork => 'بعد الشغل';

  @override
  String get onbAnchorDinner => 'بعد العشا';

  @override
  String get onbExamQ => 'عندك ميعاد امتحان؟';

  @override
  String get onbOptional => '(اختياري)';

  @override
  String get onbExam3 => 'خلال 3 شهور';

  @override
  String get onbExam6 => 'خلال 6 شهور';

  @override
  String get onbExamNone => 'لسه محددتش';

  @override
  String get onbPlanTitle => 'خطتك جاهزة';

  @override
  String onbPlanLine(int minutes, String anchor, String level) {
    return '$minutes دقايق $anchor كل يوم، لحد $level.';
  }

  @override
  String get onbMilestones => 'محطاتك';

  @override
  String get onbMilestoneWeek => 'الأسبوع ده: تعرّف نفسك وتطلب قهوة.';

  @override
  String get onbMilestoneMonth => 'آخر الشهر: تتكلم عن عيلتك وشغلك.';

  @override
  String get onbMilestoneA1 =>
      'A1 = حوالي 650 كلمة، وده المطلوب لفيزا لمّ الشمل.';

  @override
  String get onbMilestoneA2 => 'A2 = حوالي 1300 كلمة.';

  @override
  String get onbMilestoneB1 =>
      'B1 = حوالي 2400 كلمة، و60% في كل جزء من Goethe.';

  @override
  String onbHonestTime(String level, int months, int minutes) {
    return 'بصراحة: $level محتاج حوالي $months شهر بـ $minutes دقايق في اليوم. لو زوّدت الوقت، بتوصل أسرع.';
  }

  @override
  String onbFutureSelfLine(String future) {
    return 'إنت بعد سنة: $future';
  }

  @override
  String get onbFutureFamily => 'بتتكلم مع عيلتك في ألمانيا من غير مترجم.';

  @override
  String get onbFutureWork => 'بتعمل مقابلة شغل بالألماني.';

  @override
  String get onbFutureStudy => 'بتسجّل في الجامعة وفاهم اللي بيتقال.';

  @override
  String get onbFutureGoethe => 'معاك شهادة Goethe في إيدك.';

  @override
  String get onbFutureSelf => 'بتتفرج على مسلسل ألماني وفاهمه.';

  @override
  String get onbFirstLesson => 'ابدأ أول درس (دقيقتين)';

  @override
  String get onbPlacement => 'اعرف مستواك الأول';

  @override
  String get onbNoAccount =>
      'بعدها تدخل بحساب Google أو Facebook ليُحفظ تقدّمك.';

  @override
  String get signInWelcomeBack => 'أهلاً بيك تاني';

  @override
  String get signInSaveTitle => 'احفظ تقدمك';

  @override
  String get signInSaveBody =>
      'لتبقى سلسلتك ودروسك معك على أي هاتف، دون كلمة مرور.';

  @override
  String get signInUnavailable =>
      'تسجيل الدخول غير متاح في هذا الإصدار. حدّث التطبيق وحاول مرة أخرى.';

  @override
  String get signInGoogle => 'المتابعة بحساب Google';

  @override
  String get signInApple => 'المتابعة بحساب Apple';

  @override
  String get signInLater => 'بعدين';

  @override
  String ntfWordOfDay(String de, String ar) {
    return 'كلمة النهارده: $de = $ar. قولها بصوت عالي مرة.';
  }

  @override
  String ntfPhrase(String variant) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      '0': 'جملة النهارده: Guten Morgen! = صباح الخير',
      '1': 'جملة النهارده: Wie geht\'s? = عامل إيه؟',
      'other': 'جملة النهارده: Ich komme aus Ägypten. = أنا من مصر.',
    });
    return '$_temp0';
  }

  @override
  String ntfDueWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة محتاجين مراجعة صغيرة.',
      many: '$count كلمة محتاجين مراجعة صغيرة.',
      few: '$count كلمات محتاجين مراجعة صغيرة قبل ما يبهتوا.',
      two: 'كلمتين محتاجين مراجعة صغيرة قبل ما يبهتوا.',
      one: 'كلمة واحدة محتاجة مراجعة صغيرة قبل ما تبهت.',
      zero: 'كلماتك ثابتة. درس صغير النهارده يكفي.',
    );
    return '$_temp0';
  }

  @override
  String ntfTodaysLesson(String title) {
    return 'درس النهارده جاهز: $title';
  }

  @override
  String ntfNewSituation(String title) {
    return 'Papo عنده موقف جديد ليك: $title';
  }

  @override
  String ntfComeBack(String variant) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      '0': 'إحنا هنا لما تكون جاهز. درس دقيقتين بيرجّعك.',
      '1': 'أسبوع جديد، بداية جديدة. Papo مستنيك.',
      'other': 'شهر جديد. تحب نكمّل من مكانك؟',
    });
    return '$_temp0';
  }

  @override
  String ntfExamSoon(String variant) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      '1': 'امتحانك بكرة. نوم كويس ومراجعة خفيفة.',
      '7': 'امتحانك بعد أسبوع. خلينا نراجع أضعف جزء.',
      'other': 'امتحانك بعد شهر. وقت حلو لامتحان تجريبي.',
    });
    return '$_temp0';
  }

  @override
  String get doneReviewTitle => 'خلصت المراجعة!';

  @override
  String get doneReviewTomorrow =>
      'الكلمات دي هترجعلك لما ييجي ميعادها، مش قبله.';

  @override
  String get doneGrammarAdded => 'القاعدة دي اتضافت لـ«قواعدي»';

  @override
  String get doneGrammarReview =>
      'هترجعلك في مراجعة بعد يومين، علشان تثبت. دوس تشوفها.';

  @override
  String get doneSaveProgress => 'احفظ تقدمك علشان يفضل معاك على أي موبايل.';

  @override
  String get reminderAsk => 'تحب نفكّرك كل يوم؟';

  @override
  String reminderAskAnchor(String anchor) {
    return 'تحب نفكّرك $anchor كل يوم؟';
  }

  @override
  String get reminderOnlyOne =>
      'تذكير واحد بس في اليوم، في الوقت اللي تختاره. تقدر تقفله في أي وقت.';

  @override
  String get reminderYes => 'أيوه، فكّرني';

  @override
  String get reminderNo => 'لأ، شكراً';

  @override
  String get reminderPickTime => 'اختار وقت التذكير';

  @override
  String get reminderSaved => 'تمام. هنفكّرك مرة واحدة في اليوم في الوقت ده.';

  @override
  String get grammarMine => 'قواعدي';

  @override
  String get grammarMineIntro =>
      'كل قاعدة ليها مراجعة في ميعادها، زي الكلمات بالظبط. الأخضر = اتقنت الجزء ده.';

  @override
  String get grammarLearnedToday => 'اتعلمتها النهارده';

  @override
  String get grammarLearning => 'بتثبت';

  @override
  String get grammarDue => 'جه ميعاد مراجعتها';

  @override
  String get grammarMastered => 'متقنة';

  @override
  String grammarInUnit(int unit) {
    return 'في الوحدة $unit';
  }

  @override
  String get grammarNotYet => 'لسه ما بدأتهاش';

  @override
  String get grammarNotOpen => 'لسه ما اتفتحتش';

  @override
  String get grammarReviewToday => 'راجعها النهارده';

  @override
  String grammarReviewIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'المراجعة بعد $days يوم',
      many: 'المراجعة بعد $days يوم',
      few: 'المراجعة بعد $days أيام',
      two: 'المراجعة بعد يومين',
      one: 'المراجعة بكرة',
      zero: 'المراجعة النهارده',
    );
    return '$_temp0';
  }

  @override
  String get grammarReviewNow => 'راجع';

  @override
  String get grammarStart => 'ابدأ الدرس';

  @override
  String get grammarPartForm => 'الشكل';

  @override
  String get grammarPartMeaning => 'المعنى';

  @override
  String get grammarPartUse => 'الاستخدام';

  @override
  String guideTitle(int unit) {
    return 'دليل الوحدة $unit';
  }

  @override
  String get guideIntro => 'أنا لينا! دوس على أي سطر تسمع نطقه.';

  @override
  String guideWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة في الوحدة',
      many: '$count كلمة في الوحدة',
      few: '$count كلمات في الوحدة',
      two: 'كلمتين في الوحدة',
      one: 'كلمة واحدة في الوحدة',
      zero: 'مفيش كلمات',
    );
    return '$_temp0';
  }

  @override
  String get guideStart => 'ارجع للمسار';

  @override
  String practiceSmartTitle(int minutes) {
    return 'مراجعة ذكية · $minutes دقايق';
  }

  @override
  String practiceSmartBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.',
      many: '$count كلمة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.',
      few: '$count كلمات جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.',
      two: 'كلمتين جه ميعاد مراجعتهم، وتمرين مخلوط في الآخر.',
      one: 'كلمة واحدة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.',
      zero: 'مفيش كلمات مستحقة',
    );
    return '$_temp0';
  }

  @override
  String get practiceNothingDue =>
      'كلماتك ثابتة دلوقتي. هترجعلك لما ييجي ميعادها، والدرس الجاي مستنيك.';

  @override
  String get practiceStart => 'ابدأ';

  @override
  String get practiceNextLesson => 'كمّل المسار';

  @override
  String get practiceMistakes => 'أخطائي';

  @override
  String practiceMistakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سؤال غلطت فيهم قبل كده',
      many: '$count سؤال غلطت فيهم قبل كده',
      few: '$count أسئلة غلطت فيهم قبل كده',
      two: 'سؤالين غلطت فيهم قبل كده',
      one: 'سؤال واحد غلطت فيه قبل كده',
      zero: 'مفيش أسئلة غلطت فيها',
    );
    return '$_temp0';
  }

  @override
  String get practiceDictionary => 'قاموسي';

  @override
  String practiceDictionaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كلمة تعرفها',
      many: '$count كلمة تعرفها',
      few: '$count كلمات تعرفها',
      two: 'كلمتين تعرفهم',
      one: 'كلمة واحدة تعرفها',
      zero: 'لسه مفيش كلمات',
    );
    return '$_temp0';
  }

  @override
  String practiceGrammarCount(int count, int due) {
    return '$count قواعد · $due جه ميعاد مراجعتها';
  }

  @override
  String get practiceListening => 'استماع بس';

  @override
  String get practiceListeningSub => 'تمرين ودن سريع على كلماتك';

  @override
  String get practiceStories => 'القصص';

  @override
  String get practiceStoriesSub => 'رحلة Papo لفيينا، فصل بفصل';

  @override
  String get practiceGoethe => 'تحضير Goethe';

  @override
  String get practiceGoetheSub => 'اعرف مستواك وامتحان تجريبي';

  @override
  String get practiceChallenges => 'التحديات والدوري';

  @override
  String practiceChallengesSub(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'فاضل $left تحدي النهارده',
      many: 'فاضل $left تحدي النهارده',
      few: 'فاضل $left تحديات النهارده',
      two: 'فاضل تحديين النهارده',
      one: 'فاضل تحدي واحد النهارده',
      zero: 'خلصت تحديات النهارده',
    );
    return '$_temp0';
  }

  @override
  String get mistakesIntro =>
      'دي الأسئلة اللي غلطت فيها. الغلط هنا جزء من التعلم.';

  @override
  String get mistakesEmpty =>
      'مفيش أسئلة غلطت فيها لسه. أول ما تغلط في حاجة هتلاقيها هنا علشان تراجعها.';

  @override
  String mistakesYouWrote(String answer) {
    return 'إجابتك: $answer';
  }

  @override
  String mistakesRight(String answer) {
    return 'الصح: $answer';
  }

  @override
  String get mistakesRedoLesson => 'عيد الدرس';

  @override
  String get mistakesGotIt => 'فهمتها';

  @override
  String get dictionarySearch => 'دوّر بالألماني أو بالعربي';

  @override
  String get dictionaryEmpty =>
      'لسه مفيش كلمات في قاموسك. كل كلمة بتتعلمها في الدروس بتتضاف هنا.';

  @override
  String get dictionaryNoMatch =>
      'مفيش كلمة بالاسم ده لسه. هتقابلها في الدروس الجاية!';

  @override
  String get dictionaryFading => 'بتبهت';

  @override
  String get challengesTab => 'التحديات';

  @override
  String get leagueTab => 'الدوري';

  @override
  String get challengesToday => 'تحديات النهارده';

  @override
  String get challengeLesson => 'خلّص درس';

  @override
  String challengeReview(int count) {
    return 'راجع $count كلمات جه ميعادها';
  }

  @override
  String challengeSpeak(int count) {
    return 'قول $count جمل بصوتك';
  }

  @override
  String challengeProgress(int done, int target) {
    return '$done من $target';
  }

  @override
  String challengeDone(int xp) {
    return 'تم · +$xp XP';
  }

  @override
  String get challengesFriendTitle => 'تحدي الأسبوع مع صاحبك';

  @override
  String get challengesFriendBody =>
      'إنت وصاحبك تخلّصوا 10 دروس مع بعض. هدف واحد، مش منافسة.';

  @override
  String get challengesInvite => 'ادعي صاحب';

  @override
  String get leagueOptional => 'الدوري اختياري';

  @override
  String get leagueExplain =>
      'بتتنافس كل أسبوع مع حوالي 30 واحد في نفس مستواك. فيه صعود بس، ومفيش نزول. وتقدر تقفله في أي وقت.';

  @override
  String get leagueJoin => 'اشترك في الدوري';

  @override
  String get leagueLeave => 'اقفل الدوري (مش هتخسر أي حاجة)';

  @override
  String leagueGroupLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'باقي $days يوم في الأسبوع',
      many: 'باقي $days يوم في الأسبوع',
      few: 'باقي $days أيام في الأسبوع',
      two: 'باقي يومين في الأسبوع',
      one: 'باقي يوم في الأسبوع',
      zero: 'الأسبوع بيخلص النهارده',
    );
    return '$_temp0';
  }

  @override
  String get leaguePromotion => 'مكان صعود';

  @override
  String get shopTitle => 'المتجر';

  @override
  String streakBest(int days) {
    return 'أطول سلسلة ليك: $days يوم';
  }

  @override
  String get streakFreshStart =>
      'بداية جديدة النهارده. كل يوم بتذاكر فيه بيتحسب.';

  @override
  String get streakProtectFree => 'حماية سلسلتك (ببلاش)';

  @override
  String streakFreezes(int count) {
    return 'تجميد السلسلة · $count/3';
  }

  @override
  String get streakFreezesBody =>
      'لو فوّت يوم، التجميد بيحمي سلسلتك لوحده. بتبدأ بتجميدتين ببلاش، وبتكسب كمان من التحديات.';

  @override
  String get streakWeekend => 'حماية الويكند';

  @override
  String get streakWeekendBody =>
      'الجمعة والسبت ما بيتحسبوش عليك لو ما ذاكرتش.';

  @override
  String get streakRepair => 'تصليح السلسلة';

  @override
  String get streakRepairBody =>
      'لو اتقطعت، ترجّعها ببلاش خلال 48 ساعة، مرة في الشهر.';

  @override
  String get streakRepairAvailable => 'متاح';

  @override
  String get streakRepairUsed => 'استخدمته الشهر ده';

  @override
  String get streakVacation => 'وضع الإجازة';

  @override
  String streakVacationBody(int days) {
    return 'لحد 14 يوم في السنة السلسلة بتستناك. فاضلك $days يوم.';
  }

  @override
  String get streakPause => 'وقّف السلسلة واقفل إشعاراتها';

  @override
  String get streakPauseBody =>
      'لو محتاج راحة. مش هتخسر أي حاجة، وترجّعها وقت ما تحب.';

  @override
  String get daySat => 'س';

  @override
  String get daySun => 'ح';

  @override
  String get dayMon => 'ن';

  @override
  String get dayTue => 'ث';

  @override
  String get dayWed => 'ر';

  @override
  String get dayThu => 'خ';

  @override
  String get dayFri => 'ج';

  @override
  String get calStudied => 'ذاكرت';

  @override
  String get calToday => 'النهارده';

  @override
  String shopBalance(int gems) {
    return 'رصيدك: $gems جوهرة';
  }

  @override
  String get shopEarnedOnly =>
      'تكسبها من الدروس والمراجعة، أو تيجي مع Plus، أو تشتريها في باقات بسعر ثابت.';

  @override
  String get shopThings => 'حاجات تقدر تجيبها بجواهرك';

  @override
  String shopConfirmTitle(String name) {
    return 'تشتري $name؟';
  }

  @override
  String shopConfirmBody(int price, int after) {
    return 'سيُخصم $price جوهرة. رصيدك بعدها: $after';
  }

  @override
  String shopNotEnough(int missing) {
    return 'ناقصك $missing جوهرة. بتكسبها من الدروس والمراجعة.';
  }

  @override
  String get shopNotNow => 'ليس الآن';

  @override
  String get shopBuy => 'اشترِ';

  @override
  String get shopBought => 'اتطلبت. هتظهر عندك أول ما السيرفر يأكدها.';

  @override
  String chestUnlocked(int unit) {
    return 'خلّصت الوحدة $unit، فالصندوق بتاعها اتفتحلك.';
  }

  @override
  String chestLocked(int unit) {
    return 'الصندوق بيتفتح لما تخلّص الوحدة $unit.';
  }

  @override
  String get chestInside => 'ده اللي جواه:';

  @override
  String chestGems(int gems) {
    return '$gems جوهرة';
  }

  @override
  String chestFreezes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تجميدة',
      many: '$count تجميدة',
      few: '$count تجميدات',
      two: 'تجميدتين',
      one: 'تجميدة سلسلة',
      zero: 'من غير تجميد',
    );
    return '$_temp0';
  }

  @override
  String get chestClaim => 'استلم';

  @override
  String chestClaimed(int next) {
    return 'اتضافوا لرصيدك. الصندوق الجاي لما تخلّص الوحدة $next.';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get accountGuest => 'متعلم من غير حساب';

  @override
  String accountSince(String month) {
    return 'بيتعلم من $month';
  }

  @override
  String accountLevelLine(String level, int unit) {
    return 'هدفك $level · الوحدة $unit';
  }

  @override
  String get accountSkills => 'مستواك في كل مهارة';

  @override
  String get accountSkillsNote =>
      'تقدير تدريبي بمدى، مش رقم واحد. بيتظبط كل ما تتمرن أكتر.';

  @override
  String get accountMeasureLevel =>
      'لسه ما قسناش مستواك. اعرف مستواك في دقيقتين.';

  @override
  String get accountCanAlone => 'أقدر لوحدي:';

  @override
  String get accountStatStreak => 'أيام ورا بعض';

  @override
  String get accountStatXp => 'مجموع XP';

  @override
  String get accountStatRecordings => 'تسجيل بصوتك';

  @override
  String get accountStatWords => 'كلمة اتعلمتها';

  @override
  String get accountKept => 'حاجاتك اللي Papo حافظها';

  @override
  String get accountRecordings => 'تسجيلاتك: اسمع نفسك من أول شهر';

  @override
  String accountRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تسجيل',
      many: '$count تسجيل',
      few: '$count تسجيلات',
      two: 'تسجيلين',
      one: 'تسجيل واحد',
      zero: 'لسه مفيش تسجيلات',
    );
    return '$_temp0';
  }

  @override
  String get accountExport => 'صدّر كلماتي وتقدمي';

  @override
  String get accountMonthly => 'ملخص الشهر';

  @override
  String get accountMonthlySub => 'اتعلمت إيه الشهر ده';

  @override
  String accountMonthLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'خلّصت $count درس',
      many: 'خلّصت $count درس',
      few: 'خلّصت $count دروس',
      two: 'خلّصت درسين',
      one: 'خلّصت درس واحد',
      zero: 'لسه ما خلصتش دروس',
    );
    return '$_temp0';
  }

  @override
  String get accountShare => 'شارك تقدمك';

  @override
  String get accountShareSub => 'كارت لحالة واتساب';

  @override
  String get plusLine => 'دروس أوفلاين واختبارات Goethe تجريبية';

  @override
  String get shareNow => 'شارك';

  @override
  String get shareCardText => 'بتعلم ألماني مع Papo';

  @override
  String get recordingsEmpty =>
      'لسه مفيش تسجيلات. أول تمرين كلام هيتحفظ هنا علشان تسمع نفسك بعدين.';

  @override
  String get recordingsPrivacy =>
      'هذه التسجيلات على هاتفك فقط، ولا يسمعها أحد غيرك ما لم تصدّرها.';

  @override
  String get recordingsDelete => 'امسح التسجيل';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsNotSignedIn => 'تقدّمك محفوظ على هذا الهاتف فقط';

  @override
  String get settingsSignedIn => 'تقدّمك محفوظ ومتزامن';

  @override
  String get settingsSignIn => 'احفظ تقدّمك';

  @override
  String get settingsSignOut => 'تسجيل الخروج';

  @override
  String get settingsLearning => 'التعلّم';

  @override
  String get settingsDailyGoal => 'الهدف اليومي';

  @override
  String get settingsDailyLimit => 'حد أقصى يومي';

  @override
  String get settingsDailyLimitSub => 'عند الوصول إليه يقترح Papo استراحة.';

  @override
  String get settingsNoLimit => 'بلا حد';

  @override
  String get settingsQuietHours => 'ساعات الهدوء';

  @override
  String get settingsQuietHoursSub =>
      'لا إشعارات من العاشرة مساءً حتى التاسعة صباحًا، ولا وقت صلاة الجمعة.';

  @override
  String get settingsVacationSub =>
      'حتى 14 يومًا في السنة تنتظرك فيها السلسلة.';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsReminderTime => 'وقت التذكير';

  @override
  String get settingsReminderNone => 'لم تختر وقتًا، فلن نرسل تذكيرًا.';

  @override
  String get settingsChange => 'تغيير';

  @override
  String get ntfKindDaily => 'تذكير المذاكرة (مرة يوميًا)';

  @override
  String get ntfKindWord => 'كلمة اليوم';

  @override
  String get ntfKindLive => 'الحصص المباشرة التي حجزتها';

  @override
  String get ntfKindFriends => 'الأصدقاء';

  @override
  String get ntfKindWeekly => 'ملخّص الأسبوع';

  @override
  String get settingsMuteWeek => 'إيقاف الإشعارات أسبوعًا';

  @override
  String get settingsMutedWeek => 'حسنًا، لا إشعارات لمدة أسبوع.';

  @override
  String get settingsLook => 'الصوت والمظهر';

  @override
  String get settingsSound => 'الأصوات';

  @override
  String get settingsHaptics => 'الاهتزاز';

  @override
  String get settingsHapticsSub => 'منفصل عن الصوت';

  @override
  String get settingsFewerCelebrations => 'احتفالات أقل';

  @override
  String get settingsSpacing => 'مسافات أوسع بين الحروف والأسطر';

  @override
  String get settingsSpacingSub => 'تسهّل القراءة لكثيرين';

  @override
  String get settingsPrivacy => 'الخصوصية وبياناتك';

  @override
  String get settingsPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get settingsDeleteAccount => 'حذف الحساب وكل بياناتي';

  @override
  String get settingsDeleteWeb =>
      'يمكنك أيضًا طلب الحذف من صفحة papo.app/delete-account';

  @override
  String get settingsDeleteTitle => 'هل تريد حذف كل شيء؟';

  @override
  String get settingsDeleteBody =>
      'سنحذف حسابك وتقدّمك وتسجيلاتك من هاتفك ومن خوادمنا ومن أي شركة نعمل معها. لا يمكن التراجع عن هذه الخطوة.';

  @override
  String get settingsDeleteConfirm => 'احذف';

  @override
  String get settingsDeleted => 'حُذف كل شيء.';

  @override
  String get plusHeadline => 'Plus بيوصلك أسرع، والمجاني فاضل مجاني';

  @override
  String get plusFreeStaysFree =>
      'الدروس والمراجعة والسلسلة مجانية دائمًا، بلا طاقة ولا قلوب.';

  @override
  String get plusFeatOffline => 'كل الوحدات تتنزل وتشتغل من غير نت';

  @override
  String get plusFeatAi => 'Papo AI كل يوم من غير جواهر';

  @override
  String get plusFeatMock => 'امتحانات Goethe تجريبية كاملة';

  @override
  String get plusMonthly => 'شهري';

  @override
  String get plusMonthlySub => 'تلغيه في أي وقت';

  @override
  String get plusYearly => 'سنوي';

  @override
  String get plusYearlySub => 'حوالي نص سعر الشهري لو اتحسب على السنة';

  @override
  String get plusExamPack => 'باقة امتحان Goethe';

  @override
  String get plusExamPackSub => '3 لـ 6 شهور فيها امتحانات تجريبية';

  @override
  String get plusBestValue => 'الأوفر';

  @override
  String get plusTryFree => 'جرّب 7 أيام مجانًا';

  @override
  String get plusBuy => 'اشترِ الباقة';

  @override
  String get plusStoreUnavailable =>
      'المتجر غير متاح الآن. حاول مرة أخرى عند الاتصال بالإنترنت.';

  @override
  String get plusTrialTerms =>
      'سنذكّرك قبل تحوّل التجربة إلى اشتراك بيومين. يمكنك الإلغاء بلمسة واحدة من صفحة المتجر.';

  @override
  String get plusPaymentNote =>
      'الدفع داخل التطبيق عبر Google Play أو App Store فقط، وقد يتاح من رصيد الهاتف.';

  @override
  String get plusCancel => 'إدارة الاشتراك أو إلغاؤه';

  @override
  String get socialTabFriends => 'الأصحاب';

  @override
  String get socialTabBadges => 'الأوسمة';

  @override
  String get socialHeadline => 'المذاكرة مع صحابك أحلى';

  @override
  String get socialInviteHint =>
      'ابعت لصاحبك لينك الدعوة أو خليه يصوّر الـ QR. مفيش بحث بالاسم ولا برقم الموبايل.';

  @override
  String get socialCopyLink => 'انسخ لينك الدعوة';

  @override
  String get socialShowQr => 'اعرض الـ QR';

  @override
  String get socialQrLabel => 'كود QR للدعوة';

  @override
  String get socialCopied => 'اتنسخ اللينك';

  @override
  String get socialNoFriends =>
      'لسه مفيش أصحاب. ابعت لينك لحد بيتعلم ألماني زيك.';

  @override
  String socialFriendLine(int streak, int xp) {
    return 'سلسلة $streak يوم · $xp XP الأسبوع ده';
  }

  @override
  String get socialCheer => 'شجّعه';

  @override
  String get socialChat => 'مراسلة';

  @override
  String get socialBadgesHint => 'كل وسام بييجي من حاجة اتعلمتها، مش من حظ.';

  @override
  String get badgeFirstLesson => 'أول درس';

  @override
  String get badgeFirstWords => 'أول 10 كلمات';

  @override
  String get badgeFirstSpeaking => 'أول جملة بصوتك';

  @override
  String get badgeStreak7 => 'أسبوع ورا بعض';

  @override
  String get badgeStreak30 => 'شهر ورا بعض';

  @override
  String get badgeWords50 => '50 كلمة';

  @override
  String get badgeUnitDone => 'خلّصت وحدة';

  @override
  String get badgeGrammar => 'أول قاعدة متقنة';

  @override
  String get badgeEarned => 'اتكسب';

  @override
  String get noticesEmpty => 'مفيش إشعارات';

  @override
  String get noticesEmptyBody => 'مفيش حاجة جديدة دلوقتي.';

  @override
  String get noticeChest => 'صندوق الوحدة جاهز تفتحه';

  @override
  String get noticeGrammarDue => 'فيه قاعدة جه ميعاد مراجعتها';

  @override
  String get noticeWordOfDay => 'كلمة النهارده';

  @override
  String get chatMore => 'خيارات';

  @override
  String get chatReport => 'بلّغ';

  @override
  String get chatBlock => 'احظر';

  @override
  String get chatThanks => 'شكراً. هنراجع ده.';

  @override
  String get chatAdultOnly =>
      'المحادثة الكتابية لمن هم في الثامنة عشرة فأكثر. يمكنك تشجيع أصدقائك والقيام بتحديات معهم دون محادثة.';

  @override
  String get chatIamAdult => 'عندي 18 سنة أو أكتر';

  @override
  String get chatRules =>
      'اكتبوا بالألماني، وPapo هيصحّحلك بهدوء. الحظر والبلاغ من زرار الخيارات.';

  @override
  String chatPapoFix(String fix) {
    return 'Papo: الأصح $fix';
  }

  @override
  String get chatWriteGerman => 'اكتب بالألماني';

  @override
  String get chatSend => 'ابعت';

  @override
  String get placementTitle => 'اعرف مستواك';

  @override
  String get placementIntroTitle => 'تعرف ألماني قبل كده؟';

  @override
  String get placementIntroBody =>
      'دقيقتين بس، 6 أسئلة، وبنحدد إنت تبدأ منين. لو مش عارف إجابة، دوس «مش عارف»، ومفيش أي عقاب.';

  @override
  String get placementFromStart => 'لأ، هبدأ من الأول';

  @override
  String get placementNext => 'كمّل';

  @override
  String get placementDontKnow => 'مش عارف';

  @override
  String placementResult(String level) {
    return 'مستواك التقريبي: $level';
  }

  @override
  String placementRight(int right, int total) {
    return '$right من $total إجابات صح';
  }

  @override
  String get placementPracticeNote =>
      'ده تقدير تدريبي للقراية والسمع. الكتابة والكلام بنقيسهم في الامتحان التجريبي.';

  @override
  String get goetheReadyFor => 'جاهزيتك لـ';

  @override
  String get goethePracticeEstimate => 'تقدير تدريبي';

  @override
  String goetheWeakest(String part, int minutes) {
    return 'أضعف جزء: $part. خطتك: $minutes دقيقة في اليوم، أغلبها على $part.';
  }

  @override
  String get goetheNoDate => 'ما حددتش ميعاد امتحان';

  @override
  String goetheWeeksLeft(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'امتحانك بعد $weeks أسبوع',
      many: 'امتحانك بعد $weeks أسبوع',
      few: 'امتحانك بعد $weeks أسابيع',
      two: 'امتحانك بعد أسبوعين',
      one: 'امتحانك بعد أسبوع',
      zero: 'امتحانك الأسبوع ده',
    );
    return '$_temp0';
  }

  @override
  String get goetheEarlier => 'قدّم الميعاد أسبوع';

  @override
  String get goetheLater => 'أخّر الميعاد أسبوع';

  @override
  String get goetheParts => 'أجزاء الامتحان';

  @override
  String get goetheNotMeasured => 'لسه ما اتقاسش';

  @override
  String goethePartPercent(int percent) {
    return '$percent%';
  }

  @override
  String goethePassLine(String rule) {
    return 'الخط على كل جزء = حد النجاح. $rule';
  }

  @override
  String get goethePassA1 => 'في A1 لازم 60% من المجموع، وتدخل كل الأجزاء.';

  @override
  String get goethePassB1 => 'في B1 لازم 60% في كل جزء لوحده.';

  @override
  String get goetheFullMock => 'امتحان تجريبي كامل بالتوقيت';

  @override
  String get goethePlacementAgain => 'اعرف مستواك تاني';

  @override
  String get goetheDisclaimer =>
      'هذا تقدير تدريبي من تمارينك، وليس تقييمًا رسميًا من معهد Goethe.';

  @override
  String get skillHoeren => 'السمع';

  @override
  String get skillLesen => 'القراية';

  @override
  String get skillSchreiben => 'الكتابة';

  @override
  String get skillSprechen => 'الكلام';

  @override
  String get mockIntro =>
      'امتحان تجريبي بشكل Modellsatz وبالتوقيت. الأسئلة دي جديدة ومش من التمارين.';

  @override
  String get mockExamWords => 'كلمات الامتحان نفسه';

  @override
  String mockMinutes(int minutes) {
    return 'حوالي $minutes دقيقة';
  }

  @override
  String get mockStart => 'ابدأ الامتحان التجريبي';

  @override
  String mockTimeLeft(int minutes) {
    return 'فاضل $minutes دقيقة';
  }

  @override
  String mockPlaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اسمع (فاضل $count مرة)',
      many: 'اسمع (فاضل $count مرة)',
      few: 'اسمع (فاضل $count مرات)',
      two: 'اسمع (فاضل مرتين)',
      one: 'اسمع (فاضل مرة واحدة)',
      zero: 'خلصت مرات السماع',
    );
    return '$_temp0';
  }

  @override
  String get mockSpeakTick => 'قول الكلام ده بصوتك، وبعدين علّم على اللي قلته.';

  @override
  String get mockNextPart => 'الجزء اللي بعده';

  @override
  String get mockFinish => 'خلّص وشوف النتيجة';

  @override
  String mockResultTitle(int percent) {
    return 'المجموع: $percent%';
  }

  @override
  String get mockAbovePass => 'فوق خط النجاح في الامتحان التجريبي ده.';

  @override
  String get mockBelowPass =>
      'لسه تحت خط النجاح. ده طبيعي، وخطتك هتركّز على الأضعف.';

  @override
  String mockWeakest(String part) {
    return 'أضعف جزء: $part. هنزوّد تمارينه في خطتك.';
  }

  @override
  String get storiesChapter1 => 'الفصل 1 · في المدينة (مع الوحدة 1)';

  @override
  String storiesSeasonSoon(String title) {
    return 'جاي قريب: $title';
  }

  @override
  String get storiesSoon => 'جاية قريب';

  @override
  String get storiesDoneAgain => 'خلصتها · اقراها تاني';

  @override
  String get storiesNew => 'جديدة';

  @override
  String storiesMinutes(String title, int minutes) {
    return '$title · $minutes دقايق';
  }

  @override
  String get storyLeaveTitle => 'تخرج من القصة؟';

  @override
  String get storyLeaveBody => 'مش هتخسر حاجة، وتقدر تكمّلها وقت ما تحب.';

  @override
  String get storyContinue => 'كمّل القصة';

  @override
  String storyRight(String why) {
    return 'صح! $why';
  }

  @override
  String get storyAlmost => 'قريبة… ارجع اقرا الحوار وجرّب تاني';

  @override
  String get storyFinish => 'خلّص القصة';

  @override
  String get storyDone => 'خلّصت القصة!';

  @override
  String storyFirstTry(int right, int total) {
    return '$right من $total أسئلة صح من أول مرة';
  }

  @override
  String get storyNewWords => 'كلمات جديدة اتضافت لقاموسك';

  @override
  String get storyLina => 'لينا';

  @override
  String get storyKarim => 'كريم';

  @override
  String get storyTranslate => 'ترجمة';

  @override
  String get storyHideTranslation => 'اخفي الترجمة';

  @override
  String get aiOffline =>
      'Papo AI محتاج نت. الدروس والمراجعة شغالين عادي من غير نت.';

  @override
  String get aiDisabled =>
      'Papo AI لسه بيتجهّز وهيتفتح قريب. لحد دلوقتي اتمرن على الكلام في الدروس.';

  @override
  String get aiConsentTitle => 'قبل أن نبدأ';

  @override
  String get aiConsentBody =>
      'Papo AI ذكاء اصطناعي. ليرد عليك، تُرسَل رسائلك وصوتك إلى خادم Papo وإلى شركة الذكاء الاصطناعي المذكورة أدناه، ولا تُحفظ لديها ولا تُستخدم في التدريب، ويُحذف الصوت بعد تحويله إلى نص. يمكنك سحب الموافقة من الإعدادات في أي وقت.';

  @override
  String get aiConsentAgree => 'أوافق، لنبدأ';

  @override
  String get aiIntro =>
      'أنا Papo AI، ذكاء اصطناعي بيساعدك تتمرن على الألماني. الغلط هنا متوقع، ومفيش حاجة بتتقيّم.';

  @override
  String get aiMemory => 'أنا فاكر:';

  @override
  String aiMemoryLevel(String level) {
    return 'مستواك $level.';
  }

  @override
  String aiMemoryMistake(String wrong, String right) {
    return 'بتقول $wrong بدل $right.';
  }

  @override
  String get aiPracticeSituation => 'اتمرّن على موقف';

  @override
  String get aiReviewTitle => 'أهم 3 غلطات من المكالمة دي';

  @override
  String get aiEndSession => 'خلّص وشوف أهم غلطاتك';

  @override
  String get aiAttach => 'ابعت صورة';

  @override
  String get aiFromGallery => 'صورة من المعرض';

  @override
  String get aiFromCamera => 'صوّر بالكاميرا';

  @override
  String get aiSpeak => 'اتكلم';

  @override
  String get aiLabel => 'Papo AI · ذكاء اصطناعي';

  @override
  String aiMaybe(String fix) {
    return 'ممكن يكون الأصح: $fix';
  }

  @override
  String aiFix(String original, String fixed) {
    return '$original ← الأصح $fixed';
  }

  @override
  String get aiTranslate => 'ترجم';

  @override
  String get aiSlower => 'أبطأ';

  @override
  String get aiWrongFix => 'التصحيح ده غلط؟';

  @override
  String get liveTitle => 'حصص لايف';

  @override
  String get liveSubtitle => 'مدرسين حقيقيين، و6 طلاب بالكتير في الحصة';

  @override
  String get liveTabAll => 'الكل';

  @override
  String get liveTabMine => 'حصصي';

  @override
  String get liveNoneBooked => 'لسه محجزتش أي حصة.';

  @override
  String get liveNoneBookedHint => 'اختار حصة من «الكل» واحجزها.';

  @override
  String liveAfterClass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'المدرّس علّم على $count غلطة. اتمرن عليهم مع Papo AI.',
      many: 'المدرّس علّم على $count غلطة. اتمرن عليهم مع Papo AI.',
      few: 'المدرّس علّم على $count غلطات. اتمرن عليهم مع Papo AI.',
      two: 'المدرّس علّم على غلطتين. اتمرن عليهم مع Papo AI.',
      one: 'المدرّس علّم على غلطة واحدة. اتمرن عليها مع Papo AI.',
      zero: 'مفيش غلطات من آخر حصة',
    );
    return '$_temp0';
  }

  @override
  String get liveTeacherCta => 'إنت مدرّس ألماني؟ ابدأ حصصك على Papo';

  @override
  String liveStarted(int minutes, int taken, int max) {
    return 'بدأت من $minutes دقيقة · $taken من $max';
  }

  @override
  String liveSeats(int taken, int max) {
    return '$taken من $max';
  }

  @override
  String liveTeacherLine(String name, String rating) {
    return '$name · ★ $rating';
  }

  @override
  String get liveFree => 'ببلاش';

  @override
  String livePrice(int gems) {
    return '$gems جوهرة';
  }

  @override
  String get liveJoin => 'ادخل الحصة';

  @override
  String get livePrep => 'جهّز نفسك قبل الحصة مع Papo AI';

  @override
  String get livePrepShort => 'جهّز نفسك مع Papo AI';

  @override
  String get liveFull => 'الحصة كملت';

  @override
  String get liveBook => 'احجز';

  @override
  String liveBookTitle(String title) {
    return 'تحجز «$title»؟';
  }

  @override
  String get liveRoomTitle => 'الحصة';

  @override
  String get liveReport => 'بلّغ عن محتوى';

  @override
  String get liveMicWhy =>
      'Papo محتاج إذن الميكروفون علشان تتكلم في الحصة. الغلط هنا طبيعي ومفيد، وإنت اللي بتقرر إمتى تطلع على المايك.';

  @override
  String get liveMicOnLabel => 'المايك مفتوح';

  @override
  String get liveHandUpLabel => 'إيده مرفوعة';

  @override
  String get liveYou => 'إنت';

  @override
  String get liveReassure =>
      'محدش هيطلّعك على المايك غصب عنك. ارفع إيدك لما تحب تتكلم.';

  @override
  String get liveMicOn => 'افتح المايك';

  @override
  String get liveMicOff => 'اقفل المايك';

  @override
  String get liveHandUp => 'ارفع إيدك';

  @override
  String get liveHandDown => 'نزّل إيدك';

  @override
  String get teacherTitle => 'إنت مدرّس؟';

  @override
  String get teacherHeadline => 'اشتغل مع Papo';

  @override
  String get teacherPitch =>
      'إنت بتدّي الحصة، وPapo AI بيدّي طلابك وقت كلام أكتر بين حصصك. الحصة بتروح للكلام والنطق، مش للشرح من الأول.';

  @override
  String get teacherFact6 => '6 طلاب بالكتير';

  @override
  String get teacherFact45 => '45 دقيقة الحصة';

  @override
  String get teacherFactBoard => 'لوحة بغلطات كل طالب';

  @override
  String get teacherApply => 'قدّم في 3 خطوات';

  @override
  String get teacherName => 'اسمك';

  @override
  String get teacherLevels => 'بتدرّس أنهي مستوى؟';

  @override
  String get teacherKinds => 'نوع الحصص';

  @override
  String get teacherKindSpeaking => 'دواير كلام';

  @override
  String get teacherKindGoethe => 'تحضير Goethe';

  @override
  String get teacherKindPronunciation => 'نطق';

  @override
  String get teacherCert => 'شهادتك في الألماني';

  @override
  String get teacherAfter =>
      'بعد ما تقدّم: مكالمة 15 دقيقة مع فريق Papo، وحصة تجريبية قصيرة. ردّنا في خلال 3 أيام.';

  @override
  String get teacherSubmit => 'قدّم';

  @override
  String get teacherFillAll => 'محتاجين اسمك وشهادتك علشان نراجع الطلب.';

  @override
  String get teacherSent => 'وصلنا طلبك. هنرد عليك في خلال 3 أيام.';

  @override
  String get teacherReviewTitle => 'إنت كمان بتراجع الشرح';

  @override
  String get teacherReviewBody =>
      'شرح القواعد للعرب في Papo بيكتبه أو بيراجعه مدرّس، والتصحيحات اللي الطلاب بيعترضوا عليها بتوصلك تراجعها.';

  @override
  String get teacherPrivacy => 'بتشوف نص الغلطة بس. صوت الطلاب مش بيتحفظ عندك.';

  @override
  String get teacherBoard => 'لوحتي';

  @override
  String teacherSuggestion(String text) {
    return 'اقتراح للحصة: $text';
  }

  @override
  String get teacherRecurring => 'غلطات طلابك اللي بتتكرر';

  @override
  String teacherToReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصحيح محتاج رأيك',
      many: '$count تصحيح محتاج رأيك',
      few: '$count تصحيحات محتاجة رأيك',
      two: 'تصحيحين محتاجين رأيك',
      one: 'تصحيح واحد محتاج رأيك',
      zero: 'مفيش تصحيحات محتاجة رأيك',
    );
    return '$_temp0';
  }

  @override
  String get failureDailyLimit =>
      'انتهت رسائل Papo AI المجانية لهذا اليوم. تعود غدًا، والدروس متاحة الآن.';

  @override
  String get failureNeedsParent =>
      'شراء الجواهر يحتاج إلى موافقة وليّ الأمر أولًا.';

  @override
  String get failureMonthlyCap =>
      'وصلت إلى حدّ الشراء لهذا الشهر. يمكنك الشراء مجددًا في الشهر القادم.';

  @override
  String get failureNotEnoughGems =>
      'رصيد الجواهر لا يكفي. تكسب جواهر من الدروس والمراجعة.';

  @override
  String get contentEmptyTitle => 'لم تُنزَّل الدروس بعد';

  @override
  String get contentEmptyBody =>
      'نحتاج إلى الإنترنت مرة واحدة لتنزيل الدروس. بعدها تعمل دون إنترنت.';

  @override
  String get contentDownload => 'نزّل الدروس';

  @override
  String get contentChecking => 'نتحقّق من الدروس الجديدة…';

  @override
  String contentMobileAsk(String size) {
    return 'أنت متصل ببيانات الهاتف. حجم التنزيل $size ميجابايت تقريبًا.';
  }

  @override
  String get contentDownloadNow => 'نزّل الآن';

  @override
  String get contentWaitWifi => 'انتظر الواي فاي';

  @override
  String contentDownloading(int percent) {
    return 'جارٍ التنزيل… $percent%';
  }

  @override
  String get gemPacksTitle => 'باقات الجواهر';

  @override
  String get gemPacksRules =>
      'الدفع عن طريق المتجر فقط، والسعر ثابت. الجواهر لا تشتري دروسًا ولا تلميحات ولا نقاط XP.';

  @override
  String gemPacksMinorCap(int cap, int used) {
    return 'لمن هم دون 18 سنة: باقة واحدة في الشهر. اشتريت $used من $cap هذا الشهر.';
  }

  @override
  String gemPackName(int gems) {
    return '$gems جوهرة';
  }

  @override
  String get gemParentTitle => 'موافقة وليّ الأمر';

  @override
  String get gemParentBody =>
      'لأنك لم تؤكد أن عمرك 18 سنة أو أكثر، يجب أن يوافق وليّ أمرك على الشراء. اطلب منه أن يقرأ هذا ويضغط الزر بنفسه. الحد باقة واحدة في الشهر.';

  @override
  String get gemParentYes => 'أنا وليّ الأمر وأوافق';

  @override
  String gemConfirmTitle(int gems) {
    return 'شراء $gems جوهرة';
  }

  @override
  String gemConfirmBody(String price, int gems) {
    return 'ستدفع $price عن طريق المتجر، وتحصل على $gems جوهرة. الجواهر لشكل Papo والقصص والتجميدات والهدايا فقط.';
  }

  @override
  String gemConfirmBuy(String price) {
    return 'ادفع $price';
  }

  @override
  String get gemCredited => 'وصلت جواهرك.';

  @override
  String get liveTeacherVideo => 'فيديو المدرّس';

  @override
  String get liveGiftButton => 'هدية للمدرّس';

  @override
  String get liveGiftTitle => 'اختر هدية بسعر ثابت';

  @override
  String liveGiftPrice(int gems) {
    return '$gems جوهرة';
  }

  @override
  String get liveGiftNote => 'الهدية اختيارية ولا تغيّر شيئًا في الحصة.';

  @override
  String liveGiftConfirm(String name, int gems) {
    return 'إرسال «$name» إلى المدرّس مقابل $gems جوهرة؟';
  }

  @override
  String get liveGiftSend => 'أرسل';

  @override
  String get liveGiftSent => 'وصلت هديتك للمدرّس. شكرًا!';

  @override
  String get aiDailyLimit =>
      'خلّصنا كلام النهارده ببلاش. نكمّل بكرة، ولحد دلوقتي الدروس مستنياك.';

  @override
  String aiConsentProvider(String name) {
    return 'الشركة: $name';
  }

  @override
  String get aiConsentFree => 'الاستخدام مجاني ضمن حد يومي.';

  @override
  String aiTurnsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فاضل $count رسالة ببلاش النهارده',
      many: 'فاضل $count رسالة ببلاش النهارده',
      few: 'فاضل $count رسايل ببلاش النهارده',
      two: 'فاضل رسالتين ببلاش النهارده',
      one: 'فاضل رسالة واحدة ببلاش النهارده',
      zero: 'خلّصنا رسايل النهارده',
    );
    return '$_temp0';
  }

  @override
  String get settingsDarkMode => 'الوضع الداكن';

  @override
  String get settingsDarkModeSub => 'ألوان داكنة مريحة في الإضاءة الخافتة.';

  @override
  String get streakTitle => 'سلسلتي';

  @override
  String get accountSocial => 'الأصحاب والأوسمة';

  @override
  String get accountSocialSub => 'أصحابك وأوسمتك في مكان واحد';

  @override
  String gatePriceLine(int price, int gems) {
    return '$price جوهرة · معاك $gems';
  }

  @override
  String gateMissing(int missing, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$lessons درس جديد',
      many: '$lessons درس جديد',
      few: '$lessons دروس جديدة',
      two: 'درسين جداد',
      one: 'درس جديد واحد',
      zero: 'أقل من درس',
    );
    return 'ناقصك $missing جوهرة، يعني $_temp0';
  }

  @override
  String get gateEarn => 'اكسبها من درس';

  @override
  String get gateBuyGems => 'باقات الجواهر';

  @override
  String aiGateBody(int price) {
    return 'الكلام مع Papo AI بيفتح يوم كامل بـ $price جوهرة. أول يوم كان ببلاش، وفي Plus كل يوم من غير جواهر.';
  }

  @override
  String aiGatePay(int price) {
    return 'افتح النهارده بـ $price جوهرة';
  }

  @override
  String get aiGateConfirmTitle => 'تفتح Papo AI النهارده؟';

  @override
  String get aiTrialToday => 'النهارده أول يوم كلام، ببلاش';

  @override
  String get aiPlusToday => 'مفتوح كل يوم مع Plus';

  @override
  String get liveGemsNote =>
      'كل حصة سعرها بالجواهر مكتوب عليها، والإلغاء قبل ما تبدأ بيرجّعها كلها.';

  @override
  String storiesEarlyTag(int unit, int price) {
    return 'مع الوحدة $unit · أو $price 💎';
  }

  @override
  String storiesEarlyTitle(int unit) {
    return 'القصة دي من الوحدة $unit';
  }

  @override
  String storiesEarlyBody(int unit) {
    return 'فيها كلام هتتعلمه في الوحدة $unit. هتتفتح ببلاش لما توصلها، أو تقدر تفتحها دلوقتي.';
  }

  @override
  String storiesEarlyOpen(int price) {
    return 'افتحها بـ $price جوهرة';
  }

  @override
  String plusFeatGems(int gems) {
    return '$gems جوهرة كل شهر للحصص والقصص';
  }

  @override
  String get homeChestOpenNow => 'افتح الصندوق!';

  @override
  String get homeChestClaimed => 'صندوق الوحدة اتفتح';

  @override
  String get homeChestLockedHint =>
      'الصندوق بيتفتح لما تخلّص كل دروس الوحدة، واللي جواه مكتوب فوقه.';

  @override
  String get homeNodeLockedHint => 'الدرس ده بيتفتح لما تخلّص اللي قبله.';

  @override
  String get homeNodeSoonHint => 'الدرس ده لسه بيتكتب، وهينزل قريب.';

  @override
  String aiCallSub(String phase) {
    return 'ذكاء اصطناعي · $phase';
  }

  @override
  String get aiPhasePapo => 'بيتكلم…';

  @override
  String get aiPhaseYou => 'دورك، اتكلم';

  @override
  String get aiPhaseRec => 'بيسمعك…';

  @override
  String get aiPhaseThink => 'بيفكر…';

  @override
  String get aiAgain => 'تاني';

  @override
  String get aiHelp => 'ساعدني';

  @override
  String get aiHelpHint => 'احكي لـ Papo عن يومك، أو ابدأ بـ: Heute habe ich…';

  @override
  String get aiSlowOn => 'Papo هيتكلم أبطأ';

  @override
  String get aiSlowOff => 'رجع للسرعة العادية';

  @override
  String get aiTalk => 'اتكلم';

  @override
  String get aiTalkDone => 'خلّصت كلامي';

  @override
  String get aiTalkTap => 'دوس واتكلم';

  @override
  String get aiTalkStop => 'دوس لما تخلص';

  @override
  String get aiTalkWait => 'Papo بيرد';

  @override
  String get aiKeyboard => 'اكتب بدل ما تتكلم';

  @override
  String get aiMute => 'اكتم صوت Papo';

  @override
  String get aiUnmute => 'شغّل صوت Papo';

  @override
  String get aiMemoryTitle => 'Papo فاكر عنك';

  @override
  String get aiMemoryBody => 'ده اللي بيخلي كل مكالمة معمولة علشانك.';

  @override
  String get aiMemoryLevelLabel => 'مستواك';

  @override
  String get aiMemoryTripsLabel => 'بيوقعك';

  @override
  String get aiMemoryNothing => 'لسه بنتعرف على بعض';

  @override
  String get aiOk => 'تمام';

  @override
  String get aiTranscriptTitle => 'نص المكالمة';

  @override
  String get aiTranscriptNote => 'الغلطات هنراجعها سوا في آخر المكالمة.';

  @override
  String get aiFlagged => 'فيها حاجة هنراجعها في الآخر';

  @override
  String aiReviewChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غلطة نراجعها',
      many: '$count غلطة نراجعها',
      few: '$count غلطات نراجعها',
      two: 'غلطتين نراجعهم',
      one: 'غلطة نراجعها',
    );
    return '$_temp0';
  }

  @override
  String get aiReviewTogether => 'نراجعها سوا';

  @override
  String get aiReviewHow =>
      'صلّحها في دماغك الأول، وبعدين دوس. مفيش درجات هنا.';

  @override
  String get aiReviewReveal => 'دوس تشوف الصح';

  @override
  String get aiReviewSaved =>
      'دخلوا مراجعتك، وPapo هيفتحهم معاك تاني في وقتهم.';

  @override
  String get aiGreetingDe => 'Hallo! Schön, dich zu sehen. Wie war dein Tag?';

  @override
  String get aiGreetingAr => 'أهلاً! مبسوط إني شايفك. يومك كان عامل إزاي؟';

  @override
  String liveFilterLevel(String level) {
    return '$level';
  }

  @override
  String liveFilterMine(int count) {
    return 'حصصي ($count)';
  }

  @override
  String get liveFilterTalk => 'دواير كلام';

  @override
  String get liveKindGroup => 'حصة جماعية';

  @override
  String get liveKindTalk => 'دايرة كلام';

  @override
  String get liveKindCourse => 'كورس كامل';

  @override
  String get liveToday => 'النهارده';

  @override
  String get liveTomorrow => 'بكرة';

  @override
  String liveSeatsLeft(int left, int max) {
    return 'فاضل $left من $max أماكن';
  }

  @override
  String liveBookPrice(int gems) {
    return 'احجز · $gems 💎';
  }

  @override
  String get liveBookFree => 'احجز · ببلاش';

  @override
  String get liveBooked => 'محجوزة ✓';

  @override
  String get liveCertified => 'مدرّس معتمد';

  @override
  String get livePrepTitle => 'جهّز نفسك قبل الحصة';

  @override
  String get livePrepBody =>
      '5 دقايق مع Papo AI على كلمات الحصة. محدش سامعك غيره.';

  @override
  String get liveAfterTitle => 'بعد آخر حصة';

  @override
  String get liveBookSheetPrice => 'السعر';

  @override
  String get liveBookSheetAfter => 'رصيدك بعد الحجز';

  @override
  String get liveBookSheetNotEnough => 'مش كفاية';

  @override
  String liveBookSheetConfirm(int gems) {
    return 'احجز بـ $gems جوهرة';
  }

  @override
  String liveBookSheetNeed(int gems) {
    return 'محتاج $gems جوهرة كمان';
  }

  @override
  String get liveBookedToast => 'اتحجزت! هنفكرك قبلها بـ15 دقيقة';

  @override
  String liveCancelTitle(String title) {
    return 'تلغي حجز «$title»؟';
  }

  @override
  String liveCancelBody(int gems) {
    String _temp0 = intl.Intl.pluralLogic(
      gems,
      locale: localeName,
      other: 'هترجعلك $gems جوهرة كاملة.',
      zero: 'الحصة ببلاش.',
    );
    return '$_temp0';
  }

  @override
  String get liveCancelYes => 'الغي الحجز';

  @override
  String get liveCancelledToast => 'اتلغى الحجز';

  @override
  String get liveTeacherRating => 'التقييم';

  @override
  String get liveTeacherStudents => 'طالب';

  @override
  String get liveTeacherUpcoming => 'حصص جاية';

  @override
  String get liveNoClasses => 'مفيش حصص بالفلتر ده دلوقتي. جرّب «الكل».';

  @override
  String get liveAm => 'صباحًا';

  @override
  String get livePm => 'مساءً';

  @override
  String get endSkip => 'تخطّي';

  @override
  String get endTapToContinue => 'المس في أي حتة علشان تكمّل';

  @override
  String get endNumbersTitle => 'أرقامك';

  @override
  String get endNoMistakesTitle => 'من غير ولا غلطة';

  @override
  String get endNoMistakesBody => 'كل إجاباتك في الدرس ده كانت صح من أول مرة.';

  @override
  String get endWordsLabel => 'كلمات جديدة';

  @override
  String get welcomeBackTitle => 'رجعت!';

  @override
  String get welcomeBackBody =>
      'وحشتني أوي. كل كلماتك وتسجيلاتك محفوظة زي ما هي. يلا نظبط خطتك في دقيقة، وبعدها مراجعة صغيرة على مقاسك.';

  @override
  String get welcomeBackGo => 'يلا بينا';

  @override
  String get retSkipAll => 'تخطّي الكل';

  @override
  String get retLater => 'بعدين';

  @override
  String get retWhyAsk => 'علشان إيه بتتعلم ألماني؟ اختار كل اللي ينطبق.';

  @override
  String get retWhyExam => 'امتحان Goethe أو DTZ';

  @override
  String get retWhyWork => 'شغل في ألمانيا';

  @override
  String get retWhyStudy => 'دراسة أو أوسبيلدونج';

  @override
  String get retWhyFamily => 'أتكلم مع عيلتي وجيراني';

  @override
  String get retWhyTravel => 'سفر';

  @override
  String get retWhyLove => 'بحب اللغات وخلاص';

  @override
  String get retReplyExamWork =>
      'شغل وامتحان؟ يبقى هنركّز على مواقف المقابلات ولغة الامتحان.';

  @override
  String get retReplyExam => 'امتحان؟ هنركّز على لغة الامتحان وأجزائه.';

  @override
  String get retReplyWork => 'شغل؟ هنركّز على مواقف الشغل والمقابلات.';

  @override
  String get retReplyStudy => 'دراسة؟ هنركّز على لغة الجامعة والأوسبيلدونج.';

  @override
  String get retReplyFamily => 'عيلة وجيران؟ هنركّز على كلام كل يوم.';

  @override
  String get retReplySelf => 'حلو! هنمشي على مواقف كل يوم بالراحة.';

  @override
  String get retNext => 'كمّل';

  @override
  String get retGoalAsk => 'قد إيه في اليوم يريّحك؟';

  @override
  String get retGoalLight => 'خفيف';

  @override
  String get retGoalSteady => 'منتظم';

  @override
  String get retGoalSerious => 'جاد';

  @override
  String get retGoalIntense => 'مكثّف';

  @override
  String get retGoalNote => 'الأرقام تقدير من سرعتك لحد دلوقتي، وبتتغير معاك.';

  @override
  String get retRoutineAsk => 'كمّل الجملة: «لما ... هعمل درس Papo»';

  @override
  String get retAnchorFajr => 'أصلّي الفجر';

  @override
  String get retAnchorCommute => 'أركب المواصلات';

  @override
  String get retAnchorLunch => 'أخلص الغدا';

  @override
  String get retAnchorTea => 'أعمل الشاي';

  @override
  String get retAnchorSleep => 'قبل النوم';

  @override
  String get retTimeAsk => 'الساعة كام تقريبًا؟';

  @override
  String get retExamAsk => 'عندك ميعاد امتحان؟';

  @override
  String get retOptional => '(اختياري)';

  @override
  String get retExamPick => 'اختار اليوم';

  @override
  String get retPromise => 'ده وعدي';

  @override
  String get retReviewTitle => 'مراجعة صغيرة على مقاسك';

  @override
  String get retReviewNote => 'الكلمات اللي بهتت بس، من نموذج الذاكرة.';

  @override
  String get retReviewGo => 'يلا نراجع';

  @override
  String get retStreakAsk => 'برافو! نختار هدف للسلسلة؟';

  @override
  String get retStreakNote =>
      'السلسلة بتكمل بدرس واحد في اليوم. ولو فوّتّ يوم، معاك تجميد ببلاش.';

  @override
  String get retReminderNote =>
      'لما تدوس «ابعتلي»، الموبايل هيسألك يسمح بالإشعارات.';

  @override
  String get retReminderGo => 'ابعتلي التذكير';

  @override
  String get retReminderPreview =>
      'كلمة النهارده: die Haltestelle = المحطة. تقولها في المواصلات؟';

  @override
  String get retPlanReady => 'خطتك جاهزة';

  @override
  String get retFreezeTitle => 'معاك تجميد ببلاش.';

  @override
  String get retFreezeBody => 'لو فوّتّ يوم، السلسلة بتستناك لوحدها.';

  @override
  String get retToMap => 'على الخريطة';

  @override
  String retMinutes(int minutes) {
    return '$minutes دقايق';
  }

  @override
  String retMonths(int months) {
    return 'A1 في ~$months شهور';
  }

  @override
  String retCommitMinutes(int minutes) {
    return 'ألتزم بـ $minutes دقايق';
  }

  @override
  String retWhenThen(String anchor, String time) {
    return '«لما $anchor الساعة $time، هعمل درس Papo.»';
  }

  @override
  String retReviewBody(int count) {
    return 'فيه $count كلمة بهتت شوية. 2–3 دقايق وترجع زي الأول.';
  }

  @override
  String retStreakDays(int days) {
    return '$days يوم';
  }

  @override
  String retCommitStreak(int days) {
    return 'ألتزم بـ $days أيام';
  }

  @override
  String retReminderAsk(String time) {
    return 'أفكّرك الساعة $time؟ رسالة واحدة في اليوم بالكتير.';
  }

  @override
  String retReminderTitle(String time) {
    return 'Papo · $time';
  }

  @override
  String retSummary(int minutes, String anchor, String time, int days) {
    return '$minutes دقايق في اليوم · لما $anchor $time · هدف $days يوم';
  }

  @override
  String retStreakNow(int days) {
    return 'سلسلتك دلوقتي: $days يوم';
  }

  @override
  String get signInRequiredTitle => 'ادخل لتبدأ';

  @override
  String get signInFacebook => 'المتابعة بحساب Facebook';

  @override
  String get exNewWord => 'كلمة جديدة';

  @override
  String get exWordMeaningHint => 'دوس تعرف معناها';

  @override
  String get exSayWordsTitle => 'قل الكلمات بالألماني';

  @override
  String exSayWordsLeft(int count) {
    return 'فاضل $count';
  }

  @override
  String get exSayWordsLater => 'مش دلوقتي';

  @override
  String get failureNotSetUp =>
      'الخدمة دي محتاجة سيرفر Papo، ولسه مش متوصّل في النسخة دي.';

  @override
  String get classRefusedTitle => 'اكتب عنوان للحصة، 3 حروف على الأقل.';

  @override
  String get classRefusedLevel => 'اختار مستوى من A1 لـ B2.';

  @override
  String get classRefusedTime =>
      'الميعاد لازم يكون بعد ربع ساعة على الأقل، وفي خلال شهرين.';

  @override
  String get classRefusedSeats => 'الأماكن من 1 لـ 6 بس.';

  @override
  String get classRefusedPrice => 'اختار سعر من الأسعار الثابتة.';

  @override
  String get classRefusedOverlap =>
      'عندك حصة تانية قريبة من الميعاد ده. اختار ميعاد تاني.';

  @override
  String liveRoomHeader(String level, String title) {
    return 'حصة $level · $title';
  }

  @override
  String liveRoomId(String id) {
    return 'المعرّف: $id';
  }

  @override
  String get liveLeave => 'اطلع من الحصة';

  @override
  String get liveTeacherBadge => 'المدرّس';

  @override
  String get liveSeatEmpty => 'مكان فاضي';

  @override
  String get liveSeatLocked => 'مكان مقفول';

  @override
  String get liveMicOffLabel => 'المايك مقفول';

  @override
  String get liveWelcomeTitle => 'أهلاً بيك في Papo لايف!';

  @override
  String get liveWelcomeBody =>
      'دي حصة تعليمية على Papo. اتكلم ألماني براحتك، واحترم المدرّس وزمايلك، وفريق Papo بيتابع الحصص طول الوقت. لو شفت أي حاجة مش مناسبة بلّغ عنها فورًا.';

  @override
  String get liveCameraNote => 'الكاميرا للمدرّس بس. إنت صوت بس، ومحدش بيشوفك.';

  @override
  String get liveTeacherCameraNote => 'الكاميرا شغالة عندك بس، والطلاب صوت بس.';

  @override
  String get liveChat => 'قول جملة';

  @override
  String get liveChatTitle => 'جمل جاهزة للحصة';

  @override
  String get liveChatNote =>
      'الشات في الحصة جمل جاهزة بس، علشان الحصة آمنة لكل الأعمار.';

  @override
  String get liveReactions => 'تفاعل';

  @override
  String get liveReactionsTitle => 'تفاعل مع الحصة';

  @override
  String get liveReactClap => 'تصفيق';

  @override
  String get liveReactHeart => 'حب';

  @override
  String get liveReactLaugh => 'ضحك';

  @override
  String get liveReactThumb => 'تمام';

  @override
  String get livePhraseHello => 'أهلاً بالجميع';

  @override
  String get livePhraseRepeat => 'ممكن تعيدي تاني؟';

  @override
  String get livePhraseSlower => 'أبطأ شوية لو سمحت';

  @override
  String get livePhraseQuestion => 'عندي سؤال';

  @override
  String get livePhraseUnderstood => 'فهمت';

  @override
  String get livePhraseThanks => 'شكرًا';

  @override
  String get liveReportTitle => 'بلّغ عن إيه؟';

  @override
  String get liveReportAbuse => 'كلام مسيء';

  @override
  String get liveReportInappropriate => 'محتوى مش مناسب';

  @override
  String get liveReportOther => 'حاجة تانية';

  @override
  String get liveReportThanks => 'وصل بلاغك، وفريق Papo هيراجعه دلوقتي.';

  @override
  String get liveEndClass => 'انهي الحصة';

  @override
  String get liveEndConfirm => 'تنهي الحصة لكل الطلاب؟ الغرفة هتتقفل.';

  @override
  String get liveEndYes => 'انهي';

  @override
  String get liveKeep => 'كمّل الحصة';

  @override
  String get liveUnavailableNotSetUpTitle => 'الحصص اللايف لسه مش شغالة هنا';

  @override
  String get liveUnavailableNotSetUpBody =>
      'دخول الغرفة محتاج سيرفر الحصص والصوت، وده لسه مش متوصّل في النسخة دي.';

  @override
  String get liveUnavailableNotSetUpDo =>
      'اتمرن على كلام الحصة مع Papo AI لحد ما الحصص تشتغل.';

  @override
  String get liveUnavailableOfflineTitle => 'مش قادرين نوصل للحصة';

  @override
  String get liveUnavailableOfflineBody =>
      'النت فاصل، أو سيرفر الحصص مش بيرد دلوقتي.';

  @override
  String get liveUnavailableOfflineDo => 'اتأكد من النت وجرّب تاني.';

  @override
  String get liveUnavailableClosedTitle => 'الغرفة مش مفتوحة ليك دلوقتي';

  @override
  String get liveUnavailableClosedBody =>
      'الغرفة بتفتح قبل الحصة بـ 10 دقايق، وللي حاجز الحصة بس.';

  @override
  String get liveUnavailableClosedDo =>
      'احجز الحصة من صفحة الحصص، أو ارجع في ميعادها.';

  @override
  String get liveUnavailableOtherTitle => 'حصلت مشكلة في دخول الحصة';

  @override
  String get liveWhatToDo => 'تعمل إيه؟';

  @override
  String get liveTryAgain => 'جرّب تاني';

  @override
  String get liveBackToClasses => 'ارجع للحصص';

  @override
  String get liveEndedTitle => 'الحصة خلصت';

  @override
  String get liveEndedBody =>
      'شكرًا إنك حضرت! المدرّس هيعلّم على الغلطات اللي محتاجة تمرين، وهتلاقيها في «بعد آخر حصة» في صفحة الحصص.';

  @override
  String get liveEndedPractice => 'اتمرن مع Papo AI';

  @override
  String get liveEndedTeacherTitle => 'خلّصت الحصة';

  @override
  String get liveEndedTeacherBody =>
      'الغرفة اتقفلت لكل الطلاب. شكرًا على وقتك!';

  @override
  String get liveEndedTeacherBack => 'ارجع للوحتي';

  @override
  String get teacherNotSetUpTitle => 'أدوات المدرّسين لسه مش شغالة هنا';

  @override
  String get teacherPendingTitle => 'مستني الموافقة';

  @override
  String teacherPendingBody(String name) {
    return 'طلبك وصل يا $name. فريق Papo بيراجع الطلبات في خلال 3 أيام.';
  }

  @override
  String get teacherStepSent => 'قدّمت الطلب';

  @override
  String get teacherStepReview => 'فريق Papo بيراجع طلبك';

  @override
  String get teacherStepCall => 'مكالمة 15 دقيقة وحصة تجريبية قصيرة';

  @override
  String get teacherStepFirst => 'أول حصة ليك على Papo';

  @override
  String get teacherRefresh => 'حدّث الحالة';

  @override
  String get teacherRejectedTitle => 'طلبك ما اتقبلش المرة دي';

  @override
  String teacherRejectedNote(String note) {
    return 'رسالة فريق Papo: $note';
  }

  @override
  String get teacherRejectedAgain => 'تقدر تعدّل طلبك وتقدّم تاني.';

  @override
  String teacherHello(String name) {
    return 'أهلاً يا $name';
  }

  @override
  String get teacherApprovedLine =>
      'إنت مدرّس معتمد على Papo. اعمل حصصك، وادخل الغرفة في ميعادها.';

  @override
  String get teacherNewClass => 'اعمل حصة';

  @override
  String get teacherMyClasses => 'حصصك الجاية';

  @override
  String get teacherNoClasses => 'لسه ما عملتش حصص. اعمل أول حصة ليك.';

  @override
  String get teacherEnterRoom => 'ادخل الغرفة';

  @override
  String get teacherRoomOpensLater => 'الغرفة بتفتح قبل الحصة بـ 10 دقايق';

  @override
  String get teacherClassMade => 'اتعملت الحصة، وبقت ظاهرة للطلاب.';

  @override
  String get newClassTitle => 'حصة جديدة';

  @override
  String get newClassName => 'عنوان الحصة بالعربي';

  @override
  String get newClassNameDe => 'العنوان بالألماني (اختياري)';

  @override
  String get newClassLevel => 'المستوى';

  @override
  String get newClassKind => 'نوع الحصة';

  @override
  String get newClassDay => 'اليوم';

  @override
  String newClassTime(String time) {
    return 'الساعة $time';
  }

  @override
  String get newClassSeats => 'عدد الطلاب';

  @override
  String get newClassSeatsMore => 'زوّد مكان';

  @override
  String get newClassSeatsLess => 'قلّل مكان';

  @override
  String get newClassPrice => 'السعر';

  @override
  String get newClassPriceNote =>
      'السعر ثابت وظاهر للطلاب قبل الحجز، والإلغاء قبل الحصة بيرجّع الجواهر كلها. الحصص اللي ببلاش مهمة علشان التعلّم ما يتقفلش.';

  @override
  String get newClassCreate => 'اعمل الحصة';

  @override
  String newClassSummary(String day, String time) {
    return '$day الساعة $time · 45 دقيقة';
  }

  @override
  String get adminTitle => 'طلبات المدرّسين';

  @override
  String get adminOnly => 'الصفحة دي لفريق Papo بس.';

  @override
  String get adminEmpty => 'مفيش طلبات دلوقتي.';

  @override
  String get adminPending => 'مستني';

  @override
  String get adminApproved => 'اتوافق';

  @override
  String get adminRejected => 'اترفض';

  @override
  String get adminApprove => 'وافق';

  @override
  String get adminReject => 'ارفض';

  @override
  String adminRejectTitle(String name) {
    return 'ترفض طلب $name؟';
  }

  @override
  String get adminRejectNote => 'سبب قصير للمدرّس (اختياري)';

  @override
  String adminCert(String cert) {
    return 'الشهادة: $cert';
  }

  @override
  String adminApprovedSnack(String name) {
    return 'اتوافق على $name.';
  }

  @override
  String adminRejectedSnack(String name) {
    return 'اترفض طلب $name.';
  }

  @override
  String get adminCancel => 'رجوع';
}

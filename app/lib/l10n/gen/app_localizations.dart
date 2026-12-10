import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// App name in the task switcher.
  ///
  /// In ar, this message translates to:
  /// **'Papo'**
  String get appTitle;

  /// Unit number and CEFR level above the unit title on home.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة {unit} · {level}'**
  String homeUnitLabel(int unit, String level);

  /// Lessons finished in the current unit.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} دروس'**
  String homeLessonsDone(int done, int total);

  /// Bubble above the current lesson node.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get homeNodeStart;

  /// Screen reader label of a finished lesson node.
  ///
  /// In ar, this message translates to:
  /// **'درس {number}، خلص. دوس تعيده'**
  String homeNodeDone(int number);

  /// Screen reader label of the next lesson node.
  ///
  /// In ar, this message translates to:
  /// **'درس {number}، ابدأ'**
  String homeNodeCurrent(int number);

  /// Screen reader label of a locked lesson node.
  ///
  /// In ar, this message translates to:
  /// **'درس {number}، بيتفتح بعد الدرس اللي قبله'**
  String homeNodeLocked(int number);

  /// Lesson whose content is not in this version yet.
  ///
  /// In ar, this message translates to:
  /// **'درس {number}، جاي قريب'**
  String homeNodeSoon(int number);

  /// Chest node, locked.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوحدة: {gems} جوهرة و{freezes} تجميدة. بيتفتح لما تخلص الوحدة'**
  String homeChest(int gems, int freezes);

  /// Streak count for screen readers and the lesson-end card.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{السلسلة: ولا يوم لسه} =1{السلسلة: يوم واحد} =2{السلسلة: يومين} few{السلسلة: {count} أيام} many{السلسلة: {count} يوم} other{السلسلة: {count} يوم}}'**
  String streakDays(int count);

  /// Gems balance for screen readers.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش جواهر لسه} =1{جوهرة واحدة} =2{جوهرتين} few{{count} جواهر} many{{count} جوهرة} other{{count} جوهرة}}'**
  String gemsCount(int count);

  /// XP total.
  ///
  /// In ar, this message translates to:
  /// **'{count} XP'**
  String xpCount(String count);

  /// Shown next to XP and streak until the server confirms them.
  ///
  /// In ar, this message translates to:
  /// **'لسه بيتأكد'**
  String get pendingSync;

  /// Close button label in the lesson top bar.
  ///
  /// In ar, this message translates to:
  /// **'اخرج من الدرس'**
  String get lessonClose;

  /// Screen reader value of the lesson progress bar.
  ///
  /// In ar, this message translates to:
  /// **'خلصت {done} من {total}'**
  String lessonProgress(int done, int total);

  /// Badge on an exercise that comes back at the end.
  ///
  /// In ar, this message translates to:
  /// **'سؤال غلطت فيه قبل كده'**
  String get lessonRetryBadge;

  /// Instruction (base layer, «طبقتين لغة»، «شكل الفصحى البيضاء»).
  ///
  /// In ar, this message translates to:
  /// **'اختر الصورة الصحيحة'**
  String get exPickImageTitle;

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'ترجم هذه الجملة'**
  String get exWordBankTitle;

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الكلمات بالأسفل لتكوين الجملة'**
  String get exWordBankEmpty;

  /// Screen reader label to remove a placed word.
  ///
  /// In ar, this message translates to:
  /// **'شيل {word}'**
  String exWordBankRemove(String word);

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما تسمعه'**
  String get exListenTitle;

  /// Play audio button.
  ///
  /// In ar, this message translates to:
  /// **'اسمع'**
  String get exListenPlay;

  /// Play audio slowly button.
  ///
  /// In ar, this message translates to:
  /// **'بطيء'**
  String get exListenSlow;

  /// Field (base layer).
  ///
  /// In ar, this message translates to:
  /// **'إجابتك بالألمانية'**
  String get exListenField;

  /// Learner cannot listen now; shows the sentence written instead.
  ///
  /// In ar, this message translates to:
  /// **'مش قادر أسمع دلوقتي'**
  String get exListenCantHear;

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'اكتب هذه الجملة:'**
  String get exListenWritten;

  /// Audio missing (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لم يُحمَّل صوت هذا الدرس بعد، فاقرأ الجملة واكتبها.'**
  String get exListenAudioMissing;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'تحقّق'**
  String get check;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueAction;

  /// Try the same exercise again after a hint.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get tryAgain;

  /// Feedback title, correct answer.
  ///
  /// In ar, this message translates to:
  /// **'برافو! إجابة صح'**
  String get fbCorrectTitle;

  /// Label before the answer meaning.
  ///
  /// In ar, this message translates to:
  /// **'معناها:'**
  String get fbCorrectMeaning;

  /// Feedback title, first wrong attempt («تلميح قبل الإجابة»).
  ///
  /// In ar, this message translates to:
  /// **'مش مظبوطة لسه'**
  String get fbHintTitle;

  /// Label before the hint.
  ///
  /// In ar, this message translates to:
  /// **'تلميح:'**
  String get fbHintLabel;

  /// Feedback title when the typed answer is one letter off; a free second look, not a mistake («تلميح قبل الإجابة»).
  ///
  /// In ar, this message translates to:
  /// **'قرّبت أوي!'**
  String get fbNearMissTitle;

  /// Feedback line under «قرّبت أوي!».
  ///
  /// In ar, this message translates to:
  /// **'فيه حرف واحد مختلف. بص على الكلمة تاني وصلّحه.'**
  String get fbNearMissBody;

  /// Small counter over the lesson progress bar, shown from 3 right first tries in a row («احتفال قصير»).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه مفيش صح ورا بعض} =1{صح واحدة} =2{صحّين ورا بعض} few{{count} صح ورا بعض} many{{count} صح ورا بعض} other{{count} صح ورا بعض}}'**
  String lessonInARow(int count);

  /// Lesson-end card that opens Papo AI.
  ///
  /// In ar, this message translates to:
  /// **'اتكلم مع Papo عن اللي اتعلمته'**
  String get doneNextTalkTitle;

  /// Body of the Papo AI card at lesson end («Papo صاحبك مش أداة»).
  ///
  /// In ar, this message translates to:
  /// **'جرّب الكلمات الجديدة في كلام حقيقي، وPapo بيصحح غلطة واحدة في المرة.'**
  String get doneNextTalkBody;

  /// Lesson-end card that opens the live classes tab.
  ///
  /// In ar, this message translates to:
  /// **'حصة لايف مع مدرّس'**
  String get doneNextLiveTitle;

  /// Body of the live card at lesson end («اللايف 6 بالكتير»).
  ///
  /// In ar, this message translates to:
  /// **'6 متعلمين بالكتير، والمدرّس عارف غلطاتك.'**
  String get doneNextLiveBody;

  /// Feedback title, second wrong attempt; shows the answer.
  ///
  /// In ar, this message translates to:
  /// **'قربت جداً!'**
  String get fbRevealTitle;

  /// Label before the correct answer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة الصح:'**
  String get fbRevealAnswer;

  /// Label before the one-line reason.
  ///
  /// In ar, this message translates to:
  /// **'ليه؟'**
  String get fbWhy;

  /// Label before the next-step tip («التصحيح بيقول الخطوة الجاية»).
  ///
  /// In ar, this message translates to:
  /// **'المرة الجاية:'**
  String get fbNextTime;

  /// The missed exercise comes back once at the end.
  ///
  /// In ar, this message translates to:
  /// **'هنرجعله تاني في آخر الدرس.'**
  String get fbComesBack;

  /// Dialog title when leaving a lesson.
  ///
  /// In ar, this message translates to:
  /// **'تحب توقف هنا؟'**
  String get quitTitle;

  /// Calm leave dialog; no guilt («ممنوع العداد وبيع حماية السلسلة», «Papo عمره ما يحسّس بالذنب»).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت كل الأسئلة.} =1{فاضلك سؤال واحد. تقدر تكمّله دلوقتي أو في أي وقت تاني.} =2{فاضلك سؤالين. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.} few{فاضلك {count} أسئلة. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.} many{فاضلك {count} سؤال. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.} other{فاضلك {count} سؤال. تقدر تكمّلهم دلوقتي أو في أي وقت تاني.}}'**
  String quitBody(int count);

  /// Stay in the lesson.
  ///
  /// In ar, this message translates to:
  /// **'كمّل الدرس'**
  String get quitContinue;

  /// Leave the lesson.
  ///
  /// In ar, this message translates to:
  /// **'اخرج'**
  String get quitExit;

  /// Lesson-end title.
  ///
  /// In ar, this message translates to:
  /// **'{perfect, select, true{خلصت الدرس من غير ولا غلطة!} other{خلصت الدرس!}}'**
  String doneTitle(String perfect);

  /// Lead-in of the can-do line («بداية ونهاية حلوة»). Gender select per «select على النوع».
  ///
  /// In ar, this message translates to:
  /// **'{gender, select, female{بقيتي تقدري:} male{بقيت تقدر:} other{بقيت تقدر:}}'**
  String doneCanNow(String gender);

  /// XP earned in this lesson.
  ///
  /// In ar, this message translates to:
  /// **'+{xp} XP'**
  String doneXp(int xp);

  /// New usable words after the lesson («احتفال قصير»).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش كلمات جديدة} =1{+كلمة واحدة تقدر تستخدمها} =2{+كلمتين تقدر تستخدمهم} few{+{count} كلمات تقدر تستخدمها} many{+{count} كلمة تقدر تستخدمها} other{+{count} كلمة تقدر تستخدمها}}'**
  String doneWords(int count);

  /// Device numbers are confirmed by the server later («رقم السيرفر يكسب»).
  ///
  /// In ar, this message translates to:
  /// **'الـ XP والسلسلة بيتأكدوا أول ما يبقى فيه نت.'**
  String get donePendingNote;

  /// Close the lesson-end screen.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get doneOk;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ على الهاتف الآن. أغلق التطبيق وافتحه مجددًا، وتقدّمك السابق محفوظ.'**
  String get failureStorage;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'هذا الدرس غير موجود على هاتفك بعد.'**
  String get failureContent;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت الآن. الدروس تعمل دون إنترنت.'**
  String get failureOffline;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لم يُحمَّل الصوت بعد.'**
  String get failureAudio;

  /// Error (base layer, «أخطاء AppFailure»).
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع من جهتنا، وليس منك. حاول مرة أخرى.'**
  String get failureUnexpected;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get retry;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الرئيسية'**
  String get backHome;

  /// Tab bar: home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// Tab bar: practice.
  ///
  /// In ar, this message translates to:
  /// **'تدريب'**
  String get tabPractice;

  /// Tab bar: AI chat.
  ///
  /// In ar, this message translates to:
  /// **'Papo AI'**
  String get tabAi;

  /// Tab bar: live classes.
  ///
  /// In ar, this message translates to:
  /// **'لايف'**
  String get tabLive;

  /// Tab bar: account.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabMe;

  /// Course flag counter.
  ///
  /// In ar, this message translates to:
  /// **'الكورس: ألماني. المستوى وتحضير Goethe'**
  String get homeCourseLabel;

  /// Plus subscription.
  ///
  /// In ar, this message translates to:
  /// **'Papo Plus'**
  String get plusTitle;

  /// Share of the level done.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% من طريقك لـ {level}'**
  String homeLevelPercent(int percent, String level);

  /// Under 1% of the level done.
  ///
  /// In ar, this message translates to:
  /// **'أول خطوة في طريقك لـ {level}'**
  String homeLevelUnderOne(String level);

  /// Today's minutes against the daily goal («بداية ونهاية حلوة»).
  ///
  /// In ar, this message translates to:
  /// **'النهارده {done} من {goal} دقايق'**
  String homeTodayMinutes(int done, int goal);

  /// Unit guide button.
  ///
  /// In ar, this message translates to:
  /// **'دليل الوحدة {unit}'**
  String homeGuide(int unit);

  /// Grammar card label.
  ///
  /// In ar, this message translates to:
  /// **'درس قواعد:'**
  String get homeGrammarLabel;

  /// Grammar card detail.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقايق · ليه بنقول Ich bin müde'**
  String homeGrammarWhy(int minutes);

  /// Grammar card when finished.
  ///
  /// In ar, this message translates to:
  /// **'خلصته · اتضاف لـ«قواعدي»'**
  String get homeGrammarDone;

  /// Grammar card label for screen readers.
  ///
  /// In ar, this message translates to:
  /// **'درس قواعد {title}، {minutes} دقايق'**
  String homeGrammarCard(String title, int minutes);

  /// Next unit is open.
  ///
  /// In ar, this message translates to:
  /// **'اتفتحت!'**
  String get homeNextOpen;

  /// Next unit is locked.
  ///
  /// In ar, this message translates to:
  /// **'بتتفتح بعد الوحدة دي'**
  String get homeNextLocked;

  /// Chest node, ready.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوحدة جاهز: {gems} جوهرة و{freezes} تجميدة. دوس تفتحه'**
  String homeChestReady(int gems, int freezes);

  /// Chest bubble: fixed reward («الصندوق محتواه باين»).
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة + {freezes} تجميدة'**
  String homeChestReward(int gems, int freezes);

  /// Play a German line; label carries its Arabic meaning.
  ///
  /// In ar, this message translates to:
  /// **'اسمع: {meaning}'**
  String lessonPlayLine(String meaning);

  /// Label (base layer).
  ///
  /// In ar, this message translates to:
  /// **'القاعدة'**
  String get lessonRuleLabel;

  /// Leave a teaching step.
  ///
  /// In ar, this message translates to:
  /// **'فهمت، كمّل'**
  String get lessonGotIt;

  /// Leave the rule table.
  ///
  /// In ar, this message translates to:
  /// **'يلا نتمرن'**
  String get lessonLetsPractice;

  /// Review opened with nothing due («كل حالة مكتوبة»).
  ///
  /// In ar, this message translates to:
  /// **'مفيش كلمات محتاجة مراجعة دلوقتي. كلماتك ثابتة، وهترجعلك لما ييجي ميعادها.'**
  String get reviewNothingDue;

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'أجب بصوتك'**
  String get exSpeakTitle;

  /// Play Papo's question.
  ///
  /// In ar, this message translates to:
  /// **'اسمع سؤال Papo: {meaning}'**
  String exSpeakPlayPrompt(String meaning);

  /// Meaning under Papo's German question.
  ///
  /// In ar, this message translates to:
  /// **'{meaning} (دوس تسمع)'**
  String exSpeakPromptMeaning(String meaning);

  /// Label before the sentence to say.
  ///
  /// In ar, this message translates to:
  /// **'قول:'**
  String get exSpeakSay;

  /// Hear the model sentence.
  ///
  /// In ar, this message translates to:
  /// **'اسمع الجملة'**
  String get exSpeakHearModel;

  /// Why the microphone is needed («الصلاحية في وقتها»).
  ///
  /// In ar, this message translates to:
  /// **'محتاجين الميكروفون علشان نسمع نطقك'**
  String get exSpeakMicWhy;

  /// Calm line before speaking («طمأنة قبل الكلام»).
  ///
  /// In ar, this message translates to:
  /// **'الغلط هنا طبيعي ومفيد، ومحدش سامعك غيري. صوتك بيتحفظ على موبايلك بس.'**
  String get exSpeakReassure;

  /// Allow microphone.
  ///
  /// In ar, this message translates to:
  /// **'تمام، افتح الميكروفون'**
  String get exSpeakMicAllow;

  /// Not now: speaking becomes tap-only.
  ///
  /// In ar, this message translates to:
  /// **'بعدين'**
  String get exSpeakMicLater;

  /// Silent speaking mode.
  ///
  /// In ar, this message translates to:
  /// **'من غير ميكروفون: اسمع الجملة وقولها في سرّك، وبعدين دوس.'**
  String get exSpeakSilentHelp;

  /// Play the sentence in silent mode.
  ///
  /// In ar, this message translates to:
  /// **'اسمع الجملة'**
  String get exSpeakHearSentence;

  /// Learner said the sentence silently.
  ///
  /// In ar, this message translates to:
  /// **'قلتها'**
  String get exSpeakSaidIt;

  /// Start recording.
  ///
  /// In ar, this message translates to:
  /// **'سجّل صوتك'**
  String get exSpeakRecord;

  /// Stop recording.
  ///
  /// In ar, this message translates to:
  /// **'وقّف التسجيل'**
  String get exSpeakStop;

  /// While recording.
  ///
  /// In ar, this message translates to:
  /// **'بسمعك… دوس تاني لما تخلص'**
  String get exSpeakRecording;

  /// Before recording.
  ///
  /// In ar, this message translates to:
  /// **'دوس على المايك وقول الجملة'**
  String get exSpeakTapToTalk;

  /// Instruction (base layer).
  ///
  /// In ar, this message translates to:
  /// **'صِل كل كلمة بمعناها'**
  String get exMatchTitle;

  /// Speaking/matching feedback title, neutral («الكلام من غير X أحمر»).
  ///
  /// In ar, this message translates to:
  /// **'حلو! كمّل كده'**
  String get fbPracticeTitle;

  /// Label before the model sentence.
  ///
  /// In ar, this message translates to:
  /// **'الجملة:'**
  String get fbPracticeModel;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'في ملف الدروس مشكلة، فلم نستخدمه. سيُحمَّل من جديد عند الاتصال بالإنترنت.'**
  String get failureContentCorrupt;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إذنك لهذه الخطوة. يمكنك منحه من إعدادات الهاتف في أي وقت.'**
  String get failurePermission;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لم يكتمل الدخول، ولا مشكلة. يمكنك المتابعة دون حساب وحفظ تقدّمك لاحقًا.'**
  String get failureSignInCancelled;

  /// Error (base layer).
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الدخول الآن. جرّب طريقة أخرى أو بعد قليل، وتقدّمك محفوظ على هاتفك.'**
  String get failureSignIn;

  /// Papo mascot label.
  ///
  /// In ar, this message translates to:
  /// **'Papo، جرو الديب اللي بيعلمك ألماني'**
  String get papoName;

  /// Onboarding progress.
  ///
  /// In ar, this message translates to:
  /// **'خطوة {step} من {total}'**
  String onbStep(int step, int total);

  /// Welcome line.
  ///
  /// In ar, this message translates to:
  /// **'أنا بابو، وهعلمك ألماني'**
  String get onbHello;

  /// Welcome title.
  ///
  /// In ar, this message translates to:
  /// **'اتعلم ألماني في 10 دقايق في اليوم'**
  String get onbPitchTitle;

  /// Welcome body.
  ///
  /// In ar, this message translates to:
  /// **'دروس قصيرة، وشرح قواعد بالعربي، ونطق حقيقي من أول يوم.'**
  String get onbPitchBody;

  /// Start onboarding.
  ///
  /// In ar, this message translates to:
  /// **'يلا نبدأ'**
  String get onbStart;

  /// Open sign-in.
  ///
  /// In ar, this message translates to:
  /// **'عندي حساب بالفعل'**
  String get onbHaveAccount;

  /// Next question.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get onbNext;

  /// Go to the plan.
  ///
  /// In ar, this message translates to:
  /// **'شوف خطتك'**
  String get onbSeePlan;

  /// Reason question («5 أسئلة بالكتير»).
  ///
  /// In ar, this message translates to:
  /// **'بتتعلم ألماني ليه؟'**
  String get onbReasonQ;

  /// Reason option.
  ///
  /// In ar, this message translates to:
  /// **'فيزا لمّ الشمل'**
  String get onbReasonFamily;

  /// Reason option.
  ///
  /// In ar, this message translates to:
  /// **'شغل أو Ausbildung'**
  String get onbReasonWork;

  /// Reason option.
  ///
  /// In ar, this message translates to:
  /// **'دراسة في ألمانيا'**
  String get onbReasonStudy;

  /// Reason option.
  ///
  /// In ar, this message translates to:
  /// **'امتحان Goethe'**
  String get onbReasonGoethe;

  /// Reason option.
  ///
  /// In ar, this message translates to:
  /// **'لنفسي'**
  String get onbReasonSelf;

  /// Target level question.
  ///
  /// In ar, this message translates to:
  /// **'عايز توصل لأنهي مستوى؟'**
  String get onbLevelQ;

  /// Experience question.
  ///
  /// In ar, this message translates to:
  /// **'وتعرف قد إيه ألماني؟'**
  String get onbExperienceQ;

  /// Experience option.
  ///
  /// In ar, this message translates to:
  /// **'أول مرة أتعلم ألماني'**
  String get onbExpNew;

  /// Experience option detail.
  ///
  /// In ar, this message translates to:
  /// **'نبدأ من الحروف والتحيات، مستوى A1'**
  String get onbExpNewSub;

  /// Experience option.
  ///
  /// In ar, this message translates to:
  /// **'عارف شوية'**
  String get onbExpSome;

  /// Experience option detail («اعرف مستواك مش اختبار»).
  ///
  /// In ar, this message translates to:
  /// **'اعرف مستواك في دقيقتين، ونبدأ من مكانك'**
  String get onbExpSomeSub;

  /// Daily minutes question.
  ///
  /// In ar, this message translates to:
  /// **'هتذاكر قد إيه كل يوم؟'**
  String get onbMinutesQ;

  /// Hint under daily minutes.
  ///
  /// In ar, this message translates to:
  /// **'تقدر تغيّره بعدين'**
  String get onbChangeLater;

  /// Minutes option.
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقايق'**
  String onbMinutes(int minutes);

  /// Minutes detail.
  ///
  /// In ar, this message translates to:
  /// **'خفيف'**
  String get onbMinLight;

  /// Minutes detail (default 10).
  ///
  /// In ar, this message translates to:
  /// **'عادي · الأنسب'**
  String get onbMinNormal;

  /// Minutes detail.
  ///
  /// In ar, this message translates to:
  /// **'جد'**
  String get onbMinSerious;

  /// Minutes detail.
  ///
  /// In ar, this message translates to:
  /// **'مكثف'**
  String get onbMinIntense;

  /// Routine anchor question («خطة لما أعمل»).
  ///
  /// In ar, this message translates to:
  /// **'بعد إيه هتعمل درس Papo؟'**
  String get onbAnchorQ;

  /// Anchor option.
  ///
  /// In ar, this message translates to:
  /// **'بعد الفجر'**
  String get onbAnchorFajr;

  /// Anchor option.
  ///
  /// In ar, this message translates to:
  /// **'في المواصلات'**
  String get onbAnchorCommute;

  /// Anchor option.
  ///
  /// In ar, this message translates to:
  /// **'بعد الشغل'**
  String get onbAnchorWork;

  /// Anchor option.
  ///
  /// In ar, this message translates to:
  /// **'بعد العشا'**
  String get onbAnchorDinner;

  /// Exam date question.
  ///
  /// In ar, this message translates to:
  /// **'عندك ميعاد امتحان؟'**
  String get onbExamQ;

  /// Optional marker.
  ///
  /// In ar, this message translates to:
  /// **'(اختياري)'**
  String get onbOptional;

  /// Exam option.
  ///
  /// In ar, this message translates to:
  /// **'خلال 3 شهور'**
  String get onbExam3;

  /// Exam option.
  ///
  /// In ar, this message translates to:
  /// **'خلال 6 شهور'**
  String get onbExam6;

  /// Exam option.
  ///
  /// In ar, this message translates to:
  /// **'لسه محددتش'**
  String get onbExamNone;

  /// Plan title.
  ///
  /// In ar, this message translates to:
  /// **'خطتك جاهزة'**
  String get onbPlanTitle;

  /// Plan in one sentence («5 أسئلة بالكتير»).
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقايق {anchor} كل يوم، لحد {level}.'**
  String onbPlanLine(int minutes, String anchor, String level);

  /// Milestones title («محطات قريبة باينة»).
  ///
  /// In ar, this message translates to:
  /// **'محطاتك'**
  String get onbMilestones;

  /// First milestone.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع ده: تعرّف نفسك وتطلب قهوة.'**
  String get onbMilestoneWeek;

  /// Second milestone.
  ///
  /// In ar, this message translates to:
  /// **'آخر الشهر: تتكلم عن عيلتك وشغلك.'**
  String get onbMilestoneMonth;

  /// A1 milestone.
  ///
  /// In ar, this message translates to:
  /// **'A1 = حوالي 650 كلمة، وده المطلوب لفيزا لمّ الشمل.'**
  String get onbMilestoneA1;

  /// A2 milestone.
  ///
  /// In ar, this message translates to:
  /// **'A2 = حوالي 1300 كلمة.'**
  String get onbMilestoneA2;

  /// B1 milestone.
  ///
  /// In ar, this message translates to:
  /// **'B1 = حوالي 2400 كلمة، و60% في كل جزء من Goethe.'**
  String get onbMilestoneB1;

  /// Honest time («وقت كل مستوى بصراحة»).
  ///
  /// In ar, this message translates to:
  /// **'بصراحة: {level} محتاج حوالي {months} شهر بـ {minutes} دقايق في اليوم. لو زوّدت الوقت، بتوصل أسرع.'**
  String onbHonestTime(String level, int months, int minutes);

  /// Future self («أنا بعد سنة»).
  ///
  /// In ar, this message translates to:
  /// **'إنت بعد سنة: {future}'**
  String onbFutureSelfLine(String future);

  /// Future self.
  ///
  /// In ar, this message translates to:
  /// **'بتتكلم مع عيلتك في ألمانيا من غير مترجم.'**
  String get onbFutureFamily;

  /// Future self.
  ///
  /// In ar, this message translates to:
  /// **'بتعمل مقابلة شغل بالألماني.'**
  String get onbFutureWork;

  /// Future self.
  ///
  /// In ar, this message translates to:
  /// **'بتسجّل في الجامعة وفاهم اللي بيتقال.'**
  String get onbFutureStudy;

  /// Future self.
  ///
  /// In ar, this message translates to:
  /// **'معاك شهادة Goethe في إيدك.'**
  String get onbFutureGoethe;

  /// Future self.
  ///
  /// In ar, this message translates to:
  /// **'بتتفرج على مسلسل ألماني وفاهمه.'**
  String get onbFutureSelf;

  /// Start the first lesson.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول درس (دقيقتين)'**
  String get onbFirstLesson;

  /// Placement check («اعرف مستواك مش اختبار»).
  ///
  /// In ar, this message translates to:
  /// **'اعرف مستواك الأول'**
  String get onbPlacement;

  /// An account comes before the first lesson (ADR-0032).
  ///
  /// In ar, this message translates to:
  /// **'بعدها تدخل بحساب Google أو Facebook ليُحفظ تقدّمك.'**
  String get onbNoAccount;

  /// Returning sign-in title.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك تاني'**
  String get signInWelcomeBack;

  /// Save progress title («أول درس قبل الحساب»).
  ///
  /// In ar, this message translates to:
  /// **'احفظ تقدمك'**
  String get signInSaveTitle;

  /// Sign-in (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لتبقى سلسلتك ودروسك معك على أي هاتف، دون كلمة مرور.'**
  String get signInSaveBody;

  /// Sign-in unavailable: Firebase missing in this build (ADR-0032).
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول غير متاح في هذا الإصدار. حدّث التطبيق وحاول مرة أخرى.'**
  String get signInUnavailable;

  /// Google sign-in.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بحساب Google'**
  String get signInGoogle;

  /// Apple sign-in.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بحساب Apple'**
  String get signInApple;

  /// Close the sheet.
  ///
  /// In ar, this message translates to:
  /// **'بعدين'**
  String get signInLater;

  /// Word of the day («إشعار فيه قيمة»).
  ///
  /// In ar, this message translates to:
  /// **'كلمة النهارده: {de} = {ar}. قولها بصوت عالي مرة.'**
  String ntfWordOfDay(String de, String ar);

  /// Phrase of the day, rotating.
  ///
  /// In ar, this message translates to:
  /// **'{variant, select, 0{جملة النهارده: Guten Morgen! = صباح الخير} 1{جملة النهارده: Wie geht\'s? = عامل إيه؟} other{جملة النهارده: Ich komme aus Ägypten. = أنا من مصر.}}'**
  String ntfPhrase(String variant);

  /// Real due words («إشعار فيه قيمة»).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{كلماتك ثابتة. درس صغير النهارده يكفي.} =1{كلمة واحدة محتاجة مراجعة صغيرة قبل ما تبهت.} =2{كلمتين محتاجين مراجعة صغيرة قبل ما يبهتوا.} few{{count} كلمات محتاجين مراجعة صغيرة قبل ما يبهتوا.} many{{count} كلمة محتاجين مراجعة صغيرة.} other{{count} كلمة محتاجين مراجعة صغيرة.}}'**
  String ntfDueWords(int count);

  /// Next lesson.
  ///
  /// In ar, this message translates to:
  /// **'درس النهارده جاهز: {title}'**
  String ntfTodaysLesson(String title);

  /// New situation («إشعار فيه قيمة»).
  ///
  /// In ar, this message translates to:
  /// **'Papo عنده موقف جديد ليك: {title}'**
  String ntfNewSituation(String title);

  /// Warm come-back, no guilt («إشعارات من غير ذنب», «تقليل الإشعارات المتجاهلة»).
  ///
  /// In ar, this message translates to:
  /// **'{variant, select, 0{إحنا هنا لما تكون جاهز. درس دقيقتين بيرجّعك.} 1{أسبوع جديد، بداية جديدة. Papo مستنيك.} other{شهر جديد. تحب نكمّل من مكانك؟}}'**
  String ntfComeBack(String variant);

  /// Exam reminder the learner asked for («سكوت بعد 30 يوم»).
  ///
  /// In ar, this message translates to:
  /// **'{variant, select, 1{امتحانك بكرة. نوم كويس ومراجعة خفيفة.} 7{امتحانك بعد أسبوع. خلينا نراجع أضعف جزء.} other{امتحانك بعد شهر. وقت حلو لامتحان تجريبي.}}'**
  String ntfExamSoon(String variant);

  /// Review session end title.
  ///
  /// In ar, this message translates to:
  /// **'خلصت المراجعة!'**
  String get doneReviewTitle;

  /// Review tomorrow line.
  ///
  /// In ar, this message translates to:
  /// **'الكلمات دي هترجعلك لما ييجي ميعادها، مش قبله.'**
  String get doneReviewTomorrow;

  /// Grammar card added («كارت لكل قاعدة»).
  ///
  /// In ar, this message translates to:
  /// **'القاعدة دي اتضافت لـ«قواعدي»'**
  String get doneGrammarAdded;

  /// Grammar review note.
  ///
  /// In ar, this message translates to:
  /// **'هترجعلك في مراجعة بعد يومين، علشان تثبت. دوس تشوفها.'**
  String get doneGrammarReview;

  /// Gentle save-progress card («أول درس قبل الحساب»).
  ///
  /// In ar, this message translates to:
  /// **'احفظ تقدمك علشان يفضل معاك على أي موبايل.'**
  String get doneSaveProgress;

  /// Reminder offer («الصلاحية في وقتها»).
  ///
  /// In ar, this message translates to:
  /// **'تحب نفكّرك كل يوم؟'**
  String get reminderAsk;

  /// Reminder offer with routine anchor («الدرس مربوط بالروتين»).
  ///
  /// In ar, this message translates to:
  /// **'تحب نفكّرك {anchor} كل يوم؟'**
  String reminderAskAnchor(String anchor);

  /// «تذكير واحد في اليوم», «تحكم في كل إشعار».
  ///
  /// In ar, this message translates to:
  /// **'تذكير واحد بس في اليوم، في الوقت اللي تختاره. تقدر تقفله في أي وقت.'**
  String get reminderOnlyOne;

  /// Accept reminder.
  ///
  /// In ar, this message translates to:
  /// **'أيوه، فكّرني'**
  String get reminderYes;

  /// Decline reminder.
  ///
  /// In ar, this message translates to:
  /// **'لأ، شكراً'**
  String get reminderNo;

  /// Time picker title.
  ///
  /// In ar, this message translates to:
  /// **'اختار وقت التذكير'**
  String get reminderPickTime;

  /// Reminder saved.
  ///
  /// In ar, this message translates to:
  /// **'تمام. هنفكّرك مرة واحدة في اليوم في الوقت ده.'**
  String get reminderSaved;

  /// My grammar page title.
  ///
  /// In ar, this message translates to:
  /// **'قواعدي'**
  String get grammarMine;

  /// My grammar intro («كارت لكل قاعدة»).
  ///
  /// In ar, this message translates to:
  /// **'كل قاعدة ليها مراجعة في ميعادها، زي الكلمات بالظبط. الأخضر = اتقنت الجزء ده.'**
  String get grammarMineIntro;

  /// Card status.
  ///
  /// In ar, this message translates to:
  /// **'اتعلمتها النهارده'**
  String get grammarLearnedToday;

  /// Card status: learning.
  ///
  /// In ar, this message translates to:
  /// **'بتثبت'**
  String get grammarLearning;

  /// Card status: due.
  ///
  /// In ar, this message translates to:
  /// **'جه ميعاد مراجعتها'**
  String get grammarDue;

  /// Card status: mastered («إمتى المهارة تبقى متقنة»).
  ///
  /// In ar, this message translates to:
  /// **'متقنة'**
  String get grammarMastered;

  /// Card status: future unit.
  ///
  /// In ar, this message translates to:
  /// **'في الوحدة {unit}'**
  String grammarInUnit(int unit);

  /// Card status: lesson exists, not started.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما بدأتهاش'**
  String get grammarNotYet;

  /// Locked card line.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما اتفتحتش'**
  String get grammarNotOpen;

  /// Due line.
  ///
  /// In ar, this message translates to:
  /// **'راجعها النهارده'**
  String get grammarReviewToday;

  /// Next review.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =0{المراجعة النهارده} =1{المراجعة بكرة} =2{المراجعة بعد يومين} few{المراجعة بعد {days} أيام} many{المراجعة بعد {days} يوم} other{المراجعة بعد {days} يوم}}'**
  String grammarReviewIn(int days);

  /// Review a due card.
  ///
  /// In ar, this message translates to:
  /// **'راجع'**
  String get grammarReviewNow;

  /// Start the grammar lesson.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس'**
  String get grammarStart;

  /// Grammar part.
  ///
  /// In ar, this message translates to:
  /// **'الشكل'**
  String get grammarPartForm;

  /// Grammar part.
  ///
  /// In ar, this message translates to:
  /// **'المعنى'**
  String get grammarPartMeaning;

  /// Grammar part.
  ///
  /// In ar, this message translates to:
  /// **'الاستخدام'**
  String get grammarPartUse;

  /// Unit guide title.
  ///
  /// In ar, this message translates to:
  /// **'دليل الوحدة {unit}'**
  String guideTitle(int unit);

  /// Guide intro.
  ///
  /// In ar, this message translates to:
  /// **'أنا لينا! دوس على أي سطر تسمع نطقه.'**
  String get guideIntro;

  /// Words heading.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش كلمات} =1{كلمة واحدة في الوحدة} =2{كلمتين في الوحدة} few{{count} كلمات في الوحدة} many{{count} كلمة في الوحدة} other{{count} كلمة في الوحدة}}'**
  String guideWords(int count);

  /// Back to the path.
  ///
  /// In ar, this message translates to:
  /// **'ارجع للمسار'**
  String get guideStart;

  /// Smart review card.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة ذكية · {minutes} دقايق'**
  String practiceSmartTitle(int minutes);

  /// Smart review detail («خلطة الجلسة اليومية»).
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش كلمات مستحقة} =1{كلمة واحدة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.} =2{كلمتين جه ميعاد مراجعتهم، وتمرين مخلوط في الآخر.} few{{count} كلمات جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.} many{{count} كلمة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.} other{{count} كلمة جه ميعاد مراجعتها، وتمرين مخلوط في الآخر.}}'**
  String practiceSmartBody(int count);

  /// Nothing due («كل حالة مكتوبة»).
  ///
  /// In ar, this message translates to:
  /// **'كلماتك ثابتة دلوقتي. هترجعلك لما ييجي ميعادها، والدرس الجاي مستنيك.'**
  String get practiceNothingDue;

  /// Start smart review.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get practiceStart;

  /// Go to the path.
  ///
  /// In ar, this message translates to:
  /// **'كمّل المسار'**
  String get practiceNextLesson;

  /// Mistakes page.
  ///
  /// In ar, this message translates to:
  /// **'أخطائي'**
  String get practiceMistakes;

  /// Mistakes count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش أسئلة غلطت فيها} =1{سؤال واحد غلطت فيه قبل كده} =2{سؤالين غلطت فيهم قبل كده} few{{count} أسئلة غلطت فيهم قبل كده} many{{count} سؤال غلطت فيهم قبل كده} other{{count} سؤال غلطت فيهم قبل كده}}'**
  String practiceMistakesCount(int count);

  /// Dictionary page.
  ///
  /// In ar, this message translates to:
  /// **'قاموسي'**
  String get practiceDictionary;

  /// Known words.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه مفيش كلمات} =1{كلمة واحدة تعرفها} =2{كلمتين تعرفهم} few{{count} كلمات تعرفها} many{{count} كلمة تعرفها} other{{count} كلمة تعرفها}}'**
  String practiceDictionaryCount(int count);

  /// Grammar cards count.
  ///
  /// In ar, this message translates to:
  /// **'{count} قواعد · {due} جه ميعاد مراجعتها'**
  String practiceGrammarCount(int count, int due);

  /// Listening-only session.
  ///
  /// In ar, this message translates to:
  /// **'استماع بس'**
  String get practiceListening;

  /// Listening detail.
  ///
  /// In ar, this message translates to:
  /// **'تمرين ودن سريع على كلماتك'**
  String get practiceListeningSub;

  /// Stories.
  ///
  /// In ar, this message translates to:
  /// **'القصص'**
  String get practiceStories;

  /// Stories detail («المواسم والأحداث»).
  ///
  /// In ar, this message translates to:
  /// **'رحلة Papo لفيينا، فصل بفصل'**
  String get practiceStoriesSub;

  /// Goethe prep.
  ///
  /// In ar, this message translates to:
  /// **'تحضير Goethe'**
  String get practiceGoethe;

  /// Goethe detail («اعرف مستواك مش اختبار»).
  ///
  /// In ar, this message translates to:
  /// **'اعرف مستواك وامتحان تجريبي'**
  String get practiceGoetheSub;

  /// Challenges and league.
  ///
  /// In ar, this message translates to:
  /// **'التحديات والدوري'**
  String get practiceChallenges;

  /// Challenges left.
  ///
  /// In ar, this message translates to:
  /// **'{left, plural, =0{خلصت تحديات النهارده} =1{فاضل تحدي واحد النهارده} =2{فاضل تحديين النهارده} few{فاضل {left} تحديات النهارده} many{فاضل {left} تحدي النهارده} other{فاضل {left} تحدي النهارده}}'**
  String practiceChallengesSub(int left);

  /// Mistakes intro («التعليق على الشغل مش الشخص»).
  ///
  /// In ar, this message translates to:
  /// **'دي الأسئلة اللي غلطت فيها. الغلط هنا جزء من التعلم.'**
  String get mistakesIntro;

  /// Mistakes empty state.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أسئلة غلطت فيها لسه. أول ما تغلط في حاجة هتلاقيها هنا علشان تراجعها.'**
  String get mistakesEmpty;

  /// Learner's answer.
  ///
  /// In ar, this message translates to:
  /// **'إجابتك: {answer}'**
  String mistakesYouWrote(String answer);

  /// Correct answer.
  ///
  /// In ar, this message translates to:
  /// **'الصح: {answer}'**
  String mistakesRight(String answer);

  /// Redo the lesson.
  ///
  /// In ar, this message translates to:
  /// **'عيد الدرس'**
  String get mistakesRedoLesson;

  /// Mark as understood.
  ///
  /// In ar, this message translates to:
  /// **'فهمتها'**
  String get mistakesGotIt;

  /// Dictionary search.
  ///
  /// In ar, this message translates to:
  /// **'دوّر بالألماني أو بالعربي'**
  String get dictionarySearch;

  /// Dictionary empty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش كلمات في قاموسك. كل كلمة بتتعلمها في الدروس بتتضاف هنا.'**
  String get dictionaryEmpty;

  /// No search match.
  ///
  /// In ar, this message translates to:
  /// **'مفيش كلمة بالاسم ده لسه. هتقابلها في الدروس الجاية!'**
  String get dictionaryNoMatch;

  /// Word due for review.
  ///
  /// In ar, this message translates to:
  /// **'بتبهت'**
  String get dictionaryFading;

  /// Challenges tab.
  ///
  /// In ar, this message translates to:
  /// **'التحديات'**
  String get challengesTab;

  /// League tab.
  ///
  /// In ar, this message translates to:
  /// **'الدوري'**
  String get leagueTab;

  /// Today's challenges.
  ///
  /// In ar, this message translates to:
  /// **'تحديات النهارده'**
  String get challengesToday;

  /// Challenge.
  ///
  /// In ar, this message translates to:
  /// **'خلّص درس'**
  String get challengeLesson;

  /// Challenge.
  ///
  /// In ar, this message translates to:
  /// **'راجع {count} كلمات جه ميعادها'**
  String challengeReview(int count);

  /// Challenge.
  ///
  /// In ar, this message translates to:
  /// **'قول {count} جمل بصوتك'**
  String challengeSpeak(int count);

  /// Challenge progress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {target}'**
  String challengeProgress(int done, int target);

  /// Challenge done.
  ///
  /// In ar, this message translates to:
  /// **'تم · +{xp} XP'**
  String challengeDone(int xp);

  /// Friend challenge («تحديات بتعلّم»).
  ///
  /// In ar, this message translates to:
  /// **'تحدي الأسبوع مع صاحبك'**
  String get challengesFriendTitle;

  /// Friend challenge body.
  ///
  /// In ar, this message translates to:
  /// **'إنت وصاحبك تخلّصوا 10 دروس مع بعض. هدف واحد، مش منافسة.'**
  String get challengesFriendBody;

  /// Invite a friend.
  ///
  /// In ar, this message translates to:
  /// **'ادعي صاحب'**
  String get challengesInvite;

  /// League title.
  ///
  /// In ar, this message translates to:
  /// **'الدوري اختياري'**
  String get leagueOptional;

  /// League rules («دوري آمن»).
  ///
  /// In ar, this message translates to:
  /// **'بتتنافس كل أسبوع مع حوالي 30 واحد في نفس مستواك. فيه صعود بس، ومفيش نزول. وتقدر تقفله في أي وقت.'**
  String get leagueExplain;

  /// Join the league.
  ///
  /// In ar, this message translates to:
  /// **'اشترك في الدوري'**
  String get leagueJoin;

  /// Leave the league.
  ///
  /// In ar, this message translates to:
  /// **'اقفل الدوري (مش هتخسر أي حاجة)'**
  String get leagueLeave;

  /// League week.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =0{الأسبوع بيخلص النهارده} =1{باقي يوم في الأسبوع} =2{باقي يومين في الأسبوع} few{باقي {days} أيام في الأسبوع} many{باقي {days} يوم في الأسبوع} other{باقي {days} يوم في الأسبوع}}'**
  String leagueGroupLine(int days);

  /// Promotion spot.
  ///
  /// In ar, this message translates to:
  /// **'مكان صعود'**
  String get leaguePromotion;

  /// Shop page title.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get shopTitle;

  /// Best streak.
  ///
  /// In ar, this message translates to:
  /// **'أطول سلسلة ليك: {days} يوم'**
  String streakBest(int days);

  /// Fresh start, no loss message («سلسلة بتسامح»).
  ///
  /// In ar, this message translates to:
  /// **'بداية جديدة النهارده. كل يوم بتذاكر فيه بيتحسب.'**
  String get streakFreshStart;

  /// Free protection heading («حماية السلسلة»).
  ///
  /// In ar, this message translates to:
  /// **'حماية سلسلتك (ببلاش)'**
  String get streakProtectFree;

  /// Freezes.
  ///
  /// In ar, this message translates to:
  /// **'تجميد السلسلة · {count}/3'**
  String streakFreezes(int count);

  /// Freezes body.
  ///
  /// In ar, this message translates to:
  /// **'لو فوّت يوم، التجميد بيحمي سلسلتك لوحده. بتبدأ بتجميدتين ببلاش، وبتكسب كمان من التحديات.'**
  String get streakFreezesBody;

  /// Weekend protection.
  ///
  /// In ar, this message translates to:
  /// **'حماية الويكند'**
  String get streakWeekend;

  /// Weekend body.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة والسبت ما بيتحسبوش عليك لو ما ذاكرتش.'**
  String get streakWeekendBody;

  /// Repair.
  ///
  /// In ar, this message translates to:
  /// **'تصليح السلسلة'**
  String get streakRepair;

  /// Repair body.
  ///
  /// In ar, this message translates to:
  /// **'لو اتقطعت، ترجّعها ببلاش خلال 48 ساعة، مرة في الشهر.'**
  String get streakRepairBody;

  /// Repair available.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get streakRepairAvailable;

  /// Repair used.
  ///
  /// In ar, this message translates to:
  /// **'استخدمته الشهر ده'**
  String get streakRepairUsed;

  /// Vacation mode.
  ///
  /// In ar, this message translates to:
  /// **'وضع الإجازة'**
  String get streakVacation;

  /// Vacation body.
  ///
  /// In ar, this message translates to:
  /// **'لحد 14 يوم في السنة السلسلة بتستناك. فاضلك {days} يوم.'**
  String streakVacationBody(int days);

  /// Pause streak («حماية السلسلة»).
  ///
  /// In ar, this message translates to:
  /// **'وقّف السلسلة واقفل إشعاراتها'**
  String get streakPause;

  /// Pause body.
  ///
  /// In ar, this message translates to:
  /// **'لو محتاج راحة. مش هتخسر أي حاجة، وترجّعها وقت ما تحب.'**
  String get streakPauseBody;

  /// Saturday initial.
  ///
  /// In ar, this message translates to:
  /// **'س'**
  String get daySat;

  /// Sunday initial.
  ///
  /// In ar, this message translates to:
  /// **'ح'**
  String get daySun;

  /// Monday initial.
  ///
  /// In ar, this message translates to:
  /// **'ن'**
  String get dayMon;

  /// Tuesday initial.
  ///
  /// In ar, this message translates to:
  /// **'ث'**
  String get dayTue;

  /// Wednesday initial.
  ///
  /// In ar, this message translates to:
  /// **'ر'**
  String get dayWed;

  /// Thursday initial.
  ///
  /// In ar, this message translates to:
  /// **'خ'**
  String get dayThu;

  /// Friday initial.
  ///
  /// In ar, this message translates to:
  /// **'ج'**
  String get dayFri;

  /// Calendar day studied.
  ///
  /// In ar, this message translates to:
  /// **'ذاكرت'**
  String get calStudied;

  /// Calendar today.
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get calToday;

  /// Gem balance.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك: {gems} جوهرة'**
  String shopBalance(int gems);

  /// Where gems come from (ADR-0009, ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'تكسبها من الدروس والمراجعة، أو تيجي مع Plus، أو تشتريها في باقات بسعر ثابت.'**
  String get shopEarnedOnly;

  /// Shop heading.
  ///
  /// In ar, this message translates to:
  /// **'حاجات تقدر تجيبها بجواهرك'**
  String get shopThings;

  /// Confirm purchase.
  ///
  /// In ar, this message translates to:
  /// **'تشتري {name}؟'**
  String shopConfirmTitle(String name);

  /// «السعر ظاهر وثابت».
  ///
  /// In ar, this message translates to:
  /// **'سيُخصم {price} جوهرة. رصيدك بعدها: {after}'**
  String shopConfirmBody(int price, int after);

  /// Not enough gems.
  ///
  /// In ar, this message translates to:
  /// **'ناقصك {missing} جوهرة. بتكسبها من الدروس والمراجعة.'**
  String shopNotEnough(int missing);

  /// Cancel.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get shopNotNow;

  /// Buy.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ'**
  String get shopBuy;

  /// Purchase requested.
  ///
  /// In ar, this message translates to:
  /// **'اتطلبت. هتظهر عندك أول ما السيرفر يأكدها.'**
  String get shopBought;

  /// Chest unlocked.
  ///
  /// In ar, this message translates to:
  /// **'خلّصت الوحدة {unit}، فالصندوق بتاعها اتفتحلك.'**
  String chestUnlocked(int unit);

  /// Chest locked.
  ///
  /// In ar, this message translates to:
  /// **'الصندوق بيتفتح لما تخلّص الوحدة {unit}.'**
  String chestLocked(int unit);

  /// Chest contents heading («الصندوق محتواه باين»).
  ///
  /// In ar, this message translates to:
  /// **'ده اللي جواه:'**
  String get chestInside;

  /// Chest gems.
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة'**
  String chestGems(int gems);

  /// Chest freezes.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{من غير تجميد} =1{تجميدة سلسلة} =2{تجميدتين} few{{count} تجميدات} many{{count} تجميدة} other{{count} تجميدة}}'**
  String chestFreezes(int count);

  /// Claim chest.
  ///
  /// In ar, this message translates to:
  /// **'استلم'**
  String get chestClaim;

  /// Chest claimed.
  ///
  /// In ar, this message translates to:
  /// **'اتضافوا لرصيدك. الصندوق الجاي لما تخلّص الوحدة {next}.'**
  String chestClaimed(int next);

  /// Notifications page.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// Settings (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settingsTitle;

  /// Not signed in.
  ///
  /// In ar, this message translates to:
  /// **'متعلم من غير حساب'**
  String get accountGuest;

  /// Learning since.
  ///
  /// In ar, this message translates to:
  /// **'بيتعلم من {month}'**
  String accountSince(String month);

  /// Goal and unit.
  ///
  /// In ar, this message translates to:
  /// **'هدفك {level} · الوحدة {unit}'**
  String accountLevelLine(String level, int unit);

  /// Skills («تقدير CEFR بمدى»).
  ///
  /// In ar, this message translates to:
  /// **'مستواك في كل مهارة'**
  String get accountSkills;

  /// Practice estimate («تقدير تدريبي»).
  ///
  /// In ar, this message translates to:
  /// **'تقدير تدريبي بمدى، مش رقم واحد. بيتظبط كل ما تتمرن أكتر.'**
  String get accountSkillsNote;

  /// No assessment yet («المستوى من المحطات»).
  ///
  /// In ar, this message translates to:
  /// **'لسه ما قسناش مستواك. اعرف مستواك في دقيقتين.'**
  String get accountMeasureLevel;

  /// Can-do alone.
  ///
  /// In ar, this message translates to:
  /// **'أقدر لوحدي:'**
  String get accountCanAlone;

  /// Stat.
  ///
  /// In ar, this message translates to:
  /// **'أيام ورا بعض'**
  String get accountStatStreak;

  /// Stat.
  ///
  /// In ar, this message translates to:
  /// **'مجموع XP'**
  String get accountStatXp;

  /// Stat.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل بصوتك'**
  String get accountStatRecordings;

  /// Stat.
  ///
  /// In ar, this message translates to:
  /// **'كلمة اتعلمتها'**
  String get accountStatWords;

  /// Kept for you («Papo بيحفظ كلماتك وصوتك»).
  ///
  /// In ar, this message translates to:
  /// **'حاجاتك اللي Papo حافظها'**
  String get accountKept;

  /// Recordings.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلاتك: اسمع نفسك من أول شهر'**
  String get accountRecordings;

  /// Recordings count.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه مفيش تسجيلات} =1{تسجيل واحد} =2{تسجيلين} few{{count} تسجيلات} many{{count} تسجيل} other{{count} تسجيل}}'**
  String accountRecordingsCount(int count);

  /// Export («Papo بيحفظ كلماتك وصوتك»).
  ///
  /// In ar, this message translates to:
  /// **'صدّر كلماتي وتقدمي'**
  String get accountExport;

  /// Monthly summary («ملخص الشهر والسنة»).
  ///
  /// In ar, this message translates to:
  /// **'ملخص الشهر'**
  String get accountMonthly;

  /// Monthly summary sub.
  ///
  /// In ar, this message translates to:
  /// **'اتعلمت إيه الشهر ده'**
  String get accountMonthlySub;

  /// Lessons this month.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه ما خلصتش دروس} =1{خلّصت درس واحد} =2{خلّصت درسين} few{خلّصت {count} دروس} many{خلّصت {count} درس} other{خلّصت {count} درس}}'**
  String accountMonthLessons(int count);

  /// Share («كروت المشاركة»).
  ///
  /// In ar, this message translates to:
  /// **'شارك تقدمك'**
  String get accountShare;

  /// Share sub.
  ///
  /// In ar, this message translates to:
  /// **'كارت لحالة واتساب'**
  String get accountShareSub;

  /// Plus line.
  ///
  /// In ar, this message translates to:
  /// **'دروس أوفلاين واختبارات Goethe تجريبية'**
  String get plusLine;

  /// Share.
  ///
  /// In ar, this message translates to:
  /// **'شارك'**
  String get shareNow;

  /// Share text.
  ///
  /// In ar, this message translates to:
  /// **'بتعلم ألماني مع Papo'**
  String get shareCardText;

  /// Recordings empty.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش تسجيلات. أول تمرين كلام هيتحفظ هنا علشان تسمع نفسك بعدين.'**
  String get recordingsEmpty;

  /// «الصوت من غير بصمة» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'هذه التسجيلات على هاتفك فقط، ولا يسمعها أحد غيرك ما لم تصدّرها.'**
  String get recordingsPrivacy;

  /// Delete recording.
  ///
  /// In ar, this message translates to:
  /// **'امسح التسجيل'**
  String get recordingsDelete;

  /// Section.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsAccount;

  /// Not signed in.
  ///
  /// In ar, this message translates to:
  /// **'تقدّمك محفوظ على هذا الهاتف فقط'**
  String get settingsNotSignedIn;

  /// Signed in.
  ///
  /// In ar, this message translates to:
  /// **'تقدّمك محفوظ ومتزامن'**
  String get settingsSignedIn;

  /// Sign in.
  ///
  /// In ar, this message translates to:
  /// **'احفظ تقدّمك'**
  String get settingsSignIn;

  /// Sign out.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get settingsSignOut;

  /// Section.
  ///
  /// In ar, this message translates to:
  /// **'التعلّم'**
  String get settingsLearning;

  /// Daily goal.
  ///
  /// In ar, this message translates to:
  /// **'الهدف اليومي'**
  String get settingsDailyGoal;

  /// Daily limit («حدود المتعلم لنفسه»).
  ///
  /// In ar, this message translates to:
  /// **'حد أقصى يومي'**
  String get settingsDailyLimit;

  /// Daily limit sub.
  ///
  /// In ar, this message translates to:
  /// **'عند الوصول إليه يقترح Papo استراحة.'**
  String get settingsDailyLimitSub;

  /// No limit.
  ///
  /// In ar, this message translates to:
  /// **'بلا حد'**
  String get settingsNoLimit;

  /// Quiet hours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات الهدوء'**
  String get settingsQuietHours;

  /// «الإشعار في وقت المذاكرة».
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات من العاشرة مساءً حتى التاسعة صباحًا، ولا وقت صلاة الجمعة.'**
  String get settingsQuietHoursSub;

  /// Vacation.
  ///
  /// In ar, this message translates to:
  /// **'حتى 14 يومًا في السنة تنتظرك فيها السلسلة.'**
  String get settingsVacationSub;

  /// Section («تحكم في كل إشعار»).
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get settingsNotifications;

  /// Reminder time.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير'**
  String get settingsReminderTime;

  /// «الصلاحية في وقتها».
  ///
  /// In ar, this message translates to:
  /// **'لم تختر وقتًا، فلن نرسل تذكيرًا.'**
  String get settingsReminderNone;

  /// Change.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get settingsChange;

  /// Notification kind.
  ///
  /// In ar, this message translates to:
  /// **'تذكير المذاكرة (مرة يوميًا)'**
  String get ntfKindDaily;

  /// Notification kind.
  ///
  /// In ar, this message translates to:
  /// **'كلمة اليوم'**
  String get ntfKindWord;

  /// Notification kind.
  ///
  /// In ar, this message translates to:
  /// **'الحصص المباشرة التي حجزتها'**
  String get ntfKindLive;

  /// Notification kind.
  ///
  /// In ar, this message translates to:
  /// **'الأصدقاء'**
  String get ntfKindFriends;

  /// Notification kind.
  ///
  /// In ar, this message translates to:
  /// **'ملخّص الأسبوع'**
  String get ntfKindWeekly;

  /// «تحكم في كل إشعار».
  ///
  /// In ar, this message translates to:
  /// **'إيقاف الإشعارات أسبوعًا'**
  String get settingsMuteWeek;

  /// Muted.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا، لا إشعارات لمدة أسبوع.'**
  String get settingsMutedWeek;

  /// Section.
  ///
  /// In ar, this message translates to:
  /// **'الصوت والمظهر'**
  String get settingsLook;

  /// Sound.
  ///
  /// In ar, this message translates to:
  /// **'الأصوات'**
  String get settingsSound;

  /// Haptics.
  ///
  /// In ar, this message translates to:
  /// **'الاهتزاز'**
  String get settingsHaptics;

  /// Haptics sub.
  ///
  /// In ar, this message translates to:
  /// **'منفصل عن الصوت'**
  String get settingsHapticsSub;

  /// «احتفال قصير».
  ///
  /// In ar, this message translates to:
  /// **'احتفالات أقل'**
  String get settingsFewerCelebrations;

  /// «اختيار التباعد».
  ///
  /// In ar, this message translates to:
  /// **'مسافات أوسع بين الحروف والأسطر'**
  String get settingsSpacing;

  /// «اختيار التباعد» sub.
  ///
  /// In ar, this message translates to:
  /// **'تسهّل القراءة لكثيرين'**
  String get settingsSpacingSub;

  /// Section.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية وبياناتك'**
  String get settingsPrivacy;

  /// Privacy policy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get settingsPrivacyPolicy;

  /// «مسح الحساب».
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب وكل بياناتي'**
  String get settingsDeleteAccount;

  /// «مسح الحساب».
  ///
  /// In ar, this message translates to:
  /// **'يمكنك أيضًا طلب الحذف من صفحة papo.app/delete-account'**
  String get settingsDeleteWeb;

  /// Delete confirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف كل شيء؟'**
  String get settingsDeleteTitle;

  /// Delete body.
  ///
  /// In ar, this message translates to:
  /// **'سنحذف حسابك وتقدّمك وتسجيلاتك من هاتفك ومن خوادمنا ومن أي شركة نعمل معها. لا يمكن التراجع عن هذه الخطوة.'**
  String get settingsDeleteBody;

  /// Confirm delete.
  ///
  /// In ar, this message translates to:
  /// **'احذف'**
  String get settingsDeleteConfirm;

  /// Deleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف كل شيء.'**
  String get settingsDeleted;

  /// Plus headline.
  ///
  /// In ar, this message translates to:
  /// **'Plus بيوصلك أسرع، والمجاني فاضل مجاني'**
  String get plusHeadline;

  /// Payment (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الدروس والمراجعة والسلسلة مجانية دائمًا، بلا طاقة ولا قلوب.'**
  String get plusFreeStaysFree;

  /// Feature.
  ///
  /// In ar, this message translates to:
  /// **'كل الوحدات تتنزل وتشتغل من غير نت'**
  String get plusFeatOffline;

  /// Plus feature (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'Papo AI كل يوم من غير جواهر'**
  String get plusFeatAi;

  /// Feature («امتحان تجريبي كامل»).
  ///
  /// In ar, this message translates to:
  /// **'امتحانات Goethe تجريبية كاملة'**
  String get plusFeatMock;

  /// Plan.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get plusMonthly;

  /// Plan sub.
  ///
  /// In ar, this message translates to:
  /// **'تلغيه في أي وقت'**
  String get plusMonthlySub;

  /// Plan.
  ///
  /// In ar, this message translates to:
  /// **'سنوي'**
  String get plusYearly;

  /// Plan sub («شكل التسعير»).
  ///
  /// In ar, this message translates to:
  /// **'حوالي نص سعر الشهري لو اتحسب على السنة'**
  String get plusYearlySub;

  /// Exam pack («شكل التسعير»).
  ///
  /// In ar, this message translates to:
  /// **'باقة امتحان Goethe'**
  String get plusExamPack;

  /// Exam pack sub.
  ///
  /// In ar, this message translates to:
  /// **'3 لـ 6 شهور فيها امتحانات تجريبية'**
  String get plusExamPackSub;

  /// Best value tag.
  ///
  /// In ar, this message translates to:
  /// **'الأوفر'**
  String get plusBestValue;

  /// Start trial.
  ///
  /// In ar, this message translates to:
  /// **'جرّب 7 أيام مجانًا'**
  String get plusTryFree;

  /// Buy.
  ///
  /// In ar, this message translates to:
  /// **'اشترِ الباقة'**
  String get plusBuy;

  /// Store unavailable.
  ///
  /// In ar, this message translates to:
  /// **'المتجر غير متاح الآن. حاول مرة أخرى عند الاتصال بالإنترنت.'**
  String get plusStoreUnavailable;

  /// «الثقة في الدفع».
  ///
  /// In ar, this message translates to:
  /// **'سنذكّرك قبل تحوّل التجربة إلى اشتراك بيومين. يمكنك الإلغاء بلمسة واحدة من صفحة المتجر.'**
  String get plusTrialTerms;

  /// «طرق الدفع», «فوترة المتجر جوه التطبيق».
  ///
  /// In ar, this message translates to:
  /// **'الدفع داخل التطبيق عبر Google Play أو App Store فقط، وقد يتاح من رصيد الهاتف.'**
  String get plusPaymentNote;

  /// «الثقة في الدفع».
  ///
  /// In ar, this message translates to:
  /// **'إدارة الاشتراك أو إلغاؤه'**
  String get plusCancel;

  /// Tab.
  ///
  /// In ar, this message translates to:
  /// **'الأصحاب'**
  String get socialTabFriends;

  /// Tab.
  ///
  /// In ar, this message translates to:
  /// **'الأوسمة'**
  String get socialTabBadges;

  /// Social headline («التعاون أساس»).
  ///
  /// In ar, this message translates to:
  /// **'المذاكرة مع صحابك أحلى'**
  String get socialHeadline;

  /// «إضافة الأصحاب بلينك».
  ///
  /// In ar, this message translates to:
  /// **'ابعت لصاحبك لينك الدعوة أو خليه يصوّر الـ QR. مفيش بحث بالاسم ولا برقم الموبايل.'**
  String get socialInviteHint;

  /// Copy invite.
  ///
  /// In ar, this message translates to:
  /// **'انسخ لينك الدعوة'**
  String get socialCopyLink;

  /// Show QR.
  ///
  /// In ar, this message translates to:
  /// **'اعرض الـ QR'**
  String get socialShowQr;

  /// QR label.
  ///
  /// In ar, this message translates to:
  /// **'كود QR للدعوة'**
  String get socialQrLabel;

  /// Copied.
  ///
  /// In ar, this message translates to:
  /// **'اتنسخ اللينك'**
  String get socialCopied;

  /// No friends.
  ///
  /// In ar, this message translates to:
  /// **'لسه مفيش أصحاب. ابعت لينك لحد بيتعلم ألماني زيك.'**
  String get socialNoFriends;

  /// Friend stats («السلسلة للأصحاب بس»).
  ///
  /// In ar, this message translates to:
  /// **'سلسلة {streak} يوم · {xp} XP الأسبوع ده'**
  String socialFriendLine(int streak, int xp);

  /// Cheer («التعاون أساس»).
  ///
  /// In ar, this message translates to:
  /// **'شجّعه'**
  String get socialCheer;

  /// Chat.
  ///
  /// In ar, this message translates to:
  /// **'مراسلة'**
  String get socialChat;

  /// Badges hint («ممنوع العشوائية»).
  ///
  /// In ar, this message translates to:
  /// **'كل وسام بييجي من حاجة اتعلمتها، مش من حظ.'**
  String get socialBadgesHint;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'أول درس'**
  String get badgeFirstLesson;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'أول 10 كلمات'**
  String get badgeFirstWords;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'أول جملة بصوتك'**
  String get badgeFirstSpeaking;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع ورا بعض'**
  String get badgeStreak7;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'شهر ورا بعض'**
  String get badgeStreak30;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'50 كلمة'**
  String get badgeWords50;

  /// Badge.
  ///
  /// In ar, this message translates to:
  /// **'خلّصت وحدة'**
  String get badgeUnitDone;

  /// Badge («إمتى المهارة تبقى متقنة»).
  ///
  /// In ar, this message translates to:
  /// **'أول قاعدة متقنة'**
  String get badgeGrammar;

  /// Earned.
  ///
  /// In ar, this message translates to:
  /// **'اتكسب'**
  String get badgeEarned;

  /// Empty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش إشعارات'**
  String get noticesEmpty;

  /// Empty body.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة جديدة دلوقتي.'**
  String get noticesEmptyBody;

  /// Notice.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوحدة جاهز تفتحه'**
  String get noticeChest;

  /// Notice.
  ///
  /// In ar, this message translates to:
  /// **'فيه قاعدة جه ميعاد مراجعتها'**
  String get noticeGrammarDue;

  /// Notice.
  ///
  /// In ar, this message translates to:
  /// **'كلمة النهارده'**
  String get noticeWordOfDay;

  /// Chat menu.
  ///
  /// In ar, this message translates to:
  /// **'خيارات'**
  String get chatMore;

  /// Report («أمان الرسايل»).
  ///
  /// In ar, this message translates to:
  /// **'بلّغ'**
  String get chatReport;

  /// Block («أمان الرسايل»).
  ///
  /// In ar, this message translates to:
  /// **'احظر'**
  String get chatBlock;

  /// After report/block.
  ///
  /// In ar, this message translates to:
  /// **'شكراً. هنراجع ده.'**
  String get chatThanks;

  /// «أمان الرسايل» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'المحادثة الكتابية لمن هم في الثامنة عشرة فأكثر. يمكنك تشجيع أصدقائك والقيام بتحديات معهم دون محادثة.'**
  String get chatAdultOnly;

  /// Adult confirmation.
  ///
  /// In ar, this message translates to:
  /// **'عندي 18 سنة أو أكتر'**
  String get chatIamAdult;

  /// Chat rules.
  ///
  /// In ar, this message translates to:
  /// **'اكتبوا بالألماني، وPapo هيصحّحلك بهدوء. الحظر والبلاغ من زرار الخيارات.'**
  String get chatRules;

  /// Papo correction.
  ///
  /// In ar, this message translates to:
  /// **'Papo: الأصح {fix}'**
  String chatPapoFix(String fix);

  /// Chat field.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بالألماني'**
  String get chatWriteGerman;

  /// Send.
  ///
  /// In ar, this message translates to:
  /// **'ابعت'**
  String get chatSend;

  /// Placement page («اعرف مستواك مش اختبار»).
  ///
  /// In ar, this message translates to:
  /// **'اعرف مستواك'**
  String get placementTitle;

  /// Placement intro.
  ///
  /// In ar, this message translates to:
  /// **'تعرف ألماني قبل كده؟'**
  String get placementIntroTitle;

  /// Placement body.
  ///
  /// In ar, this message translates to:
  /// **'دقيقتين بس، 6 أسئلة، وبنحدد إنت تبدأ منين. لو مش عارف إجابة، دوس «مش عارف»، ومفيش أي عقاب.'**
  String get placementIntroBody;

  /// Skip placement.
  ///
  /// In ar, this message translates to:
  /// **'لأ، هبدأ من الأول'**
  String get placementFromStart;

  /// Next.
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get placementNext;

  /// Don't know (no penalty).
  ///
  /// In ar, this message translates to:
  /// **'مش عارف'**
  String get placementDontKnow;

  /// Placement result.
  ///
  /// In ar, this message translates to:
  /// **'مستواك التقريبي: {level}'**
  String placementResult(String level);

  /// Correct count.
  ///
  /// In ar, this message translates to:
  /// **'{right} من {total} إجابات صح'**
  String placementRight(int right, int total);

  /// «تقدير تدريبي», «تقدير CEFR بمدى».
  ///
  /// In ar, this message translates to:
  /// **'ده تقدير تدريبي للقراية والسمع. الكتابة والكلام بنقيسهم في الامتحان التجريبي.'**
  String get placementPracticeNote;

  /// Readiness label.
  ///
  /// In ar, this message translates to:
  /// **'جاهزيتك لـ'**
  String get goetheReadyFor;

  /// «تقدير تدريبي» label.
  ///
  /// In ar, this message translates to:
  /// **'تقدير تدريبي'**
  String get goethePracticeEstimate;

  /// Weakest part and plan («امتحان تجريبي كامل»).
  ///
  /// In ar, this message translates to:
  /// **'أضعف جزء: {part}. خطتك: {minutes} دقيقة في اليوم، أغلبها على {part}.'**
  String goetheWeakest(String part, int minutes);

  /// No exam date.
  ///
  /// In ar, this message translates to:
  /// **'ما حددتش ميعاد امتحان'**
  String get goetheNoDate;

  /// Exam countdown («امتحان تجريبي كامل»).
  ///
  /// In ar, this message translates to:
  /// **'{weeks, plural, =0{امتحانك الأسبوع ده} =1{امتحانك بعد أسبوع} =2{امتحانك بعد أسبوعين} few{امتحانك بعد {weeks} أسابيع} many{امتحانك بعد {weeks} أسبوع} other{امتحانك بعد {weeks} أسبوع}}'**
  String goetheWeeksLeft(int weeks);

  /// Move exam earlier.
  ///
  /// In ar, this message translates to:
  /// **'قدّم الميعاد أسبوع'**
  String get goetheEarlier;

  /// Move exam later.
  ///
  /// In ar, this message translates to:
  /// **'أخّر الميعاد أسبوع'**
  String get goetheLater;

  /// Exam parts.
  ///
  /// In ar, this message translates to:
  /// **'أجزاء الامتحان'**
  String get goetheParts;

  /// Part not measured.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما اتقاسش'**
  String get goetheNotMeasured;

  /// Part percent.
  ///
  /// In ar, this message translates to:
  /// **'{percent}%'**
  String goethePartPercent(int percent);

  /// Pass line («مؤشر الجاهزية»).
  ///
  /// In ar, this message translates to:
  /// **'الخط على كل جزء = حد النجاح. {rule}'**
  String goethePassLine(String rule);

  /// A1 rule.
  ///
  /// In ar, this message translates to:
  /// **'في A1 لازم 60% من المجموع، وتدخل كل الأجزاء.'**
  String get goethePassA1;

  /// B1 rule.
  ///
  /// In ar, this message translates to:
  /// **'في B1 لازم 60% في كل جزء لوحده.'**
  String get goethePassB1;

  /// Full mock («امتحان تجريبي كامل»).
  ///
  /// In ar, this message translates to:
  /// **'امتحان تجريبي كامل بالتوقيت'**
  String get goetheFullMock;

  /// Redo placement.
  ///
  /// In ar, this message translates to:
  /// **'اعرف مستواك تاني'**
  String get goethePlacementAgain;

  /// «تقدير تدريبي» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'هذا تقدير تدريبي من تمارينك، وليس تقييمًا رسميًا من معهد Goethe.'**
  String get goetheDisclaimer;

  /// Skill.
  ///
  /// In ar, this message translates to:
  /// **'السمع'**
  String get skillHoeren;

  /// Skill.
  ///
  /// In ar, this message translates to:
  /// **'القراية'**
  String get skillLesen;

  /// Skill.
  ///
  /// In ar, this message translates to:
  /// **'الكتابة'**
  String get skillSchreiben;

  /// Skill.
  ///
  /// In ar, this message translates to:
  /// **'الكلام'**
  String get skillSprechen;

  /// Mock intro («بوابة المستوى»).
  ///
  /// In ar, this message translates to:
  /// **'امتحان تجريبي بشكل Modellsatz وبالتوقيت. الأسئلة دي جديدة ومش من التمارين.'**
  String get mockIntro;

  /// «لغة الامتحان».
  ///
  /// In ar, this message translates to:
  /// **'كلمات الامتحان نفسه'**
  String get mockExamWords;

  /// Mock duration.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {minutes} دقيقة'**
  String mockMinutes(int minutes);

  /// Start mock.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الامتحان التجريبي'**
  String get mockStart;

  /// Time left.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {minutes} دقيقة'**
  String mockTimeLeft(int minutes);

  /// Plays left.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلصت مرات السماع} =1{اسمع (فاضل مرة واحدة)} =2{اسمع (فاضل مرتين)} few{اسمع (فاضل {count} مرات)} many{اسمع (فاضل {count} مرة)} other{اسمع (فاضل {count} مرة)}}'**
  String mockPlaysLeft(int count);

  /// Speaking checklist.
  ///
  /// In ar, this message translates to:
  /// **'قول الكلام ده بصوتك، وبعدين علّم على اللي قلته.'**
  String get mockSpeakTick;

  /// Next part.
  ///
  /// In ar, this message translates to:
  /// **'الجزء اللي بعده'**
  String get mockNextPart;

  /// Finish.
  ///
  /// In ar, this message translates to:
  /// **'خلّص وشوف النتيجة'**
  String get mockFinish;

  /// Mock total.
  ///
  /// In ar, this message translates to:
  /// **'المجموع: {percent}%'**
  String mockResultTitle(int percent);

  /// Above pass line.
  ///
  /// In ar, this message translates to:
  /// **'فوق خط النجاح في الامتحان التجريبي ده.'**
  String get mockAbovePass;

  /// Below pass line, calm.
  ///
  /// In ar, this message translates to:
  /// **'لسه تحت خط النجاح. ده طبيعي، وخطتك هتركّز على الأضعف.'**
  String get mockBelowPass;

  /// Weakest part.
  ///
  /// In ar, this message translates to:
  /// **'أضعف جزء: {part}. هنزوّد تمارينه في خطتك.'**
  String mockWeakest(String part);

  /// Chapter label.
  ///
  /// In ar, this message translates to:
  /// **'الفصل 1 · في المدينة (مع الوحدة 1)'**
  String get storiesChapter1;

  /// Seasonal event («المواسم والأحداث»).
  ///
  /// In ar, this message translates to:
  /// **'جاي قريب: {title}'**
  String storiesSeasonSoon(String title);

  /// Story not written yet.
  ///
  /// In ar, this message translates to:
  /// **'جاية قريب'**
  String get storiesSoon;

  /// Story done.
  ///
  /// In ar, this message translates to:
  /// **'خلصتها · اقراها تاني'**
  String get storiesDoneAgain;

  /// New story.
  ///
  /// In ar, this message translates to:
  /// **'جديدة'**
  String get storiesNew;

  /// Story subtitle.
  ///
  /// In ar, this message translates to:
  /// **'{title} · {minutes} دقايق'**
  String storiesMinutes(String title, int minutes);

  /// Leave story.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من القصة؟'**
  String get storyLeaveTitle;

  /// Leave body, no loss.
  ///
  /// In ar, this message translates to:
  /// **'مش هتخسر حاجة، وتقدر تكمّلها وقت ما تحب.'**
  String get storyLeaveBody;

  /// Stay.
  ///
  /// In ar, this message translates to:
  /// **'كمّل القصة'**
  String get storyContinue;

  /// Right answer.
  ///
  /// In ar, this message translates to:
  /// **'صح! {why}'**
  String storyRight(String why);

  /// Wrong, no penalty.
  ///
  /// In ar, this message translates to:
  /// **'قريبة… ارجع اقرا الحوار وجرّب تاني'**
  String get storyAlmost;

  /// Finish story.
  ///
  /// In ar, this message translates to:
  /// **'خلّص القصة'**
  String get storyFinish;

  /// Story done.
  ///
  /// In ar, this message translates to:
  /// **'خلّصت القصة!'**
  String get storyDone;

  /// First-try count.
  ///
  /// In ar, this message translates to:
  /// **'{right} من {total} أسئلة صح من أول مرة'**
  String storyFirstTry(int right, int total);

  /// New words.
  ///
  /// In ar, this message translates to:
  /// **'كلمات جديدة اتضافت لقاموسك'**
  String get storyNewWords;

  /// Speaker.
  ///
  /// In ar, this message translates to:
  /// **'لينا'**
  String get storyLina;

  /// Speaker.
  ///
  /// In ar, this message translates to:
  /// **'كريم'**
  String get storyKarim;

  /// Show translation.
  ///
  /// In ar, this message translates to:
  /// **'ترجمة'**
  String get storyTranslate;

  /// Hide translation.
  ///
  /// In ar, this message translates to:
  /// **'اخفي الترجمة'**
  String get storyHideTranslation;

  /// AI offline.
  ///
  /// In ar, this message translates to:
  /// **'Papo AI محتاج نت. الدروس والمراجعة شغالين عادي من غير نت.'**
  String get aiOffline;

  /// AI disabled until revenue («تكلفة الباك إند», «ميزانية الـ AI»).
  ///
  /// In ar, this message translates to:
  /// **'Papo AI لسه بيتجهّز وهيتفتح قريب. لحد دلوقتي اتمرن على الكلام في الدروس.'**
  String get aiDisabled;

  /// «موافقة قبل الـ AI».
  ///
  /// In ar, this message translates to:
  /// **'قبل أن نبدأ'**
  String get aiConsentTitle;

  /// «الصوت من غير بصمة», «موافقة قبل الـ AI» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'Papo AI ذكاء اصطناعي. ليرد عليك، تُرسَل رسائلك وصوتك إلى خادم Papo وإلى شركة الذكاء الاصطناعي المذكورة أدناه، ولا تُحفظ لديها ولا تُستخدم في التدريب، ويُحذف الصوت بعد تحويله إلى نص. يمكنك سحب الموافقة من الإعدادات في أي وقت.'**
  String get aiConsentBody;

  /// Agree.
  ///
  /// In ar, this message translates to:
  /// **'أوافق، لنبدأ'**
  String get aiConsentAgree;

  /// AI intro («تقدير تدريبي», «Papo AI مساحة آمنة»).
  ///
  /// In ar, this message translates to:
  /// **'أنا Papo AI، ذكاء اصطناعي بيساعدك تتمرن على الألماني. الغلط هنا متوقع، ومفيش حاجة بتتقيّم.'**
  String get aiIntro;

  /// Memory («Papo AI بيفتكرك»).
  ///
  /// In ar, this message translates to:
  /// **'أنا فاكر:'**
  String get aiMemory;

  /// Memory level.
  ///
  /// In ar, this message translates to:
  /// **'مستواك {level}.'**
  String aiMemoryLevel(String level);

  /// Recurring mistake.
  ///
  /// In ar, this message translates to:
  /// **'بتقول {wrong} بدل {right}.'**
  String aiMemoryMistake(String wrong, String right);

  /// Scenarios («مواقف العرب في ألمانيا»).
  ///
  /// In ar, this message translates to:
  /// **'اتمرّن على موقف'**
  String get aiPracticeSituation;

  /// Session review («Papo AI ما بيقاطعش»).
  ///
  /// In ar, this message translates to:
  /// **'أهم 3 غلطات من المكالمة دي'**
  String get aiReviewTitle;

  /// End session.
  ///
  /// In ar, this message translates to:
  /// **'خلّص وشوف أهم غلطاتك'**
  String get aiEndSession;

  /// Attach image.
  ///
  /// In ar, this message translates to:
  /// **'ابعت صورة'**
  String get aiAttach;

  /// Gallery.
  ///
  /// In ar, this message translates to:
  /// **'صورة من المعرض'**
  String get aiFromGallery;

  /// Camera.
  ///
  /// In ar, this message translates to:
  /// **'صوّر بالكاميرا'**
  String get aiFromCamera;

  /// Voice input.
  ///
  /// In ar, this message translates to:
  /// **'اتكلم'**
  String get aiSpeak;

  /// AI label on replies («تقدير تدريبي»).
  ///
  /// In ar, this message translates to:
  /// **'Papo AI · ذكاء اصطناعي'**
  String get aiLabel;

  /// Unsure correction («مراجعة تانية للتصحيح»).
  ///
  /// In ar, this message translates to:
  /// **'ممكن يكون الأصح: {fix}'**
  String aiMaybe(String fix);

  /// Correction («نصحّح الغلط بس»).
  ///
  /// In ar, this message translates to:
  /// **'{original} ← الأصح {fixed}'**
  String aiFix(String original, String fixed);

  /// Translate («سرعة كلام Papo AI»).
  ///
  /// In ar, this message translates to:
  /// **'ترجم'**
  String get aiTranslate;

  /// Slower («سرعة كلام Papo AI»).
  ///
  /// In ar, this message translates to:
  /// **'أبطأ'**
  String get aiSlower;

  /// Report correction («مراجعة تانية للتصحيح»).
  ///
  /// In ar, this message translates to:
  /// **'التصحيح ده غلط؟'**
  String get aiWrongFix;

  /// Live tab title.
  ///
  /// In ar, this message translates to:
  /// **'حصص لايف'**
  String get liveTitle;

  /// «اللايف 6 بالكتير».
  ///
  /// In ar, this message translates to:
  /// **'مدرسين حقيقيين، و6 طلاب بالكتير في الحصة'**
  String get liveSubtitle;

  /// Tab.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get liveTabAll;

  /// Tab.
  ///
  /// In ar, this message translates to:
  /// **'حصصي'**
  String get liveTabMine;

  /// No bookings.
  ///
  /// In ar, this message translates to:
  /// **'لسه محجزتش أي حصة.'**
  String get liveNoneBooked;

  /// No bookings hint.
  ///
  /// In ar, this message translates to:
  /// **'اختار حصة من «الكل» واحجزها.'**
  String get liveNoneBookedHint;

  /// «Papo AI مساحة آمنة» after class.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش غلطات من آخر حصة} =1{المدرّس علّم على غلطة واحدة. اتمرن عليها مع Papo AI.} =2{المدرّس علّم على غلطتين. اتمرن عليهم مع Papo AI.} few{المدرّس علّم على {count} غلطات. اتمرن عليهم مع Papo AI.} many{المدرّس علّم على {count} غلطة. اتمرن عليهم مع Papo AI.} other{المدرّس علّم على {count} غلطة. اتمرن عليهم مع Papo AI.}}'**
  String liveAfterClass(int count);

  /// Teacher CTA.
  ///
  /// In ar, this message translates to:
  /// **'إنت مدرّس ألماني؟ ابدأ حصصك على Papo'**
  String get liveTeacherCta;

  /// Live now.
  ///
  /// In ar, this message translates to:
  /// **'بدأت من {minutes} دقيقة · {taken} من {max}'**
  String liveStarted(int minutes, int taken, int max);

  /// Seats, no fake scarcity («السعر ظاهر وثابت»).
  ///
  /// In ar, this message translates to:
  /// **'{taken} من {max}'**
  String liveSeats(int taken, int max);

  /// Teacher line.
  ///
  /// In ar, this message translates to:
  /// **'{name} · ★ {rating}'**
  String liveTeacherLine(String name, String rating);

  /// Free class.
  ///
  /// In ar, this message translates to:
  /// **'ببلاش'**
  String get liveFree;

  /// Class price (ADR-0004).
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة'**
  String livePrice(int gems);

  /// Join.
  ///
  /// In ar, this message translates to:
  /// **'ادخل الحصة'**
  String get liveJoin;

  /// Prep («Papo AI مساحة آمنة»).
  ///
  /// In ar, this message translates to:
  /// **'جهّز نفسك قبل الحصة مع Papo AI'**
  String get livePrep;

  /// Prep short.
  ///
  /// In ar, this message translates to:
  /// **'جهّز نفسك مع Papo AI'**
  String get livePrepShort;

  /// Class full.
  ///
  /// In ar, this message translates to:
  /// **'الحصة كملت'**
  String get liveFull;

  /// Book.
  ///
  /// In ar, this message translates to:
  /// **'احجز'**
  String get liveBook;

  /// Book confirm.
  ///
  /// In ar, this message translates to:
  /// **'تحجز «{title}»؟'**
  String liveBookTitle(String title);

  /// Room title.
  ///
  /// In ar, this message translates to:
  /// **'الحصة'**
  String get liveRoomTitle;

  /// Report content.
  ///
  /// In ar, this message translates to:
  /// **'بلّغ عن محتوى'**
  String get liveReport;

  /// Mic ask («طمأنة قبل الكلام», «تقليل قلق الكلام»).
  ///
  /// In ar, this message translates to:
  /// **'Papo محتاج إذن الميكروفون علشان تتكلم في الحصة. الغلط هنا طبيعي ومفيد، وإنت اللي بتقرر إمتى تطلع على المايك.'**
  String get liveMicWhy;

  /// Seat label.
  ///
  /// In ar, this message translates to:
  /// **'المايك مفتوح'**
  String get liveMicOnLabel;

  /// Seat label.
  ///
  /// In ar, this message translates to:
  /// **'إيده مرفوعة'**
  String get liveHandUpLabel;

  /// Me.
  ///
  /// In ar, this message translates to:
  /// **'إنت'**
  String get liveYou;

  /// «تقليل قلق الكلام».
  ///
  /// In ar, this message translates to:
  /// **'محدش هيطلّعك على المايك غصب عنك. ارفع إيدك لما تحب تتكلم.'**
  String get liveReassure;

  /// Mic on.
  ///
  /// In ar, this message translates to:
  /// **'افتح المايك'**
  String get liveMicOn;

  /// Mic off.
  ///
  /// In ar, this message translates to:
  /// **'اقفل المايك'**
  String get liveMicOff;

  /// Raise hand.
  ///
  /// In ar, this message translates to:
  /// **'ارفع إيدك'**
  String get liveHandUp;

  /// Lower hand.
  ///
  /// In ar, this message translates to:
  /// **'نزّل إيدك'**
  String get liveHandDown;

  /// Teacher page (P13).
  ///
  /// In ar, this message translates to:
  /// **'إنت مدرّس؟'**
  String get teacherTitle;

  /// Teacher headline.
  ///
  /// In ar, this message translates to:
  /// **'اشتغل مع Papo'**
  String get teacherHeadline;

  /// Teacher pitch («منافسنا السنتر ومعهد Goethe»).
  ///
  /// In ar, this message translates to:
  /// **'إنت بتدّي الحصة، وPapo AI بيدّي طلابك وقت كلام أكتر بين حصصك. الحصة بتروح للكلام والنطق، مش للشرح من الأول.'**
  String get teacherPitch;

  /// Fact.
  ///
  /// In ar, this message translates to:
  /// **'6 طلاب بالكتير'**
  String get teacherFact6;

  /// Fact.
  ///
  /// In ar, this message translates to:
  /// **'45 دقيقة الحصة'**
  String get teacherFact45;

  /// Fact.
  ///
  /// In ar, this message translates to:
  /// **'لوحة بغلطات كل طالب'**
  String get teacherFactBoard;

  /// Apply.
  ///
  /// In ar, this message translates to:
  /// **'قدّم في 3 خطوات'**
  String get teacherApply;

  /// Field.
  ///
  /// In ar, this message translates to:
  /// **'اسمك'**
  String get teacherName;

  /// Field.
  ///
  /// In ar, this message translates to:
  /// **'بتدرّس أنهي مستوى؟'**
  String get teacherLevels;

  /// Field.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحصص'**
  String get teacherKinds;

  /// Kind.
  ///
  /// In ar, this message translates to:
  /// **'دواير كلام'**
  String get teacherKindSpeaking;

  /// Kind.
  ///
  /// In ar, this message translates to:
  /// **'تحضير Goethe'**
  String get teacherKindGoethe;

  /// Kind.
  ///
  /// In ar, this message translates to:
  /// **'نطق'**
  String get teacherKindPronunciation;

  /// Field.
  ///
  /// In ar, this message translates to:
  /// **'شهادتك في الألماني'**
  String get teacherCert;

  /// After applying.
  ///
  /// In ar, this message translates to:
  /// **'بعد ما تقدّم: مكالمة 15 دقيقة مع فريق Papo، وحصة تجريبية قصيرة. ردّنا في خلال 3 أيام.'**
  String get teacherAfter;

  /// Submit.
  ///
  /// In ar, this message translates to:
  /// **'قدّم'**
  String get teacherSubmit;

  /// Missing fields.
  ///
  /// In ar, this message translates to:
  /// **'محتاجين اسمك وشهادتك علشان نراجع الطلب.'**
  String get teacherFillAll;

  /// Application sent.
  ///
  /// In ar, this message translates to:
  /// **'وصلنا طلبك. هنرد عليك في خلال 3 أيام.'**
  String get teacherSent;

  /// Teacher review.
  ///
  /// In ar, this message translates to:
  /// **'إنت كمان بتراجع الشرح'**
  String get teacherReviewTitle;

  /// «خط إنتاج المحتوى», «مراجعة تانية للتصحيح».
  ///
  /// In ar, this message translates to:
  /// **'شرح القواعد للعرب في Papo بيكتبه أو بيراجعه مدرّس، والتصحيحات اللي الطلاب بيعترضوا عليها بتوصلك تراجعها.'**
  String get teacherReviewBody;

  /// «الصوت من غير بصمة».
  ///
  /// In ar, this message translates to:
  /// **'بتشوف نص الغلطة بس. صوت الطلاب مش بيتحفظ عندك.'**
  String get teacherPrivacy;

  /// Dashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحتي'**
  String get teacherBoard;

  /// Suggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح للحصة: {text}'**
  String teacherSuggestion(String text);

  /// Recurring mistakes.
  ///
  /// In ar, this message translates to:
  /// **'غلطات طلابك اللي بتتكرر'**
  String get teacherRecurring;

  /// Disputed corrections.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{مفيش تصحيحات محتاجة رأيك} =1{تصحيح واحد محتاج رأيك} =2{تصحيحين محتاجين رأيك} few{{count} تصحيحات محتاجة رأيك} many{{count} تصحيح محتاج رأيك} other{{count} تصحيح محتاج رأيك}}'**
  String teacherToReview(int count);

  /// ADR-0010: daily free budget used (base layer).
  ///
  /// In ar, this message translates to:
  /// **'انتهت رسائل Papo AI المجانية لهذا اليوم. تعود غدًا، والدروس متاحة الآن.'**
  String get failureDailyLimit;

  /// «الفلوس والصغيرين» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'شراء الجواهر يحتاج إلى موافقة وليّ الأمر أولًا.'**
  String get failureNeedsParent;

  /// «الفلوس والصغيرين» monthly cap (base layer).
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى حدّ الشراء لهذا الشهر. يمكنك الشراء مجددًا في الشهر القادم.'**
  String get failureMonthlyCap;

  /// Not enough gems (base layer).
  ///
  /// In ar, this message translates to:
  /// **'رصيد الجواهر لا يكفي. تكسب جواهر من الدروس والمراجعة.'**
  String get failureNotEnoughGems;

  /// ADR-0012 empty state title (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لم تُنزَّل الدروس بعد'**
  String get contentEmptyTitle;

  /// ADR-0012, «كل حالة مكتوبة» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إلى الإنترنت مرة واحدة لتنزيل الدروس. بعدها تعمل دون إنترنت.'**
  String get contentEmptyBody;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'نزّل الدروس'**
  String get contentDownload;

  /// Checking the CDN (base layer).
  ///
  /// In ar, this message translates to:
  /// **'نتحقّق من الدروس الجديدة…'**
  String get contentChecking;

  /// «التعلم أوفلاين»: ask before mobile data (base layer).
  ///
  /// In ar, this message translates to:
  /// **'أنت متصل ببيانات الهاتف. حجم التنزيل {size} ميجابايت تقريبًا.'**
  String contentMobileAsk(String size);

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'نزّل الآن'**
  String get contentDownloadNow;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'انتظر الواي فاي'**
  String get contentWaitWifi;

  /// «شريط تنزيل حقيقي» real progress (base layer).
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنزيل… {percent}%'**
  String contentDownloading(int percent);

  /// ADR-0009 section title.
  ///
  /// In ar, this message translates to:
  /// **'باقات الجواهر'**
  String get gemPacksTitle;

  /// «الجواهر للحاجات الاختيارية», «السعر ظاهر وثابت», «فوترة المتجر جوه التطبيق» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الدفع عن طريق المتجر فقط، والسعر ثابت. الجواهر لا تشتري دروسًا ولا تلميحات ولا نقاط XP.'**
  String get gemPacksRules;

  /// «الفلوس والصغيرين» cap (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لمن هم دون 18 سنة: باقة واحدة في الشهر. اشتريت {used} من {cap} هذا الشهر.'**
  String gemPacksMinorCap(int cap, int used);

  /// Pack name.
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة'**
  String gemPackName(int gems);

  /// «الفلوس والصغيرين» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'موافقة وليّ الأمر'**
  String get gemParentTitle;

  /// «الفلوس والصغيرين» ⚖️ (base layer).
  ///
  /// In ar, this message translates to:
  /// **'لأنك لم تؤكد أن عمرك 18 سنة أو أكثر، يجب أن يوافق وليّ أمرك على الشراء. اطلب منه أن يقرأ هذا ويضغط الزر بنفسه. الحد باقة واحدة في الشهر.'**
  String get gemParentBody;

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'أنا وليّ الأمر وأوافق'**
  String get gemParentYes;

  /// «السعر ظاهر وثابت» confirm.
  ///
  /// In ar, this message translates to:
  /// **'شراء {gems} جوهرة'**
  String gemConfirmTitle(int gems);

  /// «الجواهر للحاجات الاختيارية», «السعر ظاهر وثابت» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'ستدفع {price} عن طريق المتجر، وتحصل على {gems} جوهرة. الجواهر لشكل Papo والقصص والتجميدات والهدايا فقط.'**
  String gemConfirmBody(String price, int gems);

  /// Button.
  ///
  /// In ar, this message translates to:
  /// **'ادفع {price}'**
  String gemConfirmBuy(String price);

  /// After the server credited a pack (base layer).
  ///
  /// In ar, this message translates to:
  /// **'وصلت جواهرك.'**
  String get gemCredited;

  /// Semantics label (base layer).
  ///
  /// In ar, this message translates to:
  /// **'فيديو المدرّس'**
  String get liveTeacherVideo;

  /// «هدايا اللايف» button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'هدية للمدرّس'**
  String get liveGiftButton;

  /// «هدايا اللايف» sheet title (base layer).
  ///
  /// In ar, this message translates to:
  /// **'اختر هدية بسعر ثابت'**
  String get liveGiftTitle;

  /// Gift price.
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة'**
  String liveGiftPrice(int gems);

  /// «هدايا اللايف» (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الهدية اختيارية ولا تغيّر شيئًا في الحصة.'**
  String get liveGiftNote;

  /// «السعر ظاهر وثابت» confirm (base layer).
  ///
  /// In ar, this message translates to:
  /// **'إرسال «{name}» إلى المدرّس مقابل {gems} جوهرة؟'**
  String liveGiftConfirm(String name, int gems);

  /// Button (base layer).
  ///
  /// In ar, this message translates to:
  /// **'أرسل'**
  String get liveGiftSend;

  /// After sending (base layer).
  ///
  /// In ar, this message translates to:
  /// **'وصلت هديتك للمدرّس. شكرًا!'**
  String get liveGiftSent;

  /// ADR-0010 daily limit, Papo's voice.
  ///
  /// In ar, this message translates to:
  /// **'خلّصنا كلام النهارده ببلاش. نكمّل بكرة، ولحد دلوقتي الدروس مستنياك.'**
  String get aiDailyLimit;

  /// «موافقة قبل الـ AI»: the company is named.
  ///
  /// In ar, this message translates to:
  /// **'الشركة: {name}'**
  String aiConsentProvider(String name);

  /// ADR-0010 (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الاستخدام مجاني ضمن حد يومي.'**
  String get aiConsentFree;

  /// ADR-0010 turns left, Papo's voice.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{خلّصنا رسايل النهارده} =1{فاضل رسالة واحدة ببلاش النهارده} =2{فاضل رسالتين ببلاش النهارده} few{فاضل {count} رسايل ببلاش النهارده} many{فاضل {count} رسالة ببلاش النهارده} other{فاضل {count} رسالة ببلاش النهارده}}'**
  String aiTurnsLeft(int count);

  /// Settings switch (base layer).
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get settingsDarkMode;

  /// Settings switch detail (base layer).
  ///
  /// In ar, this message translates to:
  /// **'ألوان داكنة مريحة في الإضاءة الخافتة.'**
  String get settingsDarkModeSub;

  /// Streak page title; its one door is in حسابي («باب واحد لكل صفحة»).
  ///
  /// In ar, this message translates to:
  /// **'سلسلتي'**
  String get streakTitle;

  /// Account row and page title for friends and badges («باب واحد لكل صفحة»).
  ///
  /// In ar, this message translates to:
  /// **'الأصحاب والأوسمة'**
  String get accountSocial;

  /// Account row detail for friends and badges.
  ///
  /// In ar, this message translates to:
  /// **'أصحابك وأوسمتك في مكان واحد'**
  String get accountSocialSub;

  /// Price and balance before paying («السعر ظاهر وثابت»).
  ///
  /// In ar, this message translates to:
  /// **'{price} جوهرة · معاك {gems}'**
  String gatePriceLine(int price, int gems);

  /// How many gems are missing and how many new lessons earn them («الميزات بالجواهر مش بالأيام»).
  ///
  /// In ar, this message translates to:
  /// **'ناقصك {missing} جوهرة، يعني {lessons, plural, =0{أقل من درس} =1{درس جديد واحد} =2{درسين جداد} few{{lessons} دروس جديدة} many{{lessons} درس جديد} other{{lessons} درس جديد}}'**
  String gateMissing(int missing, int lessons);

  /// First way to get gems: learn («الجواهر على تعلّم حقيقي»).
  ///
  /// In ar, this message translates to:
  /// **'اكسبها من درس'**
  String get gateEarn;

  /// Opens the gem packs sheet in place («باب واحد لكل صفحة»).
  ///
  /// In ar, this message translates to:
  /// **'باقات الجواهر'**
  String get gateBuyGems;

  /// Papo AI day pass explanation (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'الكلام مع Papo AI بيفتح يوم كامل بـ {price} جوهرة. أول يوم كان ببلاش، وفي Plus كل يوم من غير جواهر.'**
  String aiGateBody(int price);

  /// Pay today's Papo AI day.
  ///
  /// In ar, this message translates to:
  /// **'افتح النهارده بـ {price} جوهرة'**
  String aiGatePay(int price);

  /// Confirm before gems are taken («السعر ظاهر وثابت»).
  ///
  /// In ar, this message translates to:
  /// **'تفتح Papo AI النهارده؟'**
  String get aiGateConfirmTitle;

  /// Papo AI free first day (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'النهارده أول يوم كلام، ببلاش'**
  String get aiTrialToday;

  /// Papo AI included with Plus (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'مفتوح كل يوم مع Plus'**
  String get aiPlusToday;

  /// Live classes priced in gems (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'كل حصة سعرها بالجواهر مكتوب عليها، والإلغاء قبل ما تبدأ بيرجّعها كلها.'**
  String get liveGemsNote;

  /// Story before its unit: free with the unit, or early for gems («الميزات بالجواهر مش بالأيام»).
  ///
  /// In ar, this message translates to:
  /// **'مع الوحدة {unit} · أو {price} 💎'**
  String storiesEarlyTag(int unit, int price);

  /// Early story dialog title.
  ///
  /// In ar, this message translates to:
  /// **'القصة دي من الوحدة {unit}'**
  String storiesEarlyTitle(int unit);

  /// Why the story waits for its unit («الطريقة الصح هي الافتراضية»).
  ///
  /// In ar, this message translates to:
  /// **'فيها كلام هتتعلمه في الوحدة {unit}. هتتفتح ببلاش لما توصلها، أو تقدر تفتحها دلوقتي.'**
  String storiesEarlyBody(int unit);

  /// Open a story early for gems.
  ///
  /// In ar, this message translates to:
  /// **'افتحها بـ {price} جوهرة'**
  String storiesEarlyOpen(int price);

  /// Plus monthly gems (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'{gems} جوهرة كل شهر للحصص والقصص'**
  String plusFeatGems(int gems);

  /// Bubble above the ready unit chest.
  ///
  /// In ar, this message translates to:
  /// **'افتح الصندوق!'**
  String get homeChestOpenNow;

  /// Screen reader label of the claimed chest.
  ///
  /// In ar, this message translates to:
  /// **'صندوق الوحدة اتفتح'**
  String get homeChestClaimed;

  /// Tap on the locked chest («الصندوق محتواه باين»).
  ///
  /// In ar, this message translates to:
  /// **'الصندوق بيتفتح لما تخلّص كل دروس الوحدة، واللي جواه مكتوب فوقه.'**
  String get homeChestLockedHint;

  /// Tap on a locked lesson: what to do first («كل حالة مكتوبة»).
  ///
  /// In ar, this message translates to:
  /// **'الدرس ده بيتفتح لما تخلّص اللي قبله.'**
  String get homeNodeLockedHint;

  /// Tap on a lesson not published yet.
  ///
  /// In ar, this message translates to:
  /// **'الدرس ده لسه بيتكتب، وهينزل قريب.'**
  String get homeNodeSoonHint;

  /// Under Papo's name in the call: it says it is AI («تقدير تدريبي») and what is happening.
  ///
  /// In ar, this message translates to:
  /// **'ذكاء اصطناعي · {phase}'**
  String aiCallSub(String phase);

  /// Call phase: Papo is talking.
  ///
  /// In ar, this message translates to:
  /// **'بيتكلم…'**
  String get aiPhasePapo;

  /// Call phase: the learner's turn.
  ///
  /// In ar, this message translates to:
  /// **'دورك، اتكلم'**
  String get aiPhaseYou;

  /// Call phase: recording.
  ///
  /// In ar, this message translates to:
  /// **'بيسمعك…'**
  String get aiPhaseRec;

  /// Call phase: waiting for Papo's reply.
  ///
  /// In ar, this message translates to:
  /// **'بيفكر…'**
  String get aiPhaseThink;

  /// Replay Papo's last line.
  ///
  /// In ar, this message translates to:
  /// **'تاني'**
  String get aiAgain;

  /// Ask for an idea of what to say.
  ///
  /// In ar, this message translates to:
  /// **'ساعدني'**
  String get aiHelp;

  /// Help toast in the call.
  ///
  /// In ar, this message translates to:
  /// **'احكي لـ Papo عن يومك، أو ابدأ بـ: Heute habe ich…'**
  String get aiHelpHint;

  /// Toast when slow speech is turned on («سرعة كلام Papo AI»).
  ///
  /// In ar, this message translates to:
  /// **'Papo هيتكلم أبطأ'**
  String get aiSlowOn;

  /// Toast when slow speech is turned off.
  ///
  /// In ar, this message translates to:
  /// **'رجع للسرعة العادية'**
  String get aiSlowOff;

  /// Talk button label.
  ///
  /// In ar, this message translates to:
  /// **'اتكلم'**
  String get aiTalk;

  /// Talk button label while recording.
  ///
  /// In ar, this message translates to:
  /// **'خلّصت كلامي'**
  String get aiTalkDone;

  /// Hint under the talk button.
  ///
  /// In ar, this message translates to:
  /// **'دوس واتكلم'**
  String get aiTalkTap;

  /// Hint under the talk button while recording.
  ///
  /// In ar, this message translates to:
  /// **'دوس لما تخلص'**
  String get aiTalkStop;

  /// Hint under the talk button while waiting.
  ///
  /// In ar, this message translates to:
  /// **'Papo بيرد'**
  String get aiTalkWait;

  /// Keyboard toggle in the call.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بدل ما تتكلم'**
  String get aiKeyboard;

  /// Mute Papo's voice.
  ///
  /// In ar, this message translates to:
  /// **'اكتم صوت Papo'**
  String get aiMute;

  /// Unmute Papo's voice.
  ///
  /// In ar, this message translates to:
  /// **'شغّل صوت Papo'**
  String get aiUnmute;

  /// Memory sheet title («Papo AI بيفتكرك»).
  ///
  /// In ar, this message translates to:
  /// **'Papo فاكر عنك'**
  String get aiMemoryTitle;

  /// Memory sheet note («معمول علشانك إنت»).
  ///
  /// In ar, this message translates to:
  /// **'ده اللي بيخلي كل مكالمة معمولة علشانك.'**
  String get aiMemoryBody;

  /// Memory row label.
  ///
  /// In ar, this message translates to:
  /// **'مستواك'**
  String get aiMemoryLevelLabel;

  /// Memory row label: what the learner often gets wrong.
  ///
  /// In ar, this message translates to:
  /// **'بيوقعك'**
  String get aiMemoryTripsLabel;

  /// Memory row when nothing is known yet.
  ///
  /// In ar, this message translates to:
  /// **'لسه بنتعرف على بعض'**
  String get aiMemoryNothing;

  /// Close a sheet.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get aiOk;

  /// Transcript sheet title.
  ///
  /// In ar, this message translates to:
  /// **'نص المكالمة'**
  String get aiTranscriptTitle;

  /// Transcript sheet note («Papo AI ما بيقاطعش»).
  ///
  /// In ar, this message translates to:
  /// **'الغلطات هنراجعها سوا في آخر المكالمة.'**
  String get aiTranscriptNote;

  /// Under a learner line with a mistake.
  ///
  /// In ar, this message translates to:
  /// **'فيها حاجة هنراجعها في الآخر'**
  String get aiFlagged;

  /// Chip that opens the review sheet.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{غلطة نراجعها} =2{غلطتين نراجعهم} few{{count} غلطات نراجعها} many{{count} غلطة نراجعها} other{{count} غلطة نراجعها}}'**
  String aiReviewChip(int count);

  /// Review sheet title.
  ///
  /// In ar, this message translates to:
  /// **'نراجعها سوا'**
  String get aiReviewTogether;

  /// Review sheet note («تلميح قبل الإجابة»).
  ///
  /// In ar, this message translates to:
  /// **'صلّحها في دماغك الأول، وبعدين دوس. مفيش درجات هنا.'**
  String get aiReviewHow;

  /// Under a hidden correction.
  ///
  /// In ar, this message translates to:
  /// **'دوس تشوف الصح'**
  String get aiReviewReveal;

  /// Review sheet footer («المراجعة على فترات»).
  ///
  /// In ar, this message translates to:
  /// **'دخلوا مراجعتك، وPapo هيفتحهم معاك تاني في وقتهم.'**
  String get aiReviewSaved;

  /// Papo's first German line in a new call.
  ///
  /// In ar, this message translates to:
  /// **'Hallo! Schön, dich zu sehen. Wie war dein Tag?'**
  String get aiGreetingDe;

  /// Arabic of Papo's first line.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً! مبسوط إني شايفك. يومك كان عامل إزاي؟'**
  String get aiGreetingAr;

  /// Level filter chip.
  ///
  /// In ar, this message translates to:
  /// **'{level}'**
  String liveFilterLevel(String level);

  /// Filter chip: my booked classes.
  ///
  /// In ar, this message translates to:
  /// **'حصصي ({count})'**
  String liveFilterMine(int count);

  /// Filter chip: talk circles.
  ///
  /// In ar, this message translates to:
  /// **'دواير كلام'**
  String get liveFilterTalk;

  /// Class kind tag.
  ///
  /// In ar, this message translates to:
  /// **'حصة جماعية'**
  String get liveKindGroup;

  /// Class kind tag.
  ///
  /// In ar, this message translates to:
  /// **'دايرة كلام'**
  String get liveKindTalk;

  /// Class kind tag.
  ///
  /// In ar, this message translates to:
  /// **'كورس كامل'**
  String get liveKindCourse;

  /// Class day: today.
  ///
  /// In ar, this message translates to:
  /// **'النهارده'**
  String get liveToday;

  /// Class day: tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'بكرة'**
  String get liveTomorrow;

  /// Seats left on a class card (no fake scarcity: the real count, «السعر ظاهر وثابت»).
  ///
  /// In ar, this message translates to:
  /// **'فاضل {left} من {max} أماكن'**
  String liveSeatsLeft(int left, int max);

  /// Book button with the gem price.
  ///
  /// In ar, this message translates to:
  /// **'احجز · {gems} 💎'**
  String liveBookPrice(int gems);

  /// Book button for a free class.
  ///
  /// In ar, this message translates to:
  /// **'احجز · ببلاش'**
  String get liveBookFree;

  /// Booked class button; tap to cancel.
  ///
  /// In ar, this message translates to:
  /// **'محجوزة ✓'**
  String get liveBooked;

  /// Under the teacher's name on the live-now card.
  ///
  /// In ar, this message translates to:
  /// **'مدرّس معتمد'**
  String get liveCertified;

  /// Prep card title.
  ///
  /// In ar, this message translates to:
  /// **'جهّز نفسك قبل الحصة'**
  String get livePrepTitle;

  /// Prep card body («Papo AI مساحة آمنة»).
  ///
  /// In ar, this message translates to:
  /// **'5 دقايق مع Papo AI على كلمات الحصة. محدش سامعك غيره.'**
  String get livePrepBody;

  /// After-class card title.
  ///
  /// In ar, this message translates to:
  /// **'بعد آخر حصة'**
  String get liveAfterTitle;

  /// Book sheet row.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get liveBookSheetPrice;

  /// Book sheet row.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك بعد الحجز'**
  String get liveBookSheetAfter;

  /// Balance after booking when gems are short.
  ///
  /// In ar, this message translates to:
  /// **'مش كفاية'**
  String get liveBookSheetNotEnough;

  /// Confirm booking.
  ///
  /// In ar, this message translates to:
  /// **'احجز بـ {gems} جوهرة'**
  String liveBookSheetConfirm(int gems);

  /// Not enough gems to book.
  ///
  /// In ar, this message translates to:
  /// **'محتاج {gems} جوهرة كمان'**
  String liveBookSheetNeed(int gems);

  /// After booking.
  ///
  /// In ar, this message translates to:
  /// **'اتحجزت! هنفكرك قبلها بـ15 دقيقة'**
  String get liveBookedToast;

  /// Cancel booking dialog.
  ///
  /// In ar, this message translates to:
  /// **'تلغي حجز «{title}»؟'**
  String liveCancelTitle(String title);

  /// Cancel booking dialog body: full refund before the class starts (ADR-0020).
  ///
  /// In ar, this message translates to:
  /// **'{gems, plural, =0{الحصة ببلاش.} other{هترجعلك {gems} جوهرة كاملة.}}'**
  String liveCancelBody(int gems);

  /// Confirm cancelling a booking.
  ///
  /// In ar, this message translates to:
  /// **'الغي الحجز'**
  String get liveCancelYes;

  /// After cancelling.
  ///
  /// In ar, this message translates to:
  /// **'اتلغى الحجز'**
  String get liveCancelledToast;

  /// Teacher sheet stat.
  ///
  /// In ar, this message translates to:
  /// **'التقييم'**
  String get liveTeacherRating;

  /// Teacher sheet stat.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get liveTeacherStudents;

  /// Teacher sheet stat.
  ///
  /// In ar, this message translates to:
  /// **'حصص جاية'**
  String get liveTeacherUpcoming;

  /// Empty list for a filter («كل حالة مكتوبة»).
  ///
  /// In ar, this message translates to:
  /// **'مفيش حصص بالفلتر ده دلوقتي. جرّب «الكل».'**
  String get liveNoClasses;

  /// Morning time suffix on a class card.
  ///
  /// In ar, this message translates to:
  /// **'صباحًا'**
  String get liveAm;

  /// Evening time suffix on a class card.
  ///
  /// In ar, this message translates to:
  /// **'مساءً'**
  String get livePm;

  /// Skips the rest of the lesson-end celebration series.
  ///
  /// In ar, this message translates to:
  /// **'تخطّي'**
  String get endSkip;

  /// Hint under each lesson-end celebration screen.
  ///
  /// In ar, this message translates to:
  /// **'المس في أي حتة علشان تكمّل'**
  String get endTapToContinue;

  /// Title of the lesson-end numbers screen.
  ///
  /// In ar, this message translates to:
  /// **'أرقامك'**
  String get endNumbersTitle;

  /// Earned title shown only when the lesson had no mistakes.
  ///
  /// In ar, this message translates to:
  /// **'من غير ولا غلطة'**
  String get endNoMistakesTitle;

  /// Body under the no-mistakes title.
  ///
  /// In ar, this message translates to:
  /// **'كل إجاباتك في الدرس ده كانت صح من أول مرة.'**
  String get endNoMistakesBody;

  /// Label of the new-words number on the lesson-end numbers screen.
  ///
  /// In ar, this message translates to:
  /// **'كلمات جديدة'**
  String get endWordsLabel;

  /// Papo greets a learner back after several quiet days.
  ///
  /// In ar, this message translates to:
  /// **'رجعت!'**
  String get welcomeBackTitle;

  /// Welcome-back body: no blame, everything is kept.
  ///
  /// In ar, this message translates to:
  /// **'وحشتني أوي. كل كلماتك وتسجيلاتك محفوظة زي ما هي. يلا نظبط خطتك في دقيقة، وبعدها مراجعة صغيرة على مقاسك.'**
  String get welcomeBackBody;

  /// Button that closes the welcome-back sheet.
  ///
  /// In ar, this message translates to:
  /// **'يلا بينا'**
  String get welcomeBackGo;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'تخطّي الكل'**
  String get retSkipAll;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'بعدين'**
  String get retLater;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'علشان إيه بتتعلم ألماني؟ اختار كل اللي ينطبق.'**
  String get retWhyAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'امتحان Goethe أو DTZ'**
  String get retWhyExam;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'شغل في ألمانيا'**
  String get retWhyWork;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'دراسة أو أوسبيلدونج'**
  String get retWhyStudy;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أتكلم مع عيلتي وجيراني'**
  String get retWhyFamily;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'سفر'**
  String get retWhyTravel;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'بحب اللغات وخلاص'**
  String get retWhyLove;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'شغل وامتحان؟ يبقى هنركّز على مواقف المقابلات ولغة الامتحان.'**
  String get retReplyExamWork;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'امتحان؟ هنركّز على لغة الامتحان وأجزائه.'**
  String get retReplyExam;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'شغل؟ هنركّز على مواقف الشغل والمقابلات.'**
  String get retReplyWork;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'دراسة؟ هنركّز على لغة الجامعة والأوسبيلدونج.'**
  String get retReplyStudy;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'عيلة وجيران؟ هنركّز على كلام كل يوم.'**
  String get retReplyFamily;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'حلو! هنمشي على مواقف كل يوم بالراحة.'**
  String get retReplySelf;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'كمّل'**
  String get retNext;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'قد إيه في اليوم يريّحك؟'**
  String get retGoalAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'خفيف'**
  String get retGoalLight;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'منتظم'**
  String get retGoalSteady;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'جاد'**
  String get retGoalSerious;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'مكثّف'**
  String get retGoalIntense;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'الأرقام تقدير من سرعتك لحد دلوقتي، وبتتغير معاك.'**
  String get retGoalNote;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'كمّل الجملة: «لما ... هعمل درس Papo»'**
  String get retRoutineAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أصلّي الفجر'**
  String get retAnchorFajr;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أركب المواصلات'**
  String get retAnchorCommute;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أخلص الغدا'**
  String get retAnchorLunch;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أعمل الشاي'**
  String get retAnchorTea;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'قبل النوم'**
  String get retAnchorSleep;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'الساعة كام تقريبًا؟'**
  String get retTimeAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'عندك ميعاد امتحان؟'**
  String get retExamAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'(اختياري)'**
  String get retOptional;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'اختار اليوم'**
  String get retExamPick;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'ده وعدي'**
  String get retPromise;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'مراجعة صغيرة على مقاسك'**
  String get retReviewTitle;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'الكلمات اللي بهتت بس، من نموذج الذاكرة.'**
  String get retReviewNote;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'يلا نراجع'**
  String get retReviewGo;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'برافو! نختار هدف للسلسلة؟'**
  String get retStreakAsk;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'السلسلة بتكمل بدرس واحد في اليوم. ولو فوّتّ يوم، معاك تجميد ببلاش.'**
  String get retStreakNote;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'لما تدوس «ابعتلي»، الموبايل هيسألك يسمح بالإشعارات.'**
  String get retReminderNote;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'ابعتلي التذكير'**
  String get retReminderGo;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'كلمة النهارده: die Haltestelle = المحطة. تقولها في المواصلات؟'**
  String get retReminderPreview;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'خطتك جاهزة'**
  String get retPlanReady;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'معاك تجميد ببلاش.'**
  String get retFreezeTitle;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'لو فوّتّ يوم، السلسلة بتستناك لوحدها.'**
  String get retFreezeBody;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'على الخريطة'**
  String get retToMap;

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقايق'**
  String retMinutes(int minutes);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'A1 في ~{months} شهور'**
  String retMonths(int months);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'ألتزم بـ {minutes} دقايق'**
  String retCommitMinutes(int minutes);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'«لما {anchor} الساعة {time}، هعمل درس Papo.»'**
  String retWhenThen(String anchor, String time);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'فيه {count} كلمة بهتت شوية. 2–3 دقايق وترجع زي الأول.'**
  String retReviewBody(int count);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'{days} يوم'**
  String retStreakDays(int days);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'ألتزم بـ {days} أيام'**
  String retCommitStreak(int days);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'أفكّرك الساعة {time}؟ رسالة واحدة في اليوم بالكتير.'**
  String retReminderAsk(String time);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'Papo · {time}'**
  String retReminderTitle(String time);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'{minutes} دقايق في اليوم · لما {anchor} {time} · هدف {days} يوم'**
  String retSummary(int minutes, String anchor, String time, int days);

  /// Welcome-back journey («رحلة الالتزام»).
  ///
  /// In ar, this message translates to:
  /// **'سلسلتك دلوقتي: {days} يوم'**
  String retStreakNow(int days);

  /// Sign-in page title: an account is required (ADR-0032).
  ///
  /// In ar, this message translates to:
  /// **'ادخل لتبدأ'**
  String get signInRequiredTitle;

  /// Facebook sign-in (ADR-0032).
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بحساب Facebook'**
  String get signInFacebook;

  /// Badge over a line that has a word new in this lesson.
  ///
  /// In ar, this message translates to:
  /// **'كلمة جديدة'**
  String get exNewWord;

  /// Screen-reader hint on a dotted German word.
  ///
  /// In ar, this message translates to:
  /// **'دوس تعرف معناها'**
  String get exWordMeaningHint;

  /// Say-the-words exercise title.
  ///
  /// In ar, this message translates to:
  /// **'قل الكلمات بالألماني'**
  String get exSayWordsTitle;

  /// Cards left in say-the-words.
  ///
  /// In ar, this message translates to:
  /// **'فاضل {count}'**
  String exSayWordsLeft(int count);

  /// Move this word card to the end of the stack.
  ///
  /// In ar, this message translates to:
  /// **'مش دلوقتي'**
  String get exSayWordsLater;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الخدمة دي محتاجة سيرفر Papo، ولسه مش متوصّل في النسخة دي.'**
  String get failureNotSetUp;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوان للحصة، 3 حروف على الأقل.'**
  String get classRefusedTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اختار مستوى من A1 لـ B2.'**
  String get classRefusedLevel;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الميعاد لازم يكون بعد ربع ساعة على الأقل، وفي خلال شهرين.'**
  String get classRefusedTime;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الأماكن من 1 لـ 6 بس.'**
  String get classRefusedSeats;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اختار سعر من الأسعار الثابتة.'**
  String get classRefusedPrice;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'عندك حصة تانية قريبة من الميعاد ده. اختار ميعاد تاني.'**
  String get classRefusedOverlap;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حصة {level} · {title}'**
  String liveRoomHeader(String level, String title);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'المعرّف: {id}'**
  String liveRoomId(String id);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اطلع من الحصة'**
  String get liveLeave;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'المدرّس'**
  String get liveTeacherBadge;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مكان فاضي'**
  String get liveSeatEmpty;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مكان مقفول'**
  String get liveSeatLocked;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'المايك مقفول'**
  String get liveMicOffLabel;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بيك في Papo لايف!'**
  String get liveWelcomeTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'دي حصة تعليمية على Papo. اتكلم ألماني براحتك، واحترم المدرّس وزمايلك، وفريق Papo بيتابع الحصص طول الوقت. لو شفت أي حاجة مش مناسبة بلّغ عنها فورًا.'**
  String get liveWelcomeBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا للمدرّس بس. إنت صوت بس، ومحدش بيشوفك.'**
  String get liveCameraNote;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا شغالة عندك بس، والطلاب صوت بس.'**
  String get liveTeacherCameraNote;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'قول جملة'**
  String get liveChat;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'جمل جاهزة للحصة'**
  String get liveChatTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الشات في الحصة جمل جاهزة بس، علشان الحصة آمنة لكل الأعمار.'**
  String get liveChatNote;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تفاعل'**
  String get liveReactions;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تفاعل مع الحصة'**
  String get liveReactionsTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تصفيق'**
  String get liveReactClap;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حب'**
  String get liveReactHeart;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ضحك'**
  String get liveReactLaugh;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get liveReactThumb;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بالجميع'**
  String get livePhraseHello;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ممكن تعيدي تاني؟'**
  String get livePhraseRepeat;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أبطأ شوية لو سمحت'**
  String get livePhraseSlower;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'عندي سؤال'**
  String get livePhraseQuestion;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'فهمت'**
  String get livePhraseUnderstood;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'شكرًا'**
  String get livePhraseThanks;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'بلّغ عن إيه؟'**
  String get liveReportTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'كلام مسيء'**
  String get liveReportAbuse;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'محتوى مش مناسب'**
  String get liveReportInappropriate;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حاجة تانية'**
  String get liveReportOther;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'وصل بلاغك، وفريق Papo هيراجعه دلوقتي.'**
  String get liveReportThanks;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'انهي الحصة'**
  String get liveEndClass;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تنهي الحصة لكل الطلاب؟ الغرفة هتتقفل.'**
  String get liveEndConfirm;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'انهي'**
  String get liveEndYes;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'كمّل الحصة'**
  String get liveKeep;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الحصص اللايف لسه مش شغالة هنا'**
  String get liveUnavailableNotSetUpTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'دخول الغرفة محتاج سيرفر الحصص والصوت، وده لسه مش متوصّل في النسخة دي.'**
  String get liveUnavailableNotSetUpBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتمرن على كلام الحصة مع Papo AI لحد ما الحصص تشتغل.'**
  String get liveUnavailableNotSetUpDo;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مش قادرين نوصل للحصة'**
  String get liveUnavailableOfflineTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'النت فاصل، أو سيرفر الحصص مش بيرد دلوقتي.'**
  String get liveUnavailableOfflineBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتأكد من النت وجرّب تاني.'**
  String get liveUnavailableOfflineDo;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الغرفة مش مفتوحة ليك دلوقتي'**
  String get liveUnavailableClosedTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الغرفة بتفتح قبل الحصة بـ 10 دقايق، وللي حاجز الحصة بس.'**
  String get liveUnavailableClosedBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'احجز الحصة من صفحة الحصص، أو ارجع في ميعادها.'**
  String get liveUnavailableClosedDo;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة في دخول الحصة'**
  String get liveUnavailableOtherTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تعمل إيه؟'**
  String get liveWhatToDo;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get liveTryAgain;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ارجع للحصص'**
  String get liveBackToClasses;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الحصة خلصت'**
  String get liveEndedTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'شكرًا إنك حضرت! المدرّس هيعلّم على الغلطات اللي محتاجة تمرين، وهتلاقيها في «بعد آخر حصة» في صفحة الحصص.'**
  String get liveEndedBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتمرن مع Papo AI'**
  String get liveEndedPractice;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'خلّصت الحصة'**
  String get liveEndedTeacherTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الغرفة اتقفلت لكل الطلاب. شكرًا على وقتك!'**
  String get liveEndedTeacherBody;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ارجع للوحتي'**
  String get liveEndedTeacherBack;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أدوات المدرّسين لسه مش شغالة هنا'**
  String get teacherNotSetUpTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مستني الموافقة'**
  String get teacherPendingTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'طلبك وصل يا {name}. فريق Papo بيراجع الطلبات في خلال 3 أيام.'**
  String teacherPendingBody(String name);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'قدّمت الطلب'**
  String get teacherStepSent;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'فريق Papo بيراجع طلبك'**
  String get teacherStepReview;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مكالمة 15 دقيقة وحصة تجريبية قصيرة'**
  String get teacherStepCall;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أول حصة ليك على Papo'**
  String get teacherStepFirst;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حدّث الحالة'**
  String get teacherRefresh;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'طلبك ما اتقبلش المرة دي'**
  String get teacherRejectedTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'رسالة فريق Papo: {note}'**
  String teacherRejectedNote(String note);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'تقدر تعدّل طلبك وتقدّم تاني.'**
  String get teacherRejectedAgain;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'أهلاً يا {name}'**
  String teacherHello(String name);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'إنت مدرّس معتمد على Papo. اعمل حصصك، وادخل الغرفة في ميعادها.'**
  String get teacherApprovedLine;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اعمل حصة'**
  String get teacherNewClass;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حصصك الجاية'**
  String get teacherMyClasses;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'لسه ما عملتش حصص. اعمل أول حصة ليك.'**
  String get teacherNoClasses;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ادخل الغرفة'**
  String get teacherEnterRoom;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الغرفة بتفتح قبل الحصة بـ 10 دقايق'**
  String get teacherRoomOpensLater;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتعملت الحصة، وبقت ظاهرة للطلاب.'**
  String get teacherClassMade;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'حصة جديدة'**
  String get newClassTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'عنوان الحصة بالعربي'**
  String get newClassName;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالألماني (اختياري)'**
  String get newClassNameDe;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get newClassLevel;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'نوع الحصة'**
  String get newClassKind;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get newClassDay;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time}'**
  String newClassTime(String time);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'عدد الطلاب'**
  String get newClassSeats;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'زوّد مكان'**
  String get newClassSeatsMore;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'قلّل مكان'**
  String get newClassSeatsLess;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get newClassPrice;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'السعر ثابت وظاهر للطلاب قبل الحجز، والإلغاء قبل الحصة بيرجّع الجواهر كلها. الحصص اللي ببلاش مهمة علشان التعلّم ما يتقفلش.'**
  String get newClassPriceNote;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اعمل الحصة'**
  String get newClassCreate;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'{day} الساعة {time} · 45 دقيقة'**
  String newClassSummary(String day, String time);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'طلبات المدرّسين'**
  String get adminTitle;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الصفحة دي لفريق Papo بس.'**
  String get adminOnly;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلبات دلوقتي.'**
  String get adminEmpty;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'مستني'**
  String get adminPending;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتوافق'**
  String get adminApproved;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اترفض'**
  String get adminRejected;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'وافق'**
  String get adminApprove;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ارفض'**
  String get adminReject;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'ترفض طلب {name}؟'**
  String adminRejectTitle(String name);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'سبب قصير للمدرّس (اختياري)'**
  String get adminRejectNote;

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'الشهادة: {cert}'**
  String adminCert(String cert);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اتوافق على {name}.'**
  String adminApprovedSnack(String name);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'اترفض طلب {name}.'**
  String adminRejectedSnack(String name);

  /// Live and teacher journeys («مفيش مسار مقطوع», ADR-0035).
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get adminCancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

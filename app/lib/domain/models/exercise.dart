/// Lesson content models. Pure Dart, immutable («domain لمحرك التعلم», «كل حاجة
/// immutable»).
///
/// Content is data, not code («المحتوى المعتمد بس يوصل»): every item carries a
/// stable id and a
/// version, and only approved items reach the learner.
library;

/// What the learner sees after a wrong answer: a hint first, then the answer
/// with a one-line reason, then what to try next time («تلميح قبل الإجابة»,
/// «التصحيح بيقول الخطوة الجاية»).
final class ExerciseFeedback {
  const new({
    required this.hint,
    required this.answer,
    required this.reason,
    required this.nextTime,
  });

  /// Shown after the first wrong attempt, so the learner can self-correct.
  final String hint;

  /// Correct answer as displayed (German, sometimes with its meaning).
  final String answer;

  /// One line in Arabic: why this is the answer.
  final String reason;

  /// "المرة الجاية: …" — the next step («التصحيح بيقول الخطوة الجاية»).
  final String nextTime;
}

/// A mistake-specific reason, e.g. picking `ein` instead of `einen`.
final class TargetedReason {
  const new({
    required this.ifContains,
    required this.ifMissing,
    required this.reason,
  });

  final String ifContains;
  final String ifMissing;
  final String reason;
}

/// A German line with its audio and Arabic meaning («المسموع يظهر مكتوب»: heard
/// German is
/// also shown written).
final class GermanLine {
  const new({
    required this.de,
    required this.ar,
    required this.audioId,
    this.highlight,
  });

  final String de;
  final String ar;
  final String audioId;

  /// The part of [de] the learner should notice («شكل درس القواعد» step 1).
  final String? highlight;
}

/// Anything shown in a lesson, in order.
sealed class LessonItem {
  const new({required this.id});
  final String id;
}

/// Teaching steps are not graded.
sealed class TeachingStep extends LessonItem {
  const new({required super.id});
}

/// «شكل درس القواعد» step 1: two or three sentences with audio, key part
/// highlighted.
final class ListenExamplesStep extends TeachingStep {
  const new({required super.id, required this.titleAr, required this.lines});

  final String titleAr;
  final List<GermanLine> lines;
}

/// «شكل درس القواعد» step 2: the rule in one table plus a note on the Arabic
/// difference.
final class RuleTableStep extends TeachingStep {
  const new({
    required super.id,
    required this.titleDe,
    required this.titleAr,
    required this.rows,
    required this.noteAr,
  });

  final String titleDe;
  final String titleAr;

  /// German form, Arabic meaning, audio id.
  final List<GermanLine> rows;
  final String noteAr;
}

/// Which rung of the skill ladder an exercise trains («سلّم المهارة الجديدة»).
enum LadderRung { recognise, choose, write, produce }

sealed class Exercise extends LessonItem {
  const new({
    required super.id,
    required this.feedback,
    this.rung = LadderRung.choose,
    this.labelAr,
    this.kcIds = const [],
  });

  final ExerciseFeedback feedback;

  /// Knowledge components this item touches; the first is the target that
  /// gets the full memory update («طبقات وحدة المعرفة», «التحديث للوحدة الهدف
  /// بس»).
  final List<String> kcIds;
  final LadderRung rung;

  /// Small step label above the question ("فهم"، "اكتب"…).
  final String? labelAr;
}

final class ImageOption {
  const new({required this.id, required this.labelAr, required this.asset});

  final String id;
  final String labelAr;
  final String asset;
}

/// "اختار الصورة الصح": hear/read a German word, pick its picture.
final class PickImageExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.promptDe,
    required this.audioId,
    required this.options,
    required this.correctOptionId,
    super.kcIds,
    super.rung = LadderRung.recognise,
  });

  final String promptDe;
  final String audioId;
  final List<ImageOption> options;
  final String correctOptionId;
}

/// Multiple choice with text options. The question may mix Arabic and a
/// German sentence; options may be German.
final class ChoiceExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.questionAr,
    required this.options,
    required this.correctIndex,
    super.kcIds,
    this.questionDe,
    this.optionsAreGerman = false,
    super.rung,
    super.labelAr,
  });

  final String questionAr;

  /// German sentence shown under the question, LTR and tagged `de`.
  final String? questionDe;
  final List<String> options;
  final int correctIndex;
  final bool optionsAreGerman;
}

/// "ترجم الجملة دي" / "رتّب": build the German sentence from a word bank.
final class WordBankExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.promptAr,
    required this.bank,
    required this.correctOrder,
    super.kcIds,
    this.targetedReasons = const [],
    super.rung = LadderRung.write,
    super.labelAr,
  });

  final String promptAr;
  final List<String> bank;
  final List<String> correctOrder;
  final List<TargetedReason> targetedReasons;
}

/// Free typing: fill a gap or translate («الكتابة أقوى من الاختيار»).
final class TypeAnswerExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.questionAr,
    required this.accepted,
    super.kcIds,
    this.questionDe,
    super.rung = LadderRung.write,
    super.labelAr,
  });

  final String questionAr;
  final String? questionDe;

  /// Every accepted answer; compared after `Grader.normalizeGerman`.
  final List<String> accepted;
}

/// "اكتب اللي سمعته": type the German you hear.
final class ListenTypeExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.audioId,
    required this.expected,
    required this.meaningAr,
    super.kcIds,
    super.rung = LadderRung.write,
  });

  final String audioId;
  final String expected;
  final String meaningAr;
}

/// "رد بصوتك": say a sentence. Never shows a red X («الكلام من غير X أحمر»,
/// «الكلام من غير صوت غلط»);
/// without a microphone the learner says it silently («الصلاحية في وقتها»).
final class SpeakExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.promptDe,
    required this.promptAr,
    required this.promptAudioId,
    required this.targetDe,
    required this.targetAudioId,
    super.kcIds,
    super.rung = LadderRung.produce,
  });

  final String promptDe;
  final String promptAr;
  final String promptAudioId;
  final String targetDe;
  final String targetAudioId;
}

/// One card of «قول الكلمات»: the Arabic shows, the learner says the German,
/// the card turns to show it.
final class SayWord {
  const new({required this.ar, required this.de, required this.audioId});
  final String ar;
  final String de;
  final String audioId;
}

/// «قول الكلمات بالألماني»: a short stack of word cards to say aloud, then
/// all of them together at the end. Practice, never a mark («الكلام من غير
/// صوت غلط»).
final class SayWordsExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.words,
    super.kcIds,
    super.rung = LadderRung.produce,
  });

  final List<SayWord> words;
}

final class MatchPair {
  const new({required this.ar, required this.de, required this.audioId});
  final String ar;
  final String de;
  final String audioId;
}

/// "وصّل كل كلمة بمعناها".
final class MatchPairsExercise extends Exercise {
  const new({
    required super.id,
    required super.feedback,
    required this.pairs,
    required this.germanOrder,
    this.audioOnly = false,
    super.kcIds,
    super.rung = LadderRung.recognise,
  });

  final List<MatchPair> pairs;

  /// «اسمع ووصّل»: the German side is sound only, so the learner matches what
  /// they hear («تدريب النطق»: hearing first). Each word shows written the
  /// moment its pair is matched («المسموع يظهر مكتوب», ADR-0035).
  final bool audioOnly;

  /// Shuffled order of the German column, fixed in content so tests and
  /// screen readers see the same order.
  final List<int> germanOrder;
}

enum LessonKind { vocabulary, grammar }

/// One lesson as stored in a content pack.
final class Lesson {
  const new({
    required this.id,
    required this.kind,
    required this.titleAr,
    required this.titleDe,
    required this.minutes,
    required this.canDoAr,
    required this.canDoDe,
    required this.tomorrowAr,
    required this.newWords,
    required this.items,
    this.grammarCardId,
  });

  final String id;
  final LessonKind kind;
  final String titleAr;
  final String titleDe;
  final int minutes;

  /// "بقيت تقدر…" line in Arabic and German («بداية ونهاية حلوة», «احتفال
  /// قصير»).
  final String canDoAr;
  final String canDoDe;

  /// Small look at tomorrow («بداية ونهاية حلوة»).
  final String tomorrowAr;
  final List<String> newWords;
  final List<LessonItem> items;

  /// Grammar lessons add this card to «قواعدي» («كارت لكل قاعدة», «شكل درس
  /// القواعد» step 7).
  final String? grammarCardId;

  List<Exercise> get exercises => [
    for (final i in items)
      if (i is Exercise) i,
  ];
}

import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/models/exercise.dart';

/// Where the learner is inside the current exercise.
sealed class LessonStep {
  const new();
}

final class Answering extends LessonStep {
  const new();
}

/// First wrong attempt: hint only, the learner tries again («تلميح قبل
/// الإجابة»).
final class ShowingHint extends LessonStep {
  const new(this.hint, {this.nearMiss = false});
  final String hint;

  /// One letter off: «قرّبت» instead of the hint, and the hint is still left
  /// for a real miss («تلميح قبل الإجابة»). The screen writes its own text.
  final bool nearMiss;
}

final class ShowingCorrect extends LessonStep {
  const new(this.answer, {this.reason});
  final String answer;

  /// Grammar lessons explain the rule on a correct answer too.
  final String? reason;
}

/// Second wrong attempt: answer, one-line reason, next step («تلميح قبل
/// الإجابة», «التصحيح بيقول الخطوة الجاية»).
final class ShowingAnswer extends LessonStep {
  const new({
    required this.answer,
    required this.reason,
    required this.nextTime,
  });
  final String answer;
  final String reason;
  final String nextTime;
}

/// One graded attempt, recorded as an event at the end of the lesson.
final class AttemptRecord {
  const new({
    required this.exerciseId,
    required this.correct,
    required this.attempt,
    this.answerText = '',
    this.afterHint = false,
  });
  final String exerciseId;
  final bool correct;
  final int attempt;

  /// The raw answer, for the event log and «أخطائي» («سجل إجابات ما يتعدّلش»).
  final String answerText;

  /// The learner had already seen the hint for this exercise.
  final bool afterHint;
}

/// The whole lesson as an immutable state machine («domain لمحرك التعلم», «كل
/// حاجة immutable»).
///
/// Rules it encodes:
/// - first wrong answer on an exercise → hint, same exercise again («تلميح قبل
/// الإجابة»);
/// - second wrong → show answer + reason, and the exercise comes back once at
///   the end of the lesson («خطأ سابق»), so the learner retrieves
///   it again («الاسترجاع من الدماغ»);
/// - an exercise never comes back more than once, so the lesson always ends.
final class LessonSession {
  const new _({
    required this.lesson,
    required this.queue,
    required this.position,
    required this.hinted,
    required this.missed,
    required this.step,
    required this.attempts,
    this.nearMissed = const {},
    this.startedAt,
  });

  /// [startedAt] feeds the lesson-end time card («سلسلة احتفال نهاية الدرس»).
  factory start(Lesson lesson, {DateTime? startedAt}) => LessonSession._(
    lesson: lesson,
    startedAt: startedAt,
    queue: List.unmodifiable(List<int>.generate(lesson.items.length, (i) => i)),
    position: 0,
    hinted: const {},
    missed: const {},
    step: const Answering(),
    attempts: const [],
  );

  final Lesson lesson;
  final List<int> queue;
  final int position;
  final Set<String> hinted;
  final Set<String> missed;
  final LessonStep step;
  final List<AttemptRecord> attempts;

  /// Exercises that already used their one free «قرّبت» try.
  final Set<String> nearMissed;

  /// When the learner opened the lesson; `null` when nobody timed it.
  final DateTime? startedAt;

  /// Exercises answered right on the first try, one after another, up to now.
  /// Shown as «N صح ورا بعض» («احتفال قصير»: a number, not a show).
  int get correctInARow {
    var n = 0;
    for (final a in attempts.reversed) {
      if (!a.correct || a.attempt != 1) break;
      n++;
    }
    return n;
  }

  bool get isFinished => position >= queue.length;
  LessonItem get current => lesson.items[queue[position]];

  /// The current item when it is graded, else `null` (teaching steps).
  Exercise? get currentExercise => switch (current) {
    final Exercise e => e,
    TeachingStep() => null,
  };
  int get total => queue.length;

  /// Exercises fully behind the learner, for the progress bar.
  int get completed => switch (step) {
    ShowingCorrect() || ShowingAnswer() => position + 1,
    Answering() || ShowingHint() => position,
  };

  /// True when the current exercise is a second pass of a missed one.
  bool get isRetry => position >= lesson.items.length;

  /// No exercise was revealed. Hints do not count against the learner.
  bool get isPerfect => missed.isEmpty;

  LessonSession submit(Answer answer, {Grader grader = const Grader()}) {
    if (isFinished || step is! Answering) return this;
    final exercise = currentExercise;
    if (exercise == null) return this;
    final grade = grader.grade(exercise, answer);
    final attemptNo =
        attempts.where((a) => a.exerciseId == exercise.id).length + 1;
    final record = AttemptRecord(
      exerciseId: exercise.id,
      correct: grade.correct,
      attempt: attemptNo,
      answerText: describeAnswer(exercise, answer),
      afterHint: hinted.contains(exercise.id),
    );
    final newAttempts = List<AttemptRecord>.unmodifiable([...attempts, record]);

    if (grade.correct) {
      return _copy(
        step: ShowingCorrect(
          exercise.feedback.answer,
          reason: lesson.kind == LessonKind.grammar ? grade.reason : null,
        ),
        attempts: newAttempts,
      );
    }
    if (grade.nearMiss && !nearMissed.contains(exercise.id)) {
      return _copy(
        step: const ShowingHint('', nearMiss: true),
        nearMissed: Set.unmodifiable({...nearMissed, exercise.id}),
        attempts: newAttempts,
      );
    }
    if (!hinted.contains(exercise.id)) {
      return _copy(
        step: ShowingHint(exercise.feedback.hint),
        hinted: Set.unmodifiable({...hinted, exercise.id}),
        attempts: newAttempts,
      );
    }
    final firstMiss = !missed.contains(exercise.id);
    return _copy(
      step: ShowingAnswer(
        answer: exercise.feedback.answer,
        reason: grade.reason,
        nextTime: exercise.feedback.nextTime,
      ),
      missed: Set.unmodifiable({...missed, exercise.id}),
      queue: firstMiss ? List.unmodifiable([...queue, queue[position]]) : queue,
      attempts: newAttempts,
    );
  }

  /// Moves past a teaching step ("فهمت، كمّل").
  LessonSession acknowledge() {
    if (isFinished || current is! TeachingStep) return this;
    return _copy(position: position + 1);
  }

  /// Leaves the feedback panel: back to the same exercise after a hint,
  /// otherwise on to the next one.
  LessonSession advance() => switch (step) {
    Answering() => this,
    ShowingHint() => _copy(step: const Answering()),
    ShowingCorrect() ||
    ShowingAnswer() => _copy(position: position + 1, step: const Answering()),
  };

  LessonSession _copy({
    List<int>? queue,
    int? position,
    Set<String>? hinted,
    Set<String>? missed,
    LessonStep? step,
    List<AttemptRecord>? attempts,
    Set<String>? nearMissed,
  }) => LessonSession._(
    lesson: lesson,
    queue: queue ?? this.queue,
    position: position ?? this.position,
    hinted: hinted ?? this.hinted,
    missed: missed ?? this.missed,
    step: step ?? this.step,
    attempts: attempts ?? this.attempts,
    nearMissed: nearMissed ?? this.nearMissed,
    startedAt: startedAt,
  );
}

/// XP the device shows right away, marked "لسه بيتأكد" until the server
/// answers with the real number («السيرفر بيحسب XP والسلسلة», «رقم السيرفر
/// يكسب»). 🔵 values from the P2 design.
abstract final class XpPreview {
  static const int perfectLesson = 20;
  static const int lesson = 15;

  static int forSession(LessonSession session) =>
      session.isPerfect ? perfectLesson : lesson;
}

/// What the learner really did in one lesson, for the lesson-end title and
/// numbers («سلسلة احتفال نهاية الدرس»: every screen says a true fact).
final class LessonStats {
  const new({
    required this.graded,
    required this.firstTry,
    required this.spoken,
    required this.fixed,
  });

  factory of(LessonSession session) {
    final byId = {
      for (final item in session.lesson.items)
        if (item is Exercise) item.id: item,
    };
    final graded = <String>{};
    final firstTry = <String>{};
    final wrongOnce = <String>{};
    final fixed = <String>{};
    for (final a in session.attempts) {
      final e = byId[a.exerciseId];
      if (e == null || Grader.isAlwaysPractice(e)) continue;
      graded.add(a.exerciseId);
      if (a.correct && a.attempt == 1) firstTry.add(a.exerciseId);
      if (!a.correct) wrongOnce.add(a.exerciseId);
      if (a.correct && wrongOnce.contains(a.exerciseId)) {
        fixed.add(a.exerciseId);
      }
    }
    var spoken = 0;
    for (final item in session.lesson.items) {
      spoken += switch (item) {
        SpeakExercise() => 1,
        SayWordsExercise(:final words) => words.length,
        _ => 0,
      };
    }
    return LessonStats(
      graded: graded.length,
      firstTry: firstTry.length,
      spoken: spoken,
      fixed: fixed.length,
    );
  }

  /// Graded exercises (speaking and matching are practice, not graded).
  final int graded;

  /// Graded exercises right on the first try: the accuracy card.
  final int firstTry;

  /// Times the learner said German out loud: speak items and «قول الكلمات»
  /// words.
  final int spoken;

  /// Exercises missed once and later answered right («صلّحت N غلطات»).
  final int fixed;
}

/// Plain-text form of an answer, as the learner would read it back.
String describeAnswer(Exercise exercise, Answer answer) =>
    switch ((exercise, answer)) {
      (final PickImageExercise e, PickedOption(:final optionId)) =>
        e.options.firstWhere((o) => o.id == optionId).labelAr,
      (final ChoiceExercise e, ChosenIndex(:final index)) =>
        index >= 0 && index < e.options.length ? e.options[index] : '',
      (_, PlacedWords(:final words)) => words.join(' '),
      (_, TypedText(:final text)) => text.trim(),
      (_, SpokeSentence(:final recorded)) => recorded ? 'recorded' : 'silent',
      (_, MatchedAllPairs(:final wrongTaps)) => 'wrong taps: $wrongTaps',
      _ => '',
    };

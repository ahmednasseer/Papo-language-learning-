import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/engine/streak_preview.dart';
import 'package:papo/domain/models/exercise.dart';

import '../../testing/fakes.dart';

/// A correct answer for any unit 1 item.
Answer rightFor(Exercise e) => switch (e) {
  PickImageExercise(:final correctOptionId) => PickedOption(correctOptionId),
  ChoiceExercise(:final correctIndex) => ChosenIndex(correctIndex),
  WordBankExercise(:final correctOrder) => PlacedWords(correctOrder),
  TypeAnswerExercise(:final accepted) => TypedText(accepted.first),
  ListenTypeExercise(:final expected) => TypedText(expected),
  SpeakExercise() => const SpokeSentence(recorded: false),
  MatchPairsExercise() => const MatchedAllPairs(wrongTaps: 0),
  SayWordsExercise() => const SaidAllWords(),
};

LessonSession runAllRight(LessonSession s) {
  var x = s;
  while (!x.isFinished) {
    final e = x.currentExercise;
    x = e == null ? x.acknowledge() : x.submit(rightFor(e)).advance();
  }
  return x;
}

void main() {
  final lesson = lessonById('a1-u1-l1');
  LessonSession start() => LessonSession.start(lesson);
  const wrongPick = PickedOption('brot');

  test('teaching steps come first and are not graded («شكل '
      'درس القواعد», «شكل درس الكلمات»)', () {
    final s = start();
    expect(s.current, isA<ListenExamplesStep>());
    expect(s.currentExercise, isNull);
    expect(identical(s.submit(wrongPick), s), isTrue);
    expect(s.acknowledge().current, isA<PickImageExercise>());
  });

  test('all right: finished, perfect, every exercise answered once', () {
    final s = runAllRight(start());
    expect(s.isFinished, isTrue);
    expect(s.isPerfect, isTrue);
    expect(XpPreview.forSession(s), XpPreview.perfectLesson);
    expect(s.attempts.length, lesson.exercises.length);
  });

  test('every lesson in unit 1 can be finished all right', () {
    final pack = loadUnit1();
    for (final l in pack.lessons.values) {
      expect(
        runAllRight(LessonSession.start(l)).isFinished,
        isTrue,
        reason: l.id,
      );
    }
  });

  test('first mistake: hint only, same exercise '
      'again («تلميح قبل الإجابة»)', () {
    var s = start().acknowledge().submit(wrongPick);
    expect(s.step, isA<ShowingHint>());
    s = s.advance();
    expect(s.step, isA<Answering>());
    expect(s.current, isA<PickImageExercise>());
    expect(s.isPerfect, isTrue, reason: 'a hint is not a miss');
  });

  test('second mistake: answer, reason, next step, back once at the end', () {
    var s = start().acknowledge().submit(wrongPick).advance().submit(wrongPick);
    final step = s.step as ShowingAnswer;
    expect(step.answer, contains('Kaffee'));
    expect(step.reason, isNotEmpty);
    expect(step.nextTime, isNotEmpty);
    expect(s.total, lesson.items.length + 1);
    s = s.advance();
    while (!s.isRetry) {
      s = s.submit(rightFor(s.currentExercise!)).advance();
    }
    expect(s.current, isA<PickImageExercise>());
    s = s.submit(wrongPick);
    expect(s.step, isA<ShowingAnswer>());
    expect(s.total, lesson.items.length + 1, reason: 'never twice');
    expect(s.advance().isFinished, isTrue);
    expect(s.isPerfect, isFalse);
  });

  test('grammar lessons explain the rule even on a right answer', () {
    var s = LessonSession.start(lessonById('a1-u1-g1'));
    while (s.currentExercise == null) {
      s = s.acknowledge();
    }
    s = s.submit(rightFor(s.currentExercise!));
    expect((s.step as ShowingCorrect).reason, isNotEmpty);
  });

  test('attempts carry the raw answer and the hint '
      'flag («سجل إجابات ما يتعدّلش»)', () {
    final s = start()
        .acknowledge()
        .submit(wrongPick)
        .advance()
        .submit(const PickedOption('kaffee'));
    expect([for (final a in s.attempts) a.answerText], ['عيش', 'قهوة']);
    expect([for (final a in s.attempts) a.afterHint], [false, true]);
  });

  group('streak preview', () {
    final today = DateTime(2026, 11, 26, 20);
    test('counts consecutive days ending today', () {
      expect(
        StreakPreview.days([
          DateTime(2026, 11, 26, 9),
          DateTime(2026, 11, 25, 22),
          DateTime(2026, 11, 24, 7),
          DateTime(2026, 11, 22),
        ], today),
        3,
      );
    });
    test("not broken before today's lesson", () {
      expect(StreakPreview.days([DateTime(2026, 11, 25)], today), 1);
    });
  });

  test(
    'lesson stats are what really happened («سلسلة احتفال نهاية الدرس»)',
    () {
      final clean = LessonStats.of(runAllRight(start()));
      expect(clean.graded, 3, reason: 'speak and match are practice');
      expect(clean.firstTry, 3);
      expect(clean.spoken, 1);
      expect(clean.fixed, 0);

      // Pick image missed twice, then fixed on its second pass.
      var s = start().acknowledge();
      s = s.submit(wrongPick).advance().submit(wrongPick).advance();
      final fixed = LessonStats.of(runAllRight(s));
      expect(fixed.firstTry, 2);
      expect(fixed.fixed, 1);
    },
  );

  test('the week ends today, oldest first', () {
    final today = DateTime(2026, 12, 9, 20);
    final week = StreakPreview.week([
      DateTime(2026, 12, 9, 8),
      DateTime(2026, 12, 7, 23),
      DateTime(2026, 11, 30),
    ], today);
    expect(week, [false, false, false, false, true, false, true]);
  });
}

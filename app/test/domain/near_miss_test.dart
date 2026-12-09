import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/models/exercise.dart';

import '../../testing/fakes.dart';
import 'lesson_session_test.dart' show rightFor;

/// One letter off from [word]: the last letter changed.
String oneOff(String word) {
  final last = word[word.length - 1];
  return '${word.substring(0, word.length - 1)}${last == 'x' ? 'y' : 'x'}';
}

/// Answers everything right until the current item is a [ListenTypeExercise].
LessonSession toListen(LessonSession start) {
  var s = start;
  while (!s.isFinished && s.current is! ListenTypeExercise) {
    final e = s.currentExercise;
    s = e == null ? s.acknowledge() : s.submit(rightFor(e)).advance();
  }
  return s;
}

void main() {
  const grader = Grader();
  final listen = lessonById('a1-u1-l1').exercises
      .whereType<ListenTypeExercise>()
      .first;

  group('«قرّبت»: one letter off («تلميح قبل الإجابة»)', () {
    test('one edit away, either way', () {
      expect(Grader.isOneEditAway('kafee', 'kaffee'), isTrue); // missing
      expect(Grader.isOneEditAway('kafffee', 'kaffee'), isTrue); // extra
      expect(Grader.isOneEditAway('kaffie', 'kaffee'), isTrue); // changed
    });

    test('same, two letters off, or a short word: not a near miss', () {
      expect(Grader.isOneEditAway('kaffee', 'kaffee'), isFalse);
      expect(Grader.isOneEditAway('kafie', 'kaffee'), isFalse);
      expect(Grader.isOneEditAway('dar', 'der'), isFalse);
    });

    test('a typed answer one letter off is wrong but a near miss', () {
      final g = grader.grade(listen, TypedText(oneOff(listen.expected)));
      expect(g.correct, isFalse);
      expect(g.nearMiss, listen.expected.length >= 4);
    });

    test('a right answer is never a near miss', () {
      final g = grader.grade(listen, TypedText(listen.expected));
      expect(g.correct, isTrue);
      expect(g.nearMiss, isFalse);
    });
  });

  group('session', () {
    final start = toListen(LessonSession.start(lessonById('a1-u1-l1')));
    final ex = start.current as ListenTypeExercise;
    final near = TypedText(oneOff(ex.expected));

    test('first near miss: «قرّبت», the hint is still left', () {
      final s = start.submit(near);
      expect(s.step, isA<ShowingHint>());
      expect((s.step as ShowingHint).nearMiss, isTrue);
      expect(s.hinted.contains(ex.id), isFalse);
      expect(s.isPerfect, isTrue);
    }, skip: ex.expected.length < 4);

    test('second near miss on the same exercise gets the real hint', () {
      final s = start.submit(near).advance().submit(near);
      expect(s.step, isA<ShowingHint>());
      expect((s.step as ShowingHint).nearMiss, isFalse);
      expect(s.hinted.contains(ex.id), isTrue);
    }, skip: ex.expected.length < 4);

    test('fixed after «قرّبت»: correct, lesson still perfect', () {
      final s = start.submit(near).advance().submit(TypedText(ex.expected));
      expect(s.step, isA<ShowingCorrect>());
      expect(s.isPerfect, isTrue);
    }, skip: ex.expected.length < 4);
  });

  group('«N صح ورا بعض»', () {
    test('counts right first tries in a row, and a miss resets it', () {
      var s = LessonSession.start(lessonById('a1-u1-l1'));
      var expected = 0;
      while (!s.isFinished) {
        final e = s.currentExercise;
        if (e == null) {
          s = s.acknowledge();
          continue;
        }
        s = s.submit(rightFor(e));
        expected++;
        expect(s.correctInARow, expected);
        s = s.advance();
      }
      expect(expected, greaterThan(0));
    });

    test('a wrong try breaks the run', () {
      final s = toListen(LessonSession.start(lessonById('a1-u1-l1')));
      expect(s.submit(const TypedText('???')).correctInARow, 0);
    });
  });
}

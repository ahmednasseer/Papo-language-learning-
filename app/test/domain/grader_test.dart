import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/models/exercise.dart';

import '../../testing/fakes.dart';

void main() {
  const grader = Grader();
  final l1 = lessonById('a1-u1-l1').exercises;
  final g1 = lessonById('a1-u1-g1').exercises;
  final pick = l1.whereType<PickImageExercise>().first;
  final bank = l1.whereType<WordBankExercise>().first;
  final listen = l1.whereType<ListenTypeExercise>().first;
  final speak = l1.whereType<SpeakExercise>().first;
  final match = l1.whereType<MatchPairsExercise>().first;
  final choice = g1.whereType<ChoiceExercise>().first;
  final typed = g1.whereType<TypeAnswerExercise>().last;

  group('pick image', () {
    test('right picture is correct', () {
      expect(grader.grade(pick, const PickedOption('kaffee')).correct, isTrue);
    });
    test('other picture is wrong', () {
      expect(grader.grade(pick, const PickedOption('brot')).correct, isFalse);
    });
  });

  group('word bank', () {
    test('exact order is correct', () {
      final g = grader.grade(
        bank,
        const PlacedWords(['Ich', 'möchte', 'einen', 'Kaffee', 'bitte']),
      );
      expect(g.correct, isTrue);
    });
    test('wrong order is wrong with the general reason', () {
      final g = grader.grade(
        bank,
        const PlacedWords(['Ich', 'einen', 'möchte', 'Kaffee', 'bitte']),
      );
      expect(g.correct, isFalse);
      expect(g.reason, bank.feedback.reason);
    });
    test('ein instead of einen gets the targeted reason '
        '(«الاختيارات الغلط من أخطاء العرب»)', () {
      final g = grader.grade(
        bank,
        const PlacedWords(['Ich', 'möchte', 'ein', 'Kaffee', 'bitte']),
      );
      expect(g.correct, isFalse);
      expect(g.reason, contains('einen'));
    });
  });

  group('typing', () {
    for (final input in [
      'Guten Morgen',
      'guten morgen',
      '  Guten   Morgen! ',
    ]) {
      test('listen accepts "$input"', () {
        expect(grader.grade(listen, TypedText(input)).correct, isTrue);
      });
    }
    test('listen rejects a different greeting', () {
      expect(
        grader.grade(listen, const TypedText('Guten Tag')).correct,
        isFalse,
      );
    });
    test('free translation accepts every listed answer, umlaut-free too', () {
      expect(
        grader.grade(typed, const TypedText('Ich bin aus Ägypten')).correct,
        isTrue,
      );
      expect(
        grader.grade(typed, const TypedText('ich bin aus aegypten')).correct,
        isTrue,
      );
      expect(
        grader.grade(typed, const TypedText('Ich komme aus Ägypten.')).correct,
        isTrue,
      );
      expect(
        grader.grade(typed, const TypedText('Ich aus Ägypten')).correct,
        isFalse,
      );
    });
  });

  test('choice grades by index', () {
    expect(
      grader.grade(choice, ChosenIndex(choice.correctIndex)).correct,
      isTrue,
    );
    expect(
      grader.grade(choice, ChosenIndex((choice.correctIndex + 1) % 3)).correct,
      isFalse,
    );
  });

  test('speaking and matching are practice: never '
      'wrong («الكلام من غير X أحمر»)', () {
    expect(
      grader.grade(speak, const SpokeSentence(recorded: false)).correct,
      isTrue,
    );
    expect(
      grader.grade(match, const MatchedAllPairs(wrongTaps: 4)).correct,
      isTrue,
    );
    expect(Grader.isAlwaysPractice(speak), isTrue);
    expect(Grader.isAlwaysPractice(pick), isFalse);
  });

  test('answer of the wrong type is never correct', () {
    expect(grader.grade(pick, const TypedText('kaffee')).correct, isFalse);
  });
}

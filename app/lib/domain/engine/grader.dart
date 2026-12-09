import 'package:papo/domain/models/exercise.dart';

/// What the learner submitted. Sealed so grading is an exhaustive switch.
sealed class Answer {
  const new();
}

final class PickedOption extends Answer {
  const new(this.optionId);
  final String optionId;
}

final class ChosenIndex extends Answer {
  const new(this.index);
  final int index;
}

final class PlacedWords extends Answer {
  const new(this.words);
  final List<String> words;
}

final class TypedText extends Answer {
  const new(this.text);
  final String text;
}

/// The learner said the sentence, out loud or silently («الصلاحية في وقتها»).
/// Speaking is practice, not a test: it is never marked wrong («الكلام من غير X
/// أحمر»).
final class SpokeSentence extends Answer {
  const new({required this.recorded});
  final bool recorded;
}

/// All pairs matched. Wrong taps on the way are only a short shake.
/// «قول الكلمات»: every card was said (or turned with «اسمع»).
final class SaidAllWords extends Answer {
  const new();
}

final class MatchedAllPairs extends Answer {
  const new({required this.wrongTaps});
  final int wrongTaps;
}

/// Result of grading one answer. `reason` may be mistake-specific.
final class Grade {
  const new({
    required this.correct,
    required this.reason,
    this.nearMiss = false,
  });
  final bool correct;
  final String reason;

  /// A typed answer one letter away from an accepted one: the learner gets a
  /// free second look before any hint («تلميح قبل الإجابة», «التعليق على
  /// الشغل مش الشخص»).
  final bool nearMiss;
}

/// Grades answers. Pure Dart so it runs the same on device and in tests,
/// and can move to `papo_core` unchanged («domain لمحرك التعلم», «باكدج واحد»).
class Grader {
  const new();

  Grade grade(Exercise exercise, Answer answer) {
    final correct = switch ((exercise, answer)) {
      (final PickImageExercise e, PickedOption(:final optionId)) =>
        optionId == e.correctOptionId,
      (final ChoiceExercise e, ChosenIndex(:final index)) =>
        index == e.correctIndex,
      (final WordBankExercise e, PlacedWords(:final words)) => _sameWords(
        words,
        e.correctOrder,
      ),
      (final TypeAnswerExercise e, TypedText(:final text)) => e.accepted.any(
        (a) => normalizeGerman(a) == normalizeGerman(text),
      ),
      (final ListenTypeExercise e, TypedText(:final text)) =>
        normalizeGerman(text) == normalizeGerman(e.expected),
      (SpeakExercise(), SpokeSentence()) => true,
      (MatchPairsExercise(), MatchedAllPairs()) => true,
      (SayWordsExercise(), SaidAllWords()) => true,
      _ => false,
    };
    return Grade(
      correct: correct,
      reason: _reasonFor(exercise, answer),
      nearMiss: !correct && _isNearMiss(exercise, answer),
    );
  }

  static bool _isNearMiss(Exercise exercise, Answer answer) {
    if (answer is! TypedText) return false;
    final targets = switch (exercise) {
      TypeAnswerExercise(:final accepted) => accepted,
      ListenTypeExercise(:final expected) => [expected],
      _ => const <String>[],
    };
    final typed = normalizeGerman(answer.text);
    return targets.any((t) => isOneEditAway(typed, normalizeGerman(t)));
  }

  /// True when [a] becomes [b] with exactly one inserted, deleted or changed
  /// letter. Short words (under 4 letters) never count: there one letter is
  /// often a different word.
  static bool isOneEditAway(String a, String b) {
    if (a == b || b.length < 4 || (a.length - b.length).abs() > 1) {
      return false;
    }
    var i = 0;
    var j = 0;
    var edits = 0;
    while (i < a.length && j < b.length) {
      if (a[i] == b[j]) {
        i++;
        j++;
        continue;
      }
      if (++edits > 1) return false;
      if (a.length > b.length) {
        i++;
      } else if (a.length < b.length) {
        j++;
      } else {
        i++;
        j++;
      }
    }
    return edits + (a.length - i) + (b.length - j) == 1;
  }

  /// Speaking and matching never show a hint or a red X («الكلام من غير X
  /// أحمر»).
  static bool isAlwaysPractice(Exercise e) =>
      e is SpeakExercise || e is MatchPairsExercise || e is SayWordsExercise;

  static bool _sameWords(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  String _reasonFor(Exercise exercise, Answer answer) {
    if (exercise case WordBankExercise(:final targetedReasons)) {
      if (answer case PlacedWords(:final words)) {
        for (final t in targetedReasons) {
          if (words.contains(t.ifContains) && !words.contains(t.ifMissing)) {
            return t.reason;
          }
        }
      }
    }
    return exercise.feedback.reason;
  }

  /// Case, punctuation and spacing do not count. Learners without a German
  /// keyboard may write ae/oe/ue/ss for ä/ö/ü/ß.
  static String normalizeGerman(String input) => input
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss')
      .replaceAll(RegExp('[.,!?;:]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

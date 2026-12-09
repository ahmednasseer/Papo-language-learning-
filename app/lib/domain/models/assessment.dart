/// «اعرف مستواك» and Goethe practice exams. Items are held out from practice
/// («بطاقة بيانات السؤال», «بوابة المستوى»). Pure Dart («domain لمحرك التعلم»).
library;

final class PlacementItem {
  const new({
    required this.id,
    required this.level,
    required this.questionAr,
    required this.options,
    required this.correct,
    this.questionDe,
    this.optionsDe = false,
  });
  final String id;
  final String level;
  final String questionAr;
  final String? questionDe;
  final List<String> options;
  final int correct;
  final bool optionsDe;
}

sealed class MockItem {
  const new({required this.id});
  final String id;
}

final class ListenChoiceItem extends MockItem {
  const new({
    required super.id,
    required this.audioDe,
    required this.audioId,
    required this.plays,
    required this.questionDe,
    required this.options,
    required this.correct,
    required this.whyAr,
  });
  final String audioDe;
  final String audioId;

  /// Allowed plays, as in the real exam.
  final int plays;
  final String questionDe;
  final List<String> options;
  final int correct;
  final String whyAr;
}

final class ReadChoiceItem extends MockItem {
  const new({
    required super.id,
    required this.textDe,
    required this.questionDe,
    required this.options,
    required this.correct,
    required this.whyAr,
  });
  final String textDe;
  final String questionDe;
  final List<String> options;
  final int correct;
  final String whyAr;
}

final class ExamFormField {
  const new({required this.labelDe, required this.accepted});
  final String labelDe;
  final List<String> accepted;
}

final class FormItem extends MockItem {
  const new({required super.id, required this.textDe, required this.fields});
  final String textDe;
  final List<ExamFormField> fields;
}

/// Sprechen in a practice exam: the learner speaks, then ticks what they
/// said. Scored as practice only; teachers review real speaking («تقدير CEFR
/// بمدى»).
final class SpeakChecklistItem extends MockItem {
  const new({
    required super.id,
    required this.promptDe,
    required this.checklist,
  });
  final String promptDe;
  final List<String> checklist;
}

enum ExamSkill {
  hoeren('Hören'),
  lesen('Lesen'),
  schreiben('Schreiben'),
  sprechen('Sprechen');

  new(this.de);

  /// The module's German name, as printed on the exam.
  final String de;
}

final class MockPart {
  const new({
    required this.skill,
    required this.teil,
    required this.minutes,
    required this.instructionsAr,
    required this.items,
  });
  final ExamSkill skill;
  final int teil;
  final int minutes;
  final String instructionsAr;
  final List<MockItem> items;
}

final class ExamWord {
  const new({required this.de, required this.ar});
  final String de;
  final String ar;
}

final class MockExam {
  const new({
    required this.exam,
    required this.titleDe,
    required this.passPercent,
    required this.examWords,
    required this.parts,
  });
  final String exam;
  final String titleDe;
  final int passPercent;

  /// «لغة الامتحان»: the exam's own words before the first mock.
  final List<ExamWord> examWords;
  final List<MockPart> parts;
}

final class AssessmentContent {
  const new({required this.placement, required this.mock});
  final List<PlacementItem> placement;
  final MockExam mock;
}

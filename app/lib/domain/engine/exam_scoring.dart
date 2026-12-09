import 'dart:math' as math;

import 'package:papo/domain/models/assessment.dart';

/// Placement: 6 items, easy to hard. "مش عارف" counts as not yet, with no
/// penalty («اعرف مستواك مش اختبار»). The level is the highest one with all its
/// items right.
abstract final class Placement {
  static const List<String> order = ['A1', 'A2', 'B1'];

  /// [answers] maps item id → chosen index, or -1 for "مش عارف".
  static String level(List<PlacementItem> items, Map<String, int> answers) {
    var level = 'Pre-A1';
    for (final lv in order) {
      final of = items.where((i) => i.level == lv).toList();
      if (of.isEmpty) continue;
      final right = of.where((i) => answers[i.id] == i.correct).length;
      if (right == of.length) {
        level = lv;
      } else {
        break;
      }
    }
    return level;
  }

  static int correct(List<PlacementItem> items, Map<String, int> answers) =>
      items.where((i) => answers[i.id] == i.correct).length;
}

final class PartScore {
  const new({required this.skill, required this.points, required this.max});
  final ExamSkill skill;
  final int points;
  final int max;
  int get percent => max == 0 ? 0 : (points * 100 / max).round();
}

/// A practice estimate against the level's real pass rule («مؤشر الجاهزية»,
/// «تقدير تدريبي»).
final class MockResult {
  const new({
    required this.parts,
    required this.passPercent,
    required this.exam,
  });
  final List<PartScore> parts;
  final int passPercent;
  final String exam;

  int get totalPercent {
    final p = parts.fold<int>(0, (s, x) => s + x.points);
    final m = parts.fold<int>(0, (s, x) => s + x.max);
    return m == 0 ? 0 : (p * 100 / m).round();
  }

  /// A1: 60% of the total, every part taken. B1: 60% in every module.
  bool get passes => exam == 'B1'
      ? parts.every((p) => p.percent >= passPercent)
      : totalPercent >= passPercent && parts.every((p) => p.max > 0);

  /// «امتحان تجريبي كامل»: the weakest part is always shown.
  PartScore get weakest =>
      parts.reduce((a, b) => a.percent <= b.percent ? a : b);

  /// B1: chance ≈ product of module chances («امتحان تجريبي كامل»). Estimated
  /// per module
  /// by how far above or below the line it sits.
  double get b1Chance => parts.fold(
    1,
    (acc, p) => acc * (1 / (1 + math.exp(-(p.percent - passPercent) / 8))),
  );
}

abstract final class MockScoring {
  static int formPoints(
    FormItem item,
    Map<int, String> typed,
    String Function(String) norm,
  ) {
    var points = 0;
    for (final (i, f) in item.fields.indexed) {
      final v = norm(typed[i] ?? '');
      if (f.accepted.any((a) => norm(a) == v)) points++;
    }
    return points;
  }
}

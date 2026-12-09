import 'dart:math' as math;

/// Performance model, stage 0 («تطوير النموذج باختبار»): Elo with feature-based
/// starting
/// difficulty («توقّع صعوبات العربي»). Used only to pick the next question
/// («فرصة صح السؤال الجاي»), never
/// shown to the learner as "your level" («المستوى من المحطات»).
class EloModel {
  const new({this.k = 0.4});

  final double k;

  /// Starting difficulty by the hardest feature an item touches. Arabic
  /// speakers are expected to find these harder («توقّع صعوبات العربي»); data
  /// overrides it.
  static double priorDifficulty(Iterable<String> kcIds) {
    var b = 0.0;
    for (final kc in kcIds) {
      final upper = kc.toUpperCase();
      if (upper.contains('.ACC') || upper.contains('.DAT')) {
        b = math.max(b, 1);
      } else if (upper.contains('.N.M') ||
          upper.contains('.N.F') ||
          upper.contains('.N.N')) {
        b = math.max(b, 0.6);
      } else if (upper.contains('V2')) {
        b = math.max(b, 0.5);
      }
    }
    return b;
  }

  /// P(correct) for learner ability [theta] and item difficulty [b].
  static double pCorrect(double theta, double b) =>
      1 / (1 + math.exp(-(theta - b)));

  ({double theta, double b}) update({
    required double theta,
    required double b,
    required bool correct,
  }) {
    final p = pCorrect(theta, b);
    final y = correct ? 1.0 : 0.0;
    return (theta: theta + k * (y - p), b: b - k * (y - p));
  }
}

/// «فرصة صح السؤال الجاي»: pick items with P(correct) between 75% and 90%,
/// aiming at 85%.
abstract final class Difficulty {
  static const double low = 0.75;
  static const double target = 0.85;
  static const double high = 0.90;

  /// Recent accuracy above 92% → harder; below 70% → help first, then easier.
  static double adjustTarget(List<bool> lastTen) {
    if (lastTen.length < 10) return target;
    final rate = lastTen.where((c) => c).length / lastTen.length;
    if (rate > 0.92) return low;
    if (rate < 0.70) return high;
    return target;
  }

  /// Orders candidates so the one closest to [aim] comes first.
  static List<T> rank<T>(
    List<T> items,
    double Function(T) pOf, {
    double aim = target,
  }) {
    final sorted = [...items]
      ..sort((a, b) => (pOf(a) - aim).abs().compareTo((pOf(b) - aim).abs()));
    return sorted;
  }
}

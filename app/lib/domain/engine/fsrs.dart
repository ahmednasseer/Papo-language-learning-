import 'dart:math' as math;

/// How a review went, in FSRS terms.
enum ReviewGrade {
  /// Wrong, answer had to be shown.
  again(1),

  /// Right, but after a hint.
  hard(2),

  /// Right on the first try.
  good(3),

  /// Unused for now: Papo never asks learners to rate themselves.
  easy(4);

  new(this.value);
  final int value;
}

/// Memory state of one knowledge component («نموذج الذاكرة FSRS»).
final class MemoryState {
  const new({
    required this.difficulty,
    required this.stability,
    required this.lastReview,
    required this.reps,
    required this.lapses,
  });

  /// D, 1 (easy) … 10 (hard).
  final double difficulty;

  /// S in days: the interval at which recall chance is 90%.
  final double stability;
  final DateTime lastReview;
  final int reps;
  final int lapses;
}

/// FSRS-5 with its published default parameters («إعدادات FSRS الافتراضية»:
/// defaults first,
/// tuned on Papo data after ~1000 learners). Pure Dart («domain لمحرك التعلم»).
class Fsrs {
  const new({this.desiredRetention = 0.9, this.weights = defaultWeights});

  /// «نموذج الذاكرة FSRS»: due when predicted recall drops to 0.90 (allowed
  /// 0.85–0.90).
  final double desiredRetention;
  final List<double> weights;

  static const List<double> defaultWeights = [
    0.40255, 1.18385, 3.173, 15.69105, 7.1949, 0.5345, 1.4604, 0.0046, //
    1.54575, 0.1192, 1.01925, 1.9395, 0.11, 0.29605, 2.2698, 0.2315, //
    2.9898, 0.51655, 0.6621,
  ];

  static const double _decay = -0.5;
  static const double _factor = 19 / 81;

  /// «إعدادات FSRS الافتراضية»: fixed fallback ladder and hard cap, in days.
  static const List<int> fallbackDays = [1, 3, 7, 16, 35, 90];
  static const double maxIntervalDays = 365;

  double _w(int i) => weights[i];

  /// Predicted recall after [elapsedDays] for stability [stability].
  static double retrievability(double elapsedDays, double stability) =>
      math.pow(1 + _factor * elapsedDays / stability, _decay).toDouble();

  double recallAt(MemoryState s, DateTime when) =>
      retrievability(_days(s.lastReview, when), s.stability);

  /// Days until recall falls to [desiredRetention].
  double intervalDays(double stability) {
    final i =
        stability /
        _factor *
        (math.pow(desiredRetention, 1 / _decay).toDouble() - 1);
    return i.clamp(1, maxIntervalDays);
  }

  DateTime dueAt(MemoryState s) => s.lastReview.add(
    Duration(minutes: (intervalDays(s.stability) * 24 * 60).round()),
  );

  MemoryState first(ReviewGrade g, DateTime now) => MemoryState(
    difficulty: _initialDifficulty(g.value),
    stability: _w(g.value - 1),
    lastReview: now,
    reps: 1,
    lapses: g == ReviewGrade.again ? 1 : 0,
  );

  MemoryState review(MemoryState s, ReviewGrade g, DateTime now) {
    final elapsed = _days(s.lastReview, now);
    final r = retrievability(elapsed, s.stability);
    final d = _nextDifficulty(s.difficulty, g.value);
    final double stability;
    if (elapsed < 1) {
      // Same-day review (FSRS-5): small change only.
      stability = s.stability * math.exp(_w(17) * (g.value - 3 + _w(18)));
    } else if (g == ReviewGrade.again) {
      // «بعد الغلط نسأل تاني»: a lapse lowers S by formula, never back to day
      // one.
      final lapse =
          _w(11) *
          math.pow(d, -_w(12)) *
          (math.pow(s.stability + 1, _w(13)) - 1) *
          math.exp(_w(14) * (1 - r));
      stability = math.min(lapse, s.stability);
    } else {
      final hardPenalty = g == ReviewGrade.hard ? _w(15) : 1.0;
      final easyBonus = g == ReviewGrade.easy ? _w(16) : 1.0;
      stability =
          s.stability *
          (math.exp(_w(8)) *
                  (11 - d) *
                  math.pow(s.stability, -_w(9)) *
                  (math.exp(_w(10) * (1 - r)) - 1) *
                  hardPenalty *
                  easyBonus +
              1);
    }
    return MemoryState(
      difficulty: d,
      stability: stability.clamp(0.01, maxIntervalDays * 4),
      lastReview: now,
      reps: s.reps + 1,
      lapses: s.lapses + (g == ReviewGrade.again ? 1 : 0),
    );
  }

  double _initialDifficulty(int g) =>
      (_w(4) - math.exp(_w(5) * (g - 1)) + 1).clamp(1, 10);

  double _nextDifficulty(double d, int g) {
    final delta = -_w(6) * (g - 3);
    final damped = d + delta * (10 - d) / 9;
    final reverted =
        _w(7) * _initialDifficulty(ReviewGrade.easy.value) +
        (1 - _w(7)) * damped;
    return reverted.clamp(1, 10);
  }

  static double _days(DateTime from, DateTime to) =>
      to.difference(from).inMinutes / (24 * 60);
}

/// «إمتى المهارة تبقى متقنة»: when a skill counts as mastered.
abstract final class Mastery {
  static bool isMastered({
    required Fsrs fsrs,
    required MemoryState state,
    required DateTime firstLearned,
    required DateTime? lastCorrect,
    required Set<DateTime> productionCorrectDays,
    required DateTime now,
  }) {
    final inAWeek = now.add(const Duration(days: 7));
    final recallInAWeek = fsrs.recallAt(state, inAWeek);
    final days = {
      for (final d in productionCorrectDays) DateTime(d.year, d.month, d.day),
    };
    final settled =
        lastCorrect != null &&
        lastCorrect.difference(firstLearned) >= const Duration(hours: 48);
    return recallInAWeek >= 0.9 && days.length >= 2 && settled;
  }
}

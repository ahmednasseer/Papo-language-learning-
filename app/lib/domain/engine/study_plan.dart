/// Honest time to a level («وقت كل مستوى بصراحة» 🔵): cumulative hours from
/// Goethe's
/// guidance (A1 ≈ 150 lessons of 45 min ≈ 112 h, A2 ≈ 225 h, B1 ≈ 337 h).
abstract final class StudyPlan {
  static const Map<String, int> hoursToLevel = {
    'A1': 112,
    'A2': 225,
    'B1': 337,
  };

  static const List<int> dailyMinuteOptions = [5, 10, 15, 20];

  /// Months to reach [level] at [minutesPerDay], rounded, at least 1.
  static int monthsTo(String level, int minutesPerDay) {
    final hours = hoursToLevel[level] ?? hoursToLevel['A1']!;
    final months = (hours * 60 / minutesPerDay / 30).round();
    return months < 1 ? 1 : months;
  }

  /// Words a learner knows at a level («عدد كلمات كل مستوى»).
  static int wordsAt(String level) => switch (level) {
    'A2' => 1300,
    'B1' => 2400,
    _ => 650,
  };
}

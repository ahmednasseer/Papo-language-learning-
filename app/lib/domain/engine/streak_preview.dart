/// Local streak estimate, shown as pending until the server confirms it.
/// The device clock is not trusted for the real streak («ساعة الموبايل مش
/// مصدقة», «رقم السيرفر يكسب»).
abstract final class StreakPreview {
  /// Consecutive days with a finished lesson, ending today or yesterday,
  /// so the streak does not look broken before today's lesson.
  static int days(Iterable<DateTime> lessonDays, DateTime today) {
    final days = {for (final d in lessonDays) _day(d)};
    var cursor = _day(today);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// The last seven days, oldest first and today last: `true` where a lesson
  /// was finished. The lesson-end streak step draws them as dots.
  static List<bool> week(Iterable<DateTime> lessonDays, DateTime today) {
    final days = {for (final d in lessonDays) _day(d)};
    final end = _day(today);
    return List.unmodifiable([
      for (var i = 6; i >= 0; i--)
        days.contains(DateTime(end.year, end.month, end.day - i)),
    ]);
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}

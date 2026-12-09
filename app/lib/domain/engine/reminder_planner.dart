/// What a reminder says. Every kind carries something useful («إشعار فيه
/// قيمة»);
/// none uses guilt, threats or fake urgency («إشعارات من غير ذنب»).
enum ReminderKind {
  wordOfDay,
  newSituation,
  dueWords,
  todaysLesson,
  phraseOfDay,
  comeBackWarm,
  examSoon,
}

final class PlannedReminder {
  const new({required this.at, required this.kind, required this.variant});
  final DateTime at;
  final ReminderKind kind;

  /// Which wording of that kind, rotated so two in a row never repeat.
  final int variant;
}

/// Plans local reminders for the next days. Pure Dart («domain لمحرك التعلم»).
///
/// - One learning reminder a day at most; 5 a week in the first 14 days
///   («تذكير واحد في اليوم»).
/// - At the learner's own study time, never 22:00–09:00, and not during
///   Friday prayer («الإشعار في وقت المذاكرة» 🔵).
/// - Ignored 3 times → every other day. 7 days quiet → one warm message,
///   then weekly, at a natural start (Saturday/Sunday, first of the month).
///   30 days quiet → nothing, except an exam reminder they asked for
///   («تقليل الإشعارات المتجاهلة», «مواعيد رسايل الرجوع», «سكوت بعد 30 يوم»).
class ReminderPlanner {
  const new();

  static const int variantsPerKind = 3;
  static const int quietFromHour = 22;
  static const int quietUntilHour = 9;

  List<PlannedReminder> plan({
    required DateTime now,
    required int minutesAfterMidnight,
    required DateTime firstOpen,
    required DateTime? lastActive,
    required int ignoredInARow,
    required int dueWords,
    required DateTime? examDate,
    required DateTime? mutedUntil,
    int days = 14,
  }) {
    final out = <PlannedReminder>[];
    final today = DateTime(now.year, now.month, now.day);
    final quietDays = lastActive == null
        ? now.difference(firstOpen).inDays
        : today
              .difference(
                DateTime(lastActive.year, lastActive.month, lastActive.day),
              )
              .inDays;
    final everyOtherDay = ignoredInARow >= 3;
    var variantSeed = now.day;

    for (var d = 0; d < days; d++) {
      final day = today.add(Duration(days: d));
      final at = _safeTime(day, minutesAfterMidnight);
      if (!at.isAfter(now)) continue;
      if (mutedUntil != null && at.isBefore(mutedUntil)) continue;

      final exam = examDate;
      if (exam != null) {
        final left = DateTime(
          exam.year,
          exam.month,
          exam.day,
        ).difference(day).inDays;
        if (left == 30 || left == 7 || left == 1) {
          out.add(
            PlannedReminder(at: at, kind: ReminderKind.examSoon, variant: left),
          );
          continue;
        }
      }
      final quietThatDay = quietDays + d;
      if (quietThatDay >= 30) continue; // «سكوت بعد 30 يوم»
      if (quietThatDay >= 7) {
        // One warm message, then weekly, only at natural starts («مواعيد رسايل
        // الرجوع»).
        final natural =
            day.weekday == DateTime.saturday ||
            day.weekday == DateTime.sunday ||
            day.day == 1;
        final alreadyWarm = out.any((r) => r.kind == ReminderKind.comeBackWarm);
        final weekSinceLast =
            out.isEmpty || day.difference(out.last.at).inDays >= 7;
        if (natural && (!alreadyWarm || weekSinceLast)) {
          out.add(
            PlannedReminder(
              at: at,
              kind: ReminderKind.comeBackWarm,
              variant: variantSeed++ % variantsPerKind,
            ),
          );
        }
        continue;
      }
      if (everyOtherDay && d.isOdd) continue;
      if (day.difference(firstOpen).inDays < 14 && _inSameWeek(out, day) >= 5) {
        continue;
      }
      final kinds = [
        if (dueWords > 0) ReminderKind.dueWords,
        ReminderKind.wordOfDay,
        ReminderKind.todaysLesson,
        ReminderKind.newSituation,
        ReminderKind.phraseOfDay,
      ];
      final kind = kinds[d % kinds.length];
      out.add(
        PlannedReminder(
          at: at,
          kind: kind,
          variant: variantSeed++ % variantsPerKind,
        ),
      );
    }
    return out;
  }

  static int _inSameWeek(List<PlannedReminder> out, DateTime day) {
    final start = day.subtract(Duration(days: day.weekday % 7));
    return out
        .where(
          (r) =>
              !r.at.isBefore(start) &&
              r.at.isBefore(start.add(const Duration(days: 7))),
        )
        .length;
  }

  /// Moves a time out of quiet hours and Friday prayer.
  static DateTime _safeTime(DateTime day, int minutes) {
    var hour = minutes ~/ 60;
    var minute = minutes % 60;
    if (hour >= quietFromHour) {
      hour = 21;
      minute = 30;
    } else if (hour < quietUntilHour) {
      hour = quietUntilHour;
      minute = 0;
    }
    if (day.weekday == DateTime.friday && hour >= 12 && hour < 14) {
      hour = 14;
      minute = 0;
    }
    return DateTime(day.year, day.month, day.day, hour, minute);
  }
}

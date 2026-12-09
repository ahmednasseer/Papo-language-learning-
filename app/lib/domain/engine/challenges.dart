/// What the learner did today, counted on the device.
final class DailyActivity {
  const new({this.lessons = 0, this.reviewed = 0, this.spoken = 0});

  factory fromJson(Map<String, Object?> j) => DailyActivity(
    lessons: j['lessons'] as int? ?? 0,
    reviewed: j['reviewed'] as int? ?? 0,
    spoken: j['spoken'] as int? ?? 0,
  );

  final int lessons;

  /// Answers in review sessions of due words.
  final int reviewed;

  /// Speaking exercises answered, out loud or silently.
  final int spoken;

  DailyActivity add(DailyActivity o) => DailyActivity(
    lessons: lessons + o.lessons,
    reviewed: reviewed + o.reviewed,
    spoken: spoken + o.spoken,
  );

  Map<String, int> toJson() => {
    'lessons': lessons,
    'reviewed': reviewed,
    'spoken': spoken,
  };
}

enum ChallengeKind { finishLesson, reviewDue, speakSentences }

final class Challenge {
  const new({
    required this.kind,
    required this.progress,
    required this.target,
    required this.xp,
  });
  final ChallengeKind kind;
  final int progress;
  final int target;

  /// Shown as "+N XP"; the server grants it from the events («السيرفر بيحسب XP
  /// والسلسلة»).
  final int xp;
  bool get done => progress >= target;
}

/// «تحديات بتعلّم»: three a day, each real learning (finish a lesson, review
/// due
/// words, say sentences). No random rewards, no timers («ممنوع العشوائية»,
/// «ممنوع العداد وبيع حماية السلسلة»).
abstract final class DailyChallenges {
  static List<Challenge> forToday(DailyActivity a) => [
    Challenge(
      kind: ChallengeKind.finishLesson,
      progress: a.lessons,
      target: 1,
      xp: 10,
    ),
    Challenge(
      kind: ChallengeKind.reviewDue,
      progress: a.reviewed,
      target: 10,
      xp: 10,
    ),
    Challenge(
      kind: ChallengeKind.speakSentences,
      progress: a.spoken,
      target: 5,
      xp: 15,
    ),
  ];
}

/// Badges mark real abilities and effort, never luck («الجواهر على تعلّم
/// حقيقي», «ممنوع العشوائية»).
enum BadgeKind {
  firstLesson,
  firstWords,
  firstSpeaking,
  streak7,
  streak30,
  words50,
  unitDone,
  grammarMastered,
}

final class BadgeFacts {
  const new({
    required this.lessons,
    required this.words,
    required this.recordings,
    required this.bestStreak,
    required this.unitsDone,
    required this.grammarMastered,
  });
  final int lessons;
  final int words;
  final int recordings;
  final int bestStreak;
  final int unitsDone;
  final int grammarMastered;
}

final class BadgeState {
  const new({required this.kind, required this.progress, required this.target});
  final BadgeKind kind;
  final int progress;
  final int target;
  bool get earned => progress >= target;
}

abstract final class Badges {
  static List<BadgeState> evaluate(BadgeFacts f) => [
    BadgeState(kind: BadgeKind.firstLesson, progress: f.lessons, target: 1),
    BadgeState(kind: BadgeKind.firstWords, progress: f.words, target: 10),
    BadgeState(
      kind: BadgeKind.firstSpeaking,
      progress: f.recordings,
      target: 1,
    ),
    BadgeState(kind: BadgeKind.streak7, progress: f.bestStreak, target: 7),
    BadgeState(kind: BadgeKind.words50, progress: f.words, target: 50),
    BadgeState(kind: BadgeKind.unitDone, progress: f.unitsDone, target: 1),
    BadgeState(
      kind: BadgeKind.grammarMastered,
      progress: f.grammarMastered,
      target: 1,
    ),
    BadgeState(kind: BadgeKind.streak30, progress: f.bestStreak, target: 30),
  ];
}

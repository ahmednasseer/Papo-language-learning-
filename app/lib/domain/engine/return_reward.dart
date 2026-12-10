/// The gems for the welcome-back review («رحلة الالتزام»، «الجواهر على تعلّم
/// حقيقي»): earned by finishing the review, never for coming back. Pure Dart;
/// the server runs the same rule before it credits anything («السيرفر بيحسب
/// XP والسلسلة»).
abstract final class ReturnRewardPolicy {
  /// 🔵 Same size as the rule's example «+5 💎: افتكرت 12 كلمة جه وقتها».
  static const int gems = 5;

  /// «مفيش جواهر على تكرار في خلال 7 أيام».
  static const Duration once = Duration(days: 7);

  /// Gems for a review finished at [finishedAt], or 0 when there was no
  /// finished review or the last return reward was under [once] ago.
  static int gemsFor({
    required DateTime? finishedAt,
    required DateTime? lastRewardAt,
  }) {
    if (finishedAt == null) return 0;
    if (lastRewardAt != null && finishedAt.difference(lastRewardAt) < once) {
      return 0;
    }
    return gems;
  }
}

/// What the learner earned for the review in the welcome-back journey.
final class ReturnReward {
  const new({required this.gems, required this.words});

  /// 0 when the review was already rewarded this week.
  final int gems;

  /// Words the review brought back (no longer due), 0 when unknown.
  final int words;
}

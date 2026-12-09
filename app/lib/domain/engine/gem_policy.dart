/// Who may buy a gem pack right now («الفلوس والصغيرين», ADR-0009). Pure Dart;
/// the
/// server runs the same rule again before it credits anything («السيرفر بيحسب
/// XP والسلسلة»).
enum GemVerdict { allowed, needsParentConsent, monthlyCapReached }

abstract final class GemPolicy {
  /// 🔵 One pack a month for learners who did not confirm 18+.
  static const int minorMonthlyPacks = 1;

  static GemVerdict verdict({
    required bool adult,
    required bool parentConsent,
    required int packsThisMonth,
  }) {
    if (adult) return GemVerdict.allowed;
    if (!parentConsent) return GemVerdict.needsParentConsent;
    return packsThisMonth >= minorMonthlyPacks
        ? GemVerdict.monthlyCapReached
        : GemVerdict.allowed;
  }

  static GemVerdict? fromServer(String? raw) => switch (raw) {
    'allowed' => GemVerdict.allowed,
    'needs_parent_consent' => GemVerdict.needsParentConsent,
    'monthly_cap_reached' => GemVerdict.monthlyCapReached,
    _ => null,
  };
}

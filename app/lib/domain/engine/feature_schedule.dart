/// «الميزات بالجواهر مش بالأيام» (ADR-0020): nothing opens by days or by unit
/// any more. Core learning is free and open from day one; Papo AI and live
/// classes (real running cost) open with gems at a fixed, visible price; a
/// story before its unit can be opened early with gems. The server owns every
/// price and every spend; these numbers are the display copy («السعر ظاهر
/// وثابت», «السيرفر بيحسب XP والسلسلة»). Pure Dart («domain لمحرك التعلم»).
abstract final class FeaturePrices {
  /// 🔵 One «يوم كلام» with Papo AI.
  static const int aiDay = 15;

  /// 🔵 A story before its unit.
  static const int earlyStory = 40;

  /// 🔵 Gems that come with each month of Plus.
  static const int plusMonthlyGems = 500;

  /// Gems for one new lesson («الجواهر على تعلّم حقيقي»), to say how many
  /// lessons earn what is missing.
  static const int perLesson = 5;
}

/// Why a paid feature is open, or what it needs.
enum AccessReason {
  /// Core learning: always open, never for gems.
  free,

  /// Plus includes it.
  plus,

  /// Paid for today already.
  paid,

  /// The free first day of Papo AI.
  trial,

  /// Reached in the curriculum (stories).
  reached,

  /// Costs [FeatureAccess.price]; the learner has enough gems.
  canPay,

  /// Costs [FeatureAccess.price]; [FeatureAccess.missing] gems short.
  notEnough,
}

final class FeatureAccess {
  const new({required this.reason, this.price = 0, this.gems = 0});

  /// A paid feature that is closed: can pay, or [missing] short.
  factory priced({required int price, required int gems}) => FeatureAccess(
    reason: gems >= price ? AccessReason.canPay : AccessReason.notEnough,
    price: price,
    gems: gems,
  );

  /// A story: free once its unit is reached or it was opened early; before
  /// that, an optional early opening with gems («الطريقة الصح هي الافتراضية»).
  factory story({
    required bool reached,
    required bool ownedEarly,
    required int gems,
  }) => reached || ownedEarly
      ? const FeatureAccess(reason: AccessReason.reached)
      : FeatureAccess.priced(price: FeaturePrices.earlyStory, gems: gems);

  /// What the server says about Papo AI today (`access` in /v1/ai/status).
  factory fromServer(Map<String, Object?>? raw) {
    if (raw == null) return const FeatureAccess(reason: AccessReason.trial);
    final gems = (raw['gems'] as num?)?.toInt() ?? 0;
    final price = (raw['price'] as num?)?.toInt() ?? FeaturePrices.aiDay;
    return switch (raw['reason']) {
      'plus' => FeatureAccess(reason: AccessReason.plus, gems: gems),
      'pass' => FeatureAccess(reason: AccessReason.paid, gems: gems),
      'trial' => FeatureAccess(reason: AccessReason.trial, gems: gems),
      _ => FeatureAccess.priced(price: price, gems: gems),
    };
  }

  final AccessReason reason;
  final int price;
  final int gems;

  bool get open => switch (reason) {
    AccessReason.free ||
    AccessReason.plus ||
    AccessReason.paid ||
    AccessReason.trial ||
    AccessReason.reached => true,
    AccessReason.canPay || AccessReason.notEnough => false,
  };

  int get missing => open ? 0 : (price - gems).clamp(0, price);

  /// New lessons that would earn what is missing — the first way out is
  /// always learning, then gem packs.
  int get lessonsToEarn => (missing / FeaturePrices.perLesson).ceil();
}

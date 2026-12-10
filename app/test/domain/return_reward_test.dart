import 'package:flutter_test/flutter_test.dart';
import 'package:papo/domain/engine/return_reward.dart';

/// «الجواهر على تعلّم حقيقي»: the welcome-back gems come from the review,
/// never from coming back, and not twice in 7 days.
void main() {
  final day = DateTime(2026, 12, 9, 9);

  test('no finished review, no gems', () {
    expect(ReturnRewardPolicy.gemsFor(finishedAt: null, lastRewardAt: null), 0);
  });

  test('a finished review earns the fixed, shown amount', () {
    expect(
      ReturnRewardPolicy.gemsFor(finishedAt: day, lastRewardAt: null),
      ReturnRewardPolicy.gems,
    );
  });

  test('not again within 7 days, again after', () {
    final last = day.subtract(const Duration(days: 6));
    expect(ReturnRewardPolicy.gemsFor(finishedAt: day, lastRewardAt: last), 0);
    expect(
      ReturnRewardPolicy.gemsFor(
        finishedAt: day,
        lastRewardAt: day.subtract(const Duration(days: 7)),
      ),
      ReturnRewardPolicy.gems,
    );
  });
}

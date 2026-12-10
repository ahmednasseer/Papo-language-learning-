import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/repositories/economy_repository.dart';
import 'package:papo/domain/engine/return_reward.dart';

import '../../testing/fakes.dart';

/// The welcome-back review reward is recorded once per finished review, as
/// a fact the server grants from («السيرفر بيحسب XP والسلسلة»).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late FakeClock clock;
  late LocalEconomyRepository repo;
  final start = DateTime(2026, 12, 9, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(start);
    repo = LocalEconomyRepository(
      db: db,
      outbox: OutboxStore(db),
      clock: clock,
      ids: SequentialIds(),
      logger: AppLogger(sink: RecordingLogSink()),
      hasBackend: false,
    );
  });
  tearDown(() => db.close());

  Future<void> finishReview(String id, DateTime at) => db
      .into(db.lessonCompletions)
      .insert(
        LessonCompletionsCompanion.insert(
          lessonId: id,
          completedAt: at,
          xpPending: 10,
          perfect: true,
          newWords: 0,
        ),
      );

  Future<int> rewardEvents() async => (await db.select(db.outboxEvents).get())
      .where((e) => e.type == 'return_review_rewarded')
      .length;

  test('no review since the journey opened: nothing', () async {
    await finishReview('review-old', start.subtract(const Duration(days: 9)));
    final r = await repo.claimReturnReward(since: start, words: 3);
    expect(r, isA<Ok<ReturnReward?>>().having((o) => o.value, 'value', null));
    expect(await rewardEvents(), 0);
  });

  test('a finished review earns gems once, even if asked twice', () async {
    await finishReview('review-1', start.add(const Duration(minutes: 3)));
    final first = await repo.claimReturnReward(since: start, words: 4);
    final again = await repo.claimReturnReward(since: start, words: 4);
    for (final r in [first, again]) {
      expect((r as Ok<ReturnReward?>).value?.gems, ReturnRewardPolicy.gems);
    }
    expect(await rewardEvents(), 1);
  });

  test('another return review within 7 days earns no gems', () async {
    await finishReview('review-1', start.add(const Duration(minutes: 3)));
    await repo.claimReturnReward(since: start, words: 4);
    final later = start.add(const Duration(days: 4));
    clock.current = later;
    await finishReview('review-2', later.add(const Duration(minutes: 2)));
    final r = await repo.claimReturnReward(since: later, words: 2);
    expect((r as Ok<ReturnReward?>).value?.gems, 0);
    expect(await rewardEvents(), 1);
  });
}

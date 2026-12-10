import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/domain/engine/return_reward.dart';

/// Streak protection the learner holds («سلسلة بتسامح», «حماية السلسلة»).
/// Device values are
/// a preview; the server owns the real numbers («السيرفر بيحسب XP والسلسلة»,
/// «رقم السيرفر يكسب»).
final class StreakState {
  const new({
    required this.studiedDays,
    required this.freezes,
    required this.repairUsedThisMonth,
    required this.vacationDaysLeft,
    required this.best,
  });

  final Set<DateTime> studiedDays;

  /// Starts at 2 free, max 3 («حماية السلسلة»).
  final int freezes;
  final bool repairUsedThisMonth;

  /// 14 days a year («حماية السلسلة»).
  final int vacationDaysLeft;
  final int best;
}

/// One shop item. Prices are fixed and shown before buying («السعر ظاهر
/// وثابت»). Gems
/// only buy optional things («الجواهر للحاجات الاختيارية»).
final class ShopItem {
  const new({
    required this.id,
    required this.nameAr,
    required this.detailAr,
    required this.price,
    required this.kind,
  });
  final String id;
  final String nameAr;
  final String detailAr;
  final int price;
  final ShopItemKind kind;
}

enum ShopItemKind { freeze, giftFreeze, outfit, theme, story }

abstract interface class EconomyRepository {
  Future<Result<StreakState>> streak();

  /// The unit chest: fixed reward, opened by finishing the unit («الصندوق
  /// محتواه باين»).
  Future<Result<bool>> chestClaimed(String packId);
  Future<Result<void>> claimChest({
    required String packId,
    required int gems,
    required int freezes,
  });

  /// The welcome-back review reward («رحلة الالتزام»): `Ok(null)` when no
  /// review finished since [since]; otherwise the gems earned (0 when it was
  /// already given this week, «الجواهر على تعلّم حقيقي»). Recorded once per
  /// review as a fact the server grants from.
  Future<Result<ReturnReward?>> claimReturnReward({
    required DateTime since,
    required int words,
  });

  /// Spending needs the server to confirm the balance («الجواهر من التعلم أو
  /// المتجر»).
  Future<Result<void>> buy(ShopItem item);

  /// Items bought on this device (a preview until the server confirms):
  /// outfits, themes and stories opened early («الميزات بالجواهر مش
  /// بالأيام»).
  Future<Result<Set<String>>> ownedItems();
  List<ShopItem> get catalog;
}

class LocalEconomyRepository implements EconomyRepository {
  new({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._ids,
    required this._logger,
    required this._hasBackend,
  });

  final AppDatabase _db;
  final OutboxStore _outbox;
  final Clock _clock;
  final IdGenerator _ids;
  final AppLogger _logger;
  final bool _hasBackend;

  static const int startFreezes = 2;
  static const int maxFreezes = 3;
  static const int vacationDaysPerYear = 14;

  @override
  List<ShopItem> get catalog => const [
    ShopItem(
      id: 'freeze',
      nameAr: 'تجميدة سلسلة',
      detailAr: 'لحد 3 في نفس الوقت',
      price: 50,
      kind: ShopItemKind.freeze,
    ),
    ShopItem(
      id: 'gift-freeze',
      nameAr: 'هادي صاحبك تجميدة',
      detailAr: 'تحمي سلسلته يوم',
      price: 50,
      kind: ShopItemKind.giftFreeze,
    ),
    ShopItem(
      id: 'outfit-scarf',
      nameAr: 'كوفية لـ Papo',
      detailAr: 'شكل بس، مش بيأثر على التعلم',
      price: 120,
      kind: ShopItemKind.outfit,
    ),
    ShopItem(
      id: 'theme-night',
      nameAr: 'ثيم ليلي',
      detailAr: 'ألوان أهدى للعين',
      price: 150,
      kind: ShopItemKind.theme,
    ),
    ShopItem(
      id: 'story-berlin',
      nameAr: 'قصة إضافية: يوم في برلين',
      detailAr: 'بتتفتح ببلاش كمان لما توصل الوحدة 4',
      price: 200,
      kind: ShopItemKind.story,
    ),
  ];

  AppFailure _storage(Object e) {
    _logger.error('economy', {'failure': '${e.runtimeType}'});
    return const StorageFailure();
  }

  Future<Map<String, Object?>> _kv(String key) async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row == null
        ? const {}
        : (jsonDecode(row.value) as Map).cast<String, Object?>();
  }

  @override
  Future<Result<StreakState>> streak() => Result.guard(() async {
    final rows = await _db.select(_db.lessonCompletions).get();
    final days = {
      for (final r in rows)
        DateTime(r.completedAt.year, r.completedAt.month, r.completedAt.day),
    };
    final state = await _kv('streak.local');
    final now = _clock.now();
    final repairMonth = state['repairMonth'] as String?;
    return StreakState(
      studiedDays: days,
      freezes: ((state['freezes'] as int?) ?? startFreezes).clamp(
        0,
        maxFreezes,
      ),
      repairUsedThisMonth: repairMonth == '${now.year}-${now.month}',
      vacationDaysLeft:
          vacationDaysPerYear -
          ((state['vacationUsed${now.year}'] as int?) ?? 0),
      best: _bestRun(days),
    );
  }, onError: _storage);

  static int _bestRun(Set<DateTime> days) {
    final sorted = days.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? prev;
    for (final d in sorted) {
      run = prev != null && d.difference(prev).inDays == 1 ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  @override
  Future<Result<bool>> chestClaimed(String packId) => Result.guard(
    () async => (await _kv('chest.$packId'))['claimed'] == true,
    onError: _storage,
  );

  @override
  Future<Result<void>> claimChest({
    required String packId,
    required int gems,
    required int freezes,
  }) => Result.guard(() async {
    final now = _clock.now();
    await _db.transaction(() async {
      final s = await _kv('streak.local');
      final next = {
        ...s,
        'freezes': (((s['freezes'] as int?) ?? startFreezes) + freezes).clamp(
          0,
          maxFreezes,
        ),
      };
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(
              key: 'streak.local',
              value: jsonEncode(next),
            ),
          );
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(
              key: 'chest.$packId',
              value: jsonEncode({'claimed': true}),
            ),
          );
      // The server grants the gems from this fact («السيرفر بيحسب XP والسلسلة»,
      // «الجواهر على تعلّم حقيقي»).
      await _outbox.append([
        NewEvent(
          eventId: _ids.newId(),
          type: 'chest_opened',
          createdAt: now,
          payload: {'packId': packId, 'gems': gems, 'freezes': freezes},
        ),
      ]);
    });
  }, onError: _storage);

  @override
  Future<Result<ReturnReward?>> claimReturnReward({
    required DateTime since,
    required int words,
  }) => Result.guard(() async {
    final review =
        await (_db.select(_db.lessonCompletions)
              ..where(
                (t) =>
                    t.lessonId.like('review-%') &
                    t.completedAt.isBiggerOrEqualValue(since),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (review == null) return null;
    final state = await _kv(_returnKey);
    if (state['reviewId'] == review.lessonId) {
      return ReturnReward(
        gems: (state['gems'] as int?) ?? 0,
        words: (state['words'] as int?) ?? words,
      );
    }
    final lastAt = DateTime.tryParse((state['rewardedAt'] as String?) ?? '');
    final gems = ReturnRewardPolicy.gemsFor(
      finishedAt: review.completedAt,
      lastRewardAt: lastAt,
    );
    await _db.transaction(() async {
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(
              key: _returnKey,
              value: jsonEncode({
                'reviewId': review.lessonId,
                'gems': gems,
                'words': words,
                'rewardedAt': gems > 0
                    ? review.completedAt.toIso8601String()
                    : lastAt?.toIso8601String(),
              }),
            ),
          );
      if (gems > 0) {
        // The server grants the gems from this fact («السيرفر بيحسب XP
        // والسلسلة»).
        await _outbox.append([
          NewEvent(
            eventId: _ids.newId(),
            type: 'return_review_rewarded',
            createdAt: _clock.now(),
            payload: {
              'reviewId': review.lessonId,
              'words': words,
              'gems': gems,
            },
          ),
        ]);
      }
    });
    return ReturnReward(gems: gems, words: words);
  }, onError: _storage);

  static const String _returnKey = 'return.reward';

  @override
  Future<Result<void>> buy(ShopItem item) async {
    // «الجواهر من التعلم أو المتجر»: balances live on the server. Without it
    // nothing is spent.
    if (!_hasBackend) return const Err(OfflineFailure());
    return await Result.guard(() async {
      await _db.transaction(() async {
        final owned = ((await _kv('owned.items'))['ids'] as List?) ?? const [];
        await _db
            .into(_db.keyValues)
            .insertOnConflictUpdate(
              KeyValuesCompanion.insert(
                key: 'owned.items',
                value: jsonEncode({
                  'ids': {...owned.cast<String>(), item.id}.toList(),
                }),
              ),
            );
        await _outbox.append([
          NewEvent(
            eventId: _ids.newId(),
            type: 'shop_purchase_requested',
            createdAt: _clock.now(),
            payload: {'itemId': item.id, 'price': item.price},
          ),
        ]);
      });
    }, onError: _storage);
  }

  @override
  Future<Result<Set<String>>> ownedItems() => Result.guard(() async {
    final ids = ((await _kv('owned.items'))['ids'] as List?) ?? const [];
    return ids.cast<String>().toSet();
  }, onError: _storage);
}

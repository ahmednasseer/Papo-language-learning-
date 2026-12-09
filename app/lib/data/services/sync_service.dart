import 'package:papo/core/app_failure.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/outbox/outbox_store.dart';

/// Server reply to one batch («السيرفر بيحسب XP والسلسلة», «شاشة التحديث
/// الإجباري», «رقم السيرفر يكسب»).
final class SyncAck {
  const new({
    required this.acceptedIds,
    required this.rejected,
    this.serverXp,
    this.serverStreak,
    this.minSupportedBuild,
  });

  /// Stored or already seen (duplicates count as accepted, «UUID لكل حدث»).
  final List<String> acceptedIds;

  /// eventId → reason. These go to dead-letter («dead-letter»).
  final Map<String, String> rejected;
  final int? serverXp;
  final int? serverStreak;
  final int? minSupportedBuild;
}

/// Talks to the backend (`POST /sync` on API Gateway, ADR-0006).
/// Implementations: [NoBackendSyncService] now, an AWS one later,
/// and `FakeSyncService` in `testing/` («interface وfake لكل Repository»).
abstract interface class SyncService {
  Future<Result<SyncAck>> push(List<OutboxEvent> batch);

  /// «مسح الحساب»: deletes the learner's data on the server and at every
  /// processor (AI, speech, analytics).
  Future<Result<void>> deleteMyData();
}

/// Used until the AWS backend exists: everything stays queued on the device.
class NoBackendSyncService implements SyncService {
  const new();

  @override
  Future<Result<SyncAck>> push(List<OutboxEvent> batch) async =>
      const Err(OfflineFailure());

  /// Nothing was ever stored on a server.
  @override
  Future<Result<void>> deleteMyData() async => const Ok(null);
}

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/services/sync_service.dart';

/// Summary of one sync run.
final class SyncReport {
  const new({required this.sent, required this.dead, required this.ack});
  final int sent;
  final int dead;
  final SyncAck? ack;
}

/// Drains the outbox in `seq` order, one batch at a time.
///
/// - Events leave only after the server acks them («ترتيب الأحداث»).
/// - Rejected events go to dead-letter; the rest keep flowing («dead-letter»).
/// - On a failed call nothing is removed and the run stops; the caller
/// schedules the next try with backoff («إعادة المحاولة بـ backoff», «مواعيد
/// المزامنة»).
class OutboxSyncer {
  new({
    required this._store,
    required this._service,
    required this._logger,
    this.batchSize = 100,
  });

  final OutboxStore _store;
  final SyncService _service;
  final AppLogger _logger;

  /// Batches keep request counts inside the AWS free tier («تكلفة الباك إند»).
  final int batchSize;

  Future<Result<SyncReport>> run() async {
    var sent = 0;
    var dead = 0;
    SyncAck? lastAck;
    while (true) {
      final batch = await _store.pending(limit: batchSize);
      if (batch.isEmpty) break;
      final result = await _service.push(batch);
      switch (result) {
        case Err(:final failure):
          await _store.recordFailedAttempt([for (final e in batch) e.eventId]);
          _logger.warn('sync failed', {'failure': '${failure.runtimeType}'});
          return sent == 0 && dead == 0
              ? Err(failure)
              : Ok(SyncReport(sent: sent, dead: dead, ack: lastAck));
        case Ok(value: final ack):
          lastAck = ack;
          await _store.removeAcked(ack.acceptedIds);
          for (final entry in ack.rejected.entries) {
            await _store.markDead(entry.key, entry.value);
          }
          sent += ack.acceptedIds.length;
          dead += ack.rejected.length;
          final handled = ack.acceptedIds.length + ack.rejected.length;
          if (handled == 0) {
            // Server answered but took nothing: stop instead of looping.
            return const Err(UnexpectedFailure());
          }
      }
    }
    _logger.info('sync done', {'count': sent});
    return Ok(SyncReport(sent: sent, dead: dead, ack: lastAck));
  }
}

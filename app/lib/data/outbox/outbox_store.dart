import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:papo/data/db/app_database.dart';

/// Current shape of every event the app writes («نسخة schema في كل حدث»).
const int eventSchemaVersion = 1;

/// An event as it leaves the device.
final class OutboxEvent {
  const new({
    required this.seq,
    required this.eventId,
    required this.type,
    required this.payload,
    required this.schemaVersion,
    required this.createdAt,
  });

  final int seq;
  final String eventId;
  final String type;
  final Map<String, Object?> payload;
  final int schemaVersion;
  final DateTime createdAt;
}

/// A new event before it gets its `seq`.
final class NewEvent {
  const new({
    required this.eventId,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  final String eventId;
  final String type;
  final Map<String, Object?> payload;
  final DateTime createdAt;
}

/// Reads and writes the outbox table. Callers that change local state call
/// [append] inside their own transaction («outbox في نفس الـ transaction»).
class OutboxStore {
  new(this._db);

  final AppDatabase _db;

  Future<void> append(List<NewEvent> events) async {
    await _db.batch((b) {
      b.insertAll(_db.outboxEvents, [
        for (final e in events)
          OutboxEventsCompanion.insert(
            eventId: e.eventId,
            type: e.type,
            payloadJson: jsonEncode(e.payload),
            schemaVersion: eventSchemaVersion,
            createdAt: e.createdAt,
          ),
      ]);
    });
  }

  /// Oldest pending events first («ترتيب الأحداث»).
  Future<List<OutboxEvent>> pending({int limit = 100}) async {
    final rows =
        await (_db.select(_db.outboxEvents)
              ..where((t) => t.status.equals(OutboxStatus.pending))
              ..orderBy([(t) => OrderingTerm.asc(t.seq)])
              ..limit(limit))
            .get();
    return [
      for (final r in rows)
        OutboxEvent(
          seq: r.seq,
          eventId: r.eventId,
          type: r.type,
          payload: (jsonDecode(r.payloadJson) as Map).cast<String, Object?>(),
          schemaVersion: r.schemaVersion,
          createdAt: r.createdAt,
        ),
    ];
  }

  /// Only events the server acknowledged leave the outbox («ترتيب الأحداث»).
  Future<void> removeAcked(List<String> eventIds) async {
    if (eventIds.isEmpty) return;
    await (_db.delete(
      _db.outboxEvents,
    )..where((t) => t.eventId.isIn(eventIds))).go();
  }

  /// Rejected events move aside so they do not block the queue («dead-letter»).
  Future<void> markDead(String eventId, String reason) async {
    await (_db.update(
      _db.outboxEvents,
    )..where((t) => t.eventId.equals(eventId))).write(
      OutboxEventsCompanion(
        status: const Value(OutboxStatus.dead),
        lastError: Value(reason),
      ),
    );
  }

  Future<void> recordFailedAttempt(List<String> eventIds) async {
    if (eventIds.isEmpty) return;
    await _db.customUpdate(
      'UPDATE outbox_events SET attempts = attempts + 1 '
      'WHERE event_id IN (${List.filled(eventIds.length, '?').join(',')})',
      variables: [for (final id in eventIds) Variable.withString(id)],
      updates: {_db.outboxEvents},
    );
  }

  Future<int> countByStatus(String status) async {
    final count = _db.outboxEvents.seq.count();
    final query = _db.selectOnly(_db.outboxEvents)
      ..addColumns([count])
      ..where(_db.outboxEvents.status.equals(status));
    final row = await query.getSingle();
    final value = row.read(count);
    return value ?? 0;
  }
}

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';

final class SavedRecording {
  const new({
    required this.id,
    required this.sentence,
    required this.path,
    required this.createdAt,
  });
  final int id;
  final String sentence;
  final String path;
  final DateTime createdAt;
}

/// The learner's own recordings («Papo بيحفظ كلماتك وصوتك»): kept on the
/// device, playable,
/// exportable, deletable. Never uploaded unless the learner chooses to.
abstract interface class RecordingsRepository {
  Future<Result<void>> save({
    required String exerciseId,
    required String sentence,
    required String path,
  });
  Future<Result<List<SavedRecording>>> all();
  Future<Result<void>> delete(int id);
}

class LocalRecordingsRepository implements RecordingsRepository {
  new({required this._db, required this._clock, required this._logger});

  final AppDatabase _db;
  final Clock _clock;
  final AppLogger _logger;

  AppFailure _storage(Object e) {
    _logger.error('recordings', {'failure': '${e.runtimeType}'});
    return const StorageFailure();
  }

  @override
  Future<Result<void>> save({
    required String exerciseId,
    required String sentence,
    required String path,
  }) => Result.guard(() async {
    await _db
        .into(_db.recordings)
        .insert(
          RecordingsCompanion.insert(
            exerciseId: exerciseId,
            sentence: sentence,
            path: path,
            createdAt: _clock.now(),
          ),
        );
  }, onError: _storage);

  @override
  Future<Result<List<SavedRecording>>> all() => Result.guard(() async {
    final rows = await (_db.select(
      _db.recordings,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    return [
      for (final r in rows)
        SavedRecording(
          id: r.id,
          sentence: r.sentence,
          path: r.path,
          createdAt: r.createdAt,
        ),
    ];
  }, onError: _storage);

  @override
  Future<Result<void>> delete(int id) => Result.guard(() async {
    final row = await (_db.select(
      _db.recordings,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row != null) {
      final file = File(row.path);
      if (file.existsSync()) file.deleteSync();
    }
    await (_db.delete(_db.recordings)..where((t) => t.id.equals(id))).go();
  }, onError: _storage);
}

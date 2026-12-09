import 'dart:convert';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/content/content_store.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/models/story.dart';

abstract interface class StoriesRepository {
  Future<Result<StorySeries>> series();
  Future<Result<Set<String>>> finished();

  /// Records the finished story and its event in one transaction («outbox في
  /// نفس الـ transaction»).
  Future<Result<void>> finish(
    String storyId, {
    required int firstTry,
    required int questions,
    List<String> wordIds = const [],
  });
}

class LocalStoriesRepository implements StoriesRepository {
  new({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._ids,
    required this._logger,
    required this._learner,
    required this._files,
  });

  final AppDatabase _db;
  final OutboxStore _outbox;
  final Clock _clock;
  final IdGenerator _ids;
  final AppLogger _logger;
  final LearnerStore _learner;
  final ContentFiles _files;
  StorySeries? _cache;

  static const String _doneKey = 'stories.done';

  AppFailure _fail(Object e) {
    _logger.error('stories', {'failure': '${e.runtimeType}'});
    return e is FormatException || e is TypeError
        ? const ContentCorruptFailure()
        : const StorageFailure();
  }

  @override
  Future<Result<StorySeries>> series() async {
    // ADR-0012: stories come with the downloaded curriculum.
    final raw = await _files.readText('packs/stories_a1.json');
    if (raw == null) return const Err(ContentMissingFailure('stories_a1'));
    return await Result.guard(() async {
      return _cache ??= StorySeries.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    }, onError: _fail);
  }

  @override
  Future<Result<Set<String>>> finished() => Result.guard(() async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(_doneKey))).getSingleOrNull();
    if (row == null) return <String>{};
    return {
      for (final id in jsonDecode(row.value) as List<Object?>) id! as String,
    };
  }, onError: _fail);

  @override
  Future<Result<void>> finish(
    String storyId, {
    required int firstTry,
    required int questions,
    List<String> wordIds = const [],
  }) => Result.guard(() async {
    final done = switch (await finished()) {
      Ok(:final value) => value,
      Err() => <String>{},
    };
    await _db.transaction(() async {
      await _learner.introduceWords(wordIds, _clock.now());
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(
              key: _doneKey,
              value: jsonEncode([...done, storyId]),
            ),
          );
      await _outbox.append([
        NewEvent(
          eventId: _ids.newId(),
          type: 'story_completed',
          createdAt: _clock.now(),
          payload: {
            'storyId': storyId,
            'firstTry': firstTry,
            'questions': questions,
            'repeat': done.contains(storyId),
          },
        ),
      ]);
    });
  }, onError: _fail);
}

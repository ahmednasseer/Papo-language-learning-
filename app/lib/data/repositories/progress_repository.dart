import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/domain/engine/challenges.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/engine/streak_preview.dart';
import 'package:papo/domain/models/exercise.dart';

/// What the home screen needs. XP and streak are device estimates until the
/// server confirms them («رقم السيرفر يكسب»); `pendingSync` drives the "لسه
/// بيتأكد" label.
final class ProgressSnapshot {
  const new({
    required this.completedLessonIds,
    required this.xp,
    required this.streakDays,
    required this.gems,
    required this.pendingSync,
    this.todayLessonIds = const [],
    this.daysActive = 0,
    this.today = const DailyActivity(),
    this.lastLessonAt,
  });

  /// When the last lesson was finished, or null before the first one. Home
  /// uses it for the welcome-back «رجعت!» moment.
  final DateTime? lastLessonAt;

  final Set<String> completedLessonIds;

  /// Today's counts for the daily challenges («تحديات بتعلّم»).
  final DailyActivity today;

  /// Lessons finished today (with repeats), for "النهارده X من Y دقايق".
  final List<String> todayLessonIds;

  /// Distinct days with a finished lesson, for the feature schedule («المميزات
  /// بالتدريج»).
  final int daysActive;
  final int xp;
  final int streakDays;

  /// Server-owned and earned only («الجواهر من التعلم أو المتجر»). 0 until the
  /// backend exists.
  final int gems;
  final bool pendingSync;
}

/// The last finished lesson, for the lesson-end screen.
final class LessonResult {
  const new({
    required this.lessonId,
    required this.xp,
    required this.perfect,
    required this.newWords,
    required this.streakDays,
  });
  final String lessonId;
  final int xp;
  final bool perfect;
  final int newWords;
  final int streakDays;
}

abstract interface class ProgressRepository {
  Future<Result<ProgressSnapshot>> snapshot();

  /// Saves the finished lesson and its events in one transaction («outbox في
  /// نفس الـ transaction»).
  /// Never retried automatically («مفيش إعادة تلقائية للكتابة»).
  Future<Result<LessonResult>> recordLessonFinished(LessonSession session);

  Future<Result<LessonResult>> lastResult(String lessonId);

  /// Latest result whose lesson id starts with [prefix] (review sessions).
  Future<Result<LessonResult>> lastResultLike(String prefix);
}

class LocalProgressRepository implements ProgressRepository {
  new({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._ids,
    required this._logger,
    required this._learner,
  });

  final LearnerStore _learner;
  final AppDatabase _db;
  final OutboxStore _outbox;
  final Clock _clock;
  final IdGenerator _ids;
  final AppLogger _logger;

  AppFailure _storage(Object error) {
    _logger.error('storage', {'failure': error.runtimeType.toString()});
    return const StorageFailure();
  }

  @override
  Future<Result<ProgressSnapshot>> snapshot() => Result.guard(() async {
    final rows = await _db.select(_db.lessonCompletions).get();
    final pending = await _outbox.countByStatus(OutboxStatus.pending);
    return ProgressSnapshot(
      completedLessonIds: {for (final r in rows) r.lessonId},
      xp: rows.fold(0, (sum, r) => sum + r.xpPending),
      streakDays: StreakPreview.days(
        rows.map((r) => r.completedAt),
        _clock.now(),
      ),
      gems: 0,
      pendingSync: pending > 0,
      todayLessonIds: [
        for (final r in rows)
          if (_sameDay(r.completedAt, _clock.now())) r.lessonId,
      ],
      today: await _activity(_clock.now()),
      daysActive: {
        for (final r in rows)
          DateTime(r.completedAt.year, r.completedAt.month, r.completedAt.day),
      }.length,
      lastLessonAt: rows.isEmpty
          ? null
          : rows
                .map((r) => r.completedAt)
                .reduce((a, b) => a.isAfter(b) ? a : b),
    );
  }, onError: _storage);

  @override
  Future<Result<LessonResult>> recordLessonFinished(LessonSession session) =>
      Result.guard(() async {
        final now = _clock.now();
        final lesson = session.lesson;
        final xp = XpPreview.forSession(session);
        await _db.transaction(() async {
          await _db
              .into(_db.lessonCompletions)
              .insert(
                LessonCompletionsCompanion.insert(
                  lessonId: lesson.id,
                  completedAt: now,
                  xpPending: xp,
                  perfect: session.isPerfect,
                  newWords: lesson.newWords.length,
                ),
              );
          await _learner.applyLesson(session, now);
          await _addActivity(session, now);
          // Raw facts only; the server computes XP and streak («السيرفر بيحسب
          // XP والسلسلة»).
          await _outbox.append([
            for (final a in session.attempts)
              NewEvent(
                eventId: _ids.newId(),
                type: 'exercise_answered',
                createdAt: now,
                payload: {
                  'lessonId': lesson.id,
                  'exerciseId': a.exerciseId,
                  'correct': a.correct,
                  'attempt': a.attempt,
                  'afterHint': a.afterHint,
                  'answer': a.answerText,
                },
              ),
            NewEvent(
              eventId: _ids.newId(),
              type: 'lesson_completed',
              createdAt: now,
              payload: {
                'lessonId': lesson.id,
                'perfect': session.isPerfect,
                'localDate': _isoDate(now),
              },
            ),
          ]);
        });
        _logger.info('lesson finished', {'lessonId': lesson.id});
        return await _resultFor(lesson.id);
      }, onError: _storage);

  @override
  Future<Result<LessonResult>> lastResult(String lessonId) =>
      Result.guard(() => _resultFor(lessonId), onError: _storage);

  @override
  Future<Result<LessonResult>> lastResultLike(String prefix) =>
      Result.guard(() => _resultFor(prefix, prefix: true), onError: _storage);

  Future<LessonResult> _resultFor(
    String lessonId, {
    bool prefix = false,
  }) async {
    final row =
        await (_db.select(_db.lessonCompletions)
              ..where(
                (t) => prefix
                    ? t.lessonId.like('$lessonId%')
                    : t.lessonId.equals(lessonId),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingle();
    final all = await _db.select(_db.lessonCompletions).get();
    return LessonResult(
      lessonId: row.lessonId,
      xp: row.xpPending,
      perfect: row.perfect,
      newWords: row.newWords,
      streakDays: StreakPreview.days(
        all.map((r) => r.completedAt),
        _clock.now(),
      ),
    );
  }

  static String _activityKey(DateTime d) => 'activity.${_isoDate(d)}';

  Future<DailyActivity> _activity(DateTime day) async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(_activityKey(day)))).getSingleOrNull();
    if (row == null) return const DailyActivity();
    return DailyActivity.fromJson(
      (jsonDecode(row.value) as Map).cast<String, Object?>(),
    );
  }

  Future<void> _addActivity(LessonSession session, DateTime now) async {
    final review = session.lesson.id.startsWith('review-');
    final spoken = session.lesson.exercises.whereType<SpeakExercise>().length;
    final delta = DailyActivity(
      lessons: review ? 0 : 1,
      reviewed: review ? session.attempts.length : 0,
      spoken: spoken,
    );
    final next = (await _activity(now)).add(delta);
    await _db
        .into(_db.keyValues)
        .insertOnConflictUpdate(
          KeyValuesCompanion.insert(
            key: _activityKey(now),
            value: jsonEncode(next.toJson()),
          ),
        );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

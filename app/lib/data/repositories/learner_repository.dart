import 'package:drift/drift.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/domain/engine/fsrs.dart';
import 'package:papo/domain/engine/lesson_session.dart';
import 'package:papo/domain/engine/performance.dart';
import 'package:papo/domain/models/content_pack.dart';
import 'package:papo/domain/models/exercise.dart';

/// Where a word or grammar card stands for the learner.
enum CardStatus { locked, learnedToday, learning, due, mastered }

final class CardProgress {
  const new({
    required this.kcId,
    required this.status,
    required this.recall,
    required this.dueAt,
  });

  final String kcId;
  final CardStatus status;

  /// Predicted recall now (FSRS R), `null` when never studied.
  final double? recall;
  final DateTime? dueAt;
}

final class MistakeEntry {
  const new({
    required this.id,
    required this.itemId,
    required this.lessonId,
    required this.answer,
    required this.correctAnswer,
    required this.reason,
    required this.createdAt,
  });
  final int id;
  final String itemId;
  final String lessonId;
  final String answer;
  final String correctAnswer;
  final String reason;
  final DateTime createdAt;
}

/// The single learner-state store («مخزن حالة المتعلم»). Every feature reads
/// memory and
/// performance from here; nobody computes its own.
abstract interface class LearnerRepository {
  Future<Result<Map<String, CardProgress>>> cards(Iterable<String> kcIds);
  Future<Result<List<MistakeEntry>>> openMistakes();
  Future<Result<void>> resolveMistake(int id);

  /// Count of words whose recall has dropped below the target, for the
  /// practice tab and honest reminders («إشعار فيه قيمة»).
  Future<Result<int>> dueCount();
}

/// Writes learner state. Called inside the lesson transaction so memory,
/// progress and events always agree («outbox في نفس الـ transaction»).
class LearnerStore implements LearnerRepository {
  new({
    required this._db,
    required this._clock,
    required this._logger,
    this._fsrs = const Fsrs(),
    this._elo = const EloModel(),
  });

  final AppDatabase _db;
  final Clock _clock;
  final AppLogger _logger;
  final Fsrs _fsrs;
  final EloModel _elo;

  static const String _thetaKey = 'learner.theta';

  /// Must run inside a transaction opened by the caller.
  Future<void> applyLesson(LessonSession session, DateTime now) async {
    final lesson = session.lesson;
    var theta = await _theta();
    for (final exercise in lesson.exercises) {
      final tries = [
        for (final a in session.attempts)
          if (a.exerciseId == exercise.id) a,
      ];
      if (tries.isEmpty) continue;
      final grade = _gradeFor(tries);
      final ids = exercise.kcIds.isEmpty ? [exercise.id] : exercise.kcIds;
      // «التحديث للوحدة الهدف بس»: the target gets the full update; the rest
      // only exposure.
      final target = ids.first;
      final correctFirst = tries.first.correct;
      final b = await _review(
        kcId: target,
        kind: _kindOf(target),
        grade: grade,
        now: now,
        production:
            exercise.rung == LadderRung.produce && grade != ReviewGrade.again,
        prior: EloModel.priorDifficulty(ids),
      );
      final upd = _elo.update(theta: theta, b: b, correct: correctFirst);
      theta = upd.theta;
      await _setElo(target, upd.b);
      for (final miss in tries.where((t) => !t.correct)) {
        await _db
            .into(_db.mistakes)
            .insert(
              MistakesCompanion.insert(
                itemId: exercise.id,
                lessonId: lesson.id,
                kcId: target,
                answer: miss.answerText,
                correctAnswer: exercise.feedback.answer,
                reason: exercise.feedback.reason,
                createdAt: now,
              ),
            );
      }
    }
    // New words enter memory with how the lesson went overall.
    final wordGrade = session.isPerfect ? ReviewGrade.good : ReviewGrade.hard;
    for (final w in lesson.newWords) {
      await _review(kcId: w, kind: 'word', grade: wordGrade, now: now);
    }
    final card = lesson.grammarCardId;
    if (card != null) {
      await _review(kcId: card, kind: 'grammar', grade: wordGrade, now: now);
    }
    await _db
        .into(_db.keyValues)
        .insertOnConflictUpdate(
          KeyValuesCompanion.insert(key: _thetaKey, value: '$theta'),
        );
  }

  /// New words met outside a lesson (a story). Call inside a transaction.
  Future<void> introduceWords(Iterable<String> wordIds, DateTime now) async {
    for (final id in wordIds) {
      final exists = await (_db.select(
        _db.knowledgeStates,
      )..where((t) => t.kcId.equals(id))).getSingleOrNull();
      if (exists == null) {
        await _review(
          kcId: id,
          kind: 'word',
          grade: ReviewGrade.good,
          now: now,
        );
      }
    }
  }

  /// Applies a review session of generated items (words by id).
  Future<void> applyReview(
    Map<String, List<AttemptRecord>> byWord,
    DateTime now,
  ) async {
    for (final entry in byWord.entries) {
      await _review(
        kcId: entry.key,
        kind: 'word',
        grade: _gradeFor(entry.value),
        now: now,
      );
    }
  }

  /// Word cards start with `w-`, grammar cards with `g-` (content packs).
  static String _kindOf(String kcId) => kcId.startsWith('w-')
      ? 'word'
      : kcId.startsWith('g-')
      ? 'grammar'
      : 'feature';

  static ReviewGrade _gradeFor(List<AttemptRecord> tries) {
    if (tries.first.correct) return ReviewGrade.good;
    if (tries.any((t) => t.correct)) return ReviewGrade.hard;
    return ReviewGrade.again;
  }

  Future<double> _review({
    required String kcId,
    required String kind,
    required ReviewGrade grade,
    required DateTime now,
    bool production = false,
    double prior = 0,
  }) async {
    final row = await (_db.select(
      _db.knowledgeStates,
    )..where((t) => t.kcId.equals(kcId))).getSingleOrNull();
    final MemoryState next;
    if (row == null) {
      next = _fsrs.first(grade, now);
    } else {
      next = _fsrs.review(
        MemoryState(
          difficulty: row.difficulty,
          stability: row.stability,
          lastReview: row.lastReview,
          reps: row.reps,
          lapses: row.lapses,
        ),
        grade,
        now,
      );
    }
    final correct = grade != ReviewGrade.again;
    final days = <String>{
      ...?row?.productionDays.split(',').where((d) => d.isNotEmpty),
      if (production) _isoDate(now),
    };
    await _db
        .into(_db.knowledgeStates)
        .insertOnConflictUpdate(
          KnowledgeStatesCompanion.insert(
            kcId: kcId,
            kind: kind,
            difficulty: next.difficulty,
            stability: next.stability,
            lastReview: next.lastReview,
            reps: next.reps,
            lapses: next.lapses,
            firstLearned: row?.firstLearned ?? now,
            lastCorrect: Value(correct ? now : row?.lastCorrect),
            productionDays: Value(days.join(',')),
            eloDifficulty: Value(row?.eloDifficulty ?? prior),
          ),
        );
    return row?.eloDifficulty ?? prior;
  }

  Future<void> _setElo(String kcId, double b) =>
      (_db.update(_db.knowledgeStates)..where((t) => t.kcId.equals(kcId)))
          .write(KnowledgeStatesCompanion(eloDifficulty: Value(b)));

  Future<double> _theta() async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(_thetaKey))).getSingleOrNull();
    return double.tryParse(row?.value ?? '') ?? 0;
  }

  AppFailure _storage(Object e) {
    _logger.error('learner store', {'failure': '${e.runtimeType}'});
    return const StorageFailure();
  }

  @override
  Future<Result<Map<String, CardProgress>>> cards(Iterable<String> kcIds) =>
      Result.guard(() async {
        final ids = kcIds.toList();
        final rows = await (_db.select(
          _db.knowledgeStates,
        )..where((t) => t.kcId.isIn(ids))).get();
        final now = _clock.now();
        final byId = {for (final r in rows) r.kcId: r};
        return {for (final id in ids) id: _progress(id, byId[id], now)};
      }, onError: _storage);

  CardProgress _progress(String id, KnowledgeState? r, DateTime now) {
    if (r == null) {
      return CardProgress(
        kcId: id,
        status: CardStatus.locked,
        recall: null,
        dueAt: null,
      );
    }
    final state = MemoryState(
      difficulty: r.difficulty,
      stability: r.stability,
      lastReview: r.lastReview,
      reps: r.reps,
      lapses: r.lapses,
    );
    final recall = _fsrs.recallAt(state, now);
    final due = _fsrs.dueAt(state);
    final mastered = Mastery.isMastered(
      fsrs: _fsrs,
      state: state,
      firstLearned: r.firstLearned,
      lastCorrect: r.lastCorrect,
      productionCorrectDays: {
        for (final d in r.productionDays.split(',').where((d) => d.isNotEmpty))
          DateTime.parse(d),
      },
      now: now,
    );
    final today = _isoDate(now) == _isoDate(r.firstLearned);
    final status = mastered
        ? CardStatus.mastered
        : !due.isAfter(now)
        ? CardStatus.due
        : today
        ? CardStatus.learnedToday
        : CardStatus.learning;
    return CardProgress(kcId: id, status: status, recall: recall, dueAt: due);
  }

  @override
  Future<Result<int>> dueCount() => Result.guard(() async {
    final rows = await (_db.select(
      _db.knowledgeStates,
    )..where((t) => t.kind.equals('word'))).get();
    final now = _clock.now();
    return rows.where((r) {
      final s = MemoryState(
        difficulty: r.difficulty,
        stability: r.stability,
        lastReview: r.lastReview,
        reps: r.reps,
        lapses: r.lapses,
      );
      return !_fsrs.dueAt(s).isAfter(now);
    }).length;
  }, onError: _storage);

  @override
  Future<Result<List<MistakeEntry>>> openMistakes() => Result.guard(() async {
    final rows =
        await (_db.select(_db.mistakes)
              ..where((t) => t.resolved.equals(false))
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    return [
      for (final r in rows)
        MistakeEntry(
          id: r.id,
          itemId: r.itemId,
          lessonId: r.lessonId,
          answer: r.answer,
          correctAnswer: r.correctAnswer,
          reason: r.reason,
          createdAt: r.createdAt,
        ),
    ];
  }, onError: _storage);

  @override
  Future<Result<void>> resolveMistake(int id) => Result.guard(() async {
    await (_db.update(_db.mistakes)..where((t) => t.id.equals(id))).write(
      const MistakesCompanion(resolved: Value(true)),
    );
  }, onError: _storage);

  /// Words due now with their recall, for the review builder.
  Future<List<({String id, double recall})>> dueWordIds() async {
    final rows = await (_db.select(
      _db.knowledgeStates,
    )..where((t) => t.kind.equals('word'))).get();
    final now = _clock.now();
    return [
      for (final r in rows)
        if (!_fsrs
            .dueAt(
              MemoryState(
                difficulty: r.difficulty,
                stability: r.stability,
                lastReview: r.lastReview,
                reps: r.reps,
                lapses: r.lapses,
              ),
            )
            .isAfter(now))
          (
            id: r.kcId,
            recall: Fsrs.retrievability(
              now.difference(r.lastReview).inMinutes / 1440,
              r.stability,
            ),
          ),
    ];
  }

  /// Every word the learner has met, with its status, for «قاموسي».
  Future<Result<List<(VocabWord, CardProgress)>>> dictionary(
    List<VocabWord> all,
  ) async {
    final result = await cards(all.map((w) => w.id));
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok(value: final map) => Ok([
        for (final w in all)
          if (map[w.id]!.status != CardStatus.locked) (w, map[w.id]!),
      ]),
    };
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

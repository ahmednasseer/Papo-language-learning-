import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';
import 'package:papo/data/outbox/outbox_syncer.dart';
import 'package:papo/data/repositories/learner_repository.dart';
import 'package:papo/data/repositories/progress_repository.dart';
import 'package:papo/domain/engine/grader.dart';
import 'package:papo/domain/engine/lesson_session.dart';

import '../../testing/fakes.dart';
import '../domain/lesson_session_test.dart' show runAllRight;

/// Pure-Dart tests of the sync queue: order, idempotency, retry,
/// dead-letter («اختبارات طابور المزامنة»), and the one-transaction write
/// («outbox في نفس الـ transaction»).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late OutboxStore store;
  late FakeSyncService server;
  late OutboxSyncer syncer;
  final now = DateTime(2026, 11, 26, 18);

  NewEvent ev(String id) => NewEvent(
    eventId: id,
    type: 'exercise_answered',
    payload: {'n': id},
    createdAt: now,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = OutboxStore(db);
    server = FakeSyncService();
    syncer = OutboxSyncer(
      store: store,
      service: server,
      logger: AppLogger(sink: RecordingLogSink()),
      batchSize: 2,
    );
  });

  tearDown(() => db.close());

  test(
    'pending events come out in seq order with the schema version',
    () async {
      await store.append([ev('c'), ev('a'), ev('b')]);
      final pending = await store.pending();
      expect([for (final e in pending) e.eventId], ['c', 'a', 'b']);
      expect(
        pending.every((e) => e.schemaVersion == eventSchemaVersion),
        isTrue,
      );
      expect(pending.first.payload, {'n': 'c'});
    },
  );

  test('acked events leave the outbox, in order, in batches', () async {
    await store.append([ev('1'), ev('2'), ev('3')]);
    final result = await syncer.run();
    expect(result, isA<Ok<SyncReport>>());
    expect(server.batches, [
      ['1', '2'],
      ['3'],
    ]);
    expect(await store.pending(), isEmpty);
  });

  test('a failed call removes nothing and counts the attempt', () async {
    await store.append([ev('1'), ev('2')]);
    server.failWith = const OfflineFailure();
    final result = await syncer.run();
    expect(result, isA<Err<SyncReport>>());
    expect((await store.pending()).length, 2);
    final rows = await db.select(db.outboxEvents).get();
    expect(rows.every((r) => r.attempts == 1), isTrue);
  });

  test('resending after a lost ack does not store '
      'twice («UUID لكل حدث»)', () async {
    await store.append([ev('1')]);
    // Server stored it, but the device never heard back.
    server.stored.add('1');
    await syncer.run();
    expect(server.stored, {'1'});
    expect(await store.pending(), isEmpty);
  });

  test(
    'a rejected event goes to dead-letter and does not block («dead-letter»)',
    () async {
      await store.append([ev('1'), ev('bad'), ev('3')]);
      server.rejectIds.add('bad');
      final result = await syncer.run();
      final report = (result as Ok<SyncReport>).value;
      expect(report.sent, 2);
      expect(report.dead, 1);
      expect(await store.pending(), isEmpty);
      expect(await store.countByStatus(OutboxStatus.dead), 1);
      expect(server.stored, {'1', '3'});
    },
  );

  group('progress repository', () {
    LessonSession finished() =>
        runAllRight(LessonSession.start(lessonById('a1-u1-l1')));

    LocalProgressRepository repo(IdGenerator ids) {
      final clock = FakeClock(now);
      final logger = AppLogger(sink: RecordingLogSink());
      return LocalProgressRepository(
        db: db,
        outbox: store,
        clock: clock,
        ids: ids,
        logger: logger,
        learner: LearnerStore(db: db, clock: clock, logger: logger),
      );
    }

    test('lesson, memory and events are written together '
        '(«outbox في نفس الـ transaction»)', () async {
      final r = repo(SequentialIds());
      final result = await r.recordLessonFinished(finished());
      final saved = (result as Ok<LessonResult>).value;
      expect(saved.xp, XpPreview.perfectLesson);
      expect(saved.streakDays, 1);
      final events = await store.pending();
      final lesson = lessonById('a1-u1-l1');
      expect(
        events.where((e) => e.type == 'exercise_answered').length,
        lesson.exercises.length,
      );
      expect(events.last.type, 'lesson_completed');
      final snap = (await r.snapshot() as Ok<ProgressSnapshot>).value;
      expect(snap.completedLessonIds, {'a1-u1-l1'});
      expect(snap.pendingSync, isTrue);
      expect(snap.today.lessons, 1);
      expect(snap.today.spoken, 1);
      // «مخزن حالة المتعلم»: the new words entered memory with the lesson.
      final learner = LearnerStore(
        db: db,
        clock: FakeClock(now),
        logger: AppLogger(sink: RecordingLogSink()),
      );
      final cards = (await learner.cards(
        lesson.newWords,
      ) as Ok<Map<String, CardProgress>>).value;
      expect(
        cards.values.every((c) => c.status == CardStatus.learnedToday),
        isTrue,
      );
    });

    test('a wrong answer lands in «أخطائي» with the right answer', () async {
      final r = repo(SequentialIds());
      var s = LessonSession.start(lessonById('a1-u1-l1')).acknowledge();
      s = s
          .submit(const PickedOption('brot'))
          .advance()
          .submit(const PickedOption('brot'))
          .advance();
      s = runAllRight(s);
      await r.recordLessonFinished(s);
      final learner = LearnerStore(
        db: db,
        clock: FakeClock(now),
        logger: AppLogger(sink: RecordingLogSink()),
      );
      final mistakes =
          (await learner.openMistakes() as Ok<List<MistakeEntry>>).value;
      expect(
        mistakes.length,
        2,
        reason: 'two misses; the retry pass was right',
      );
      expect(mistakes.first.correctAnswer, contains('Kaffee'));
    });

    test('if the events cannot be written, nothing is saved', () async {
      final r = repo(RepeatingIds()); // duplicate event ids break the insert
      final result = await r.recordLessonFinished(finished());
      expect(result, isA<Err<LessonResult>>());
      expect((result as Err<LessonResult>).failure, isA<StorageFailure>());
      expect(await db.select(db.lessonCompletions).get(), isEmpty);
      expect(await db.select(db.knowledgeStates).get(), isEmpty);
      expect(await store.pending(), isEmpty);
    });
  });

  test('deleting everything wipes every table («مسح الحساب»)', () async {
    await store.append([ev('x')]);
    await db.wipeLearnerData();
    expect(await store.pending(), isEmpty);
  });
}

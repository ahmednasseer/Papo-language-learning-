import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Status of an outbox event. Stored as text so the meaning survives
/// enum reordering.
abstract final class OutboxStatus {
  static const String pending = 'pending';

  /// Rejected by the server: kept for inspection, never resent («dead-letter»).
  static const String dead = 'dead';
}

/// Append-only log of learning events waiting for the server («outbox في نفس
/// الـ transaction»..05).
///
/// `seq` is the per-device order the server receives them in («ترتيب الأحداث»).
/// Acked events are deleted; nothing else ever deletes a row («الـ migration ما
/// تمسحش أحداث»).
class OutboxEvents extends Table {
  IntColumn get seq => integer().autoIncrement()();

  /// UUID made on the device; the server ignores repeats («UUID لكل حدث»).
  TextColumn get eventId => text().unique()();
  TextColumn get type => text()();
  TextColumn get payloadJson => text()();

  /// Event schema version, so the server can accept old apps («نسخة schema في
  /// كل حدث»).
  IntColumn get schemaVersion => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}

/// Local learning state the home screen reads.
class LessonCompletions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get lessonId => text()();
  DateTimeColumn get completedAt => dateTime()();

  /// Device-side XP, overwritten by the server's number after sync («رقم
  /// السيرفر يكسب»).
  IntColumn get xpPending => integer()();
  BoolColumn get perfect => boolean()();
  IntColumn get newWords => integer()();

  /// Facts for the lesson-end numbers and title («سلسلة احتفال نهاية الدرس»).
  /// Added in schema 3; older rows read 0, so their end screen hides them.
  IntColumn get seconds => integer().withDefault(const Constant(0))();
  IntColumn get graded => integer().withDefault(const Constant(0))();
  IntColumn get firstTry => integer().withDefault(const Constant(0))();
  IntColumn get spoken => integer().withDefault(const Constant(0))();
  IntColumn get fixed => integer().withDefault(const Constant(0))();
}

/// One row per knowledge component: word, grammar card or form feature
/// («مخزن حالة المتعلم», «طبقات وحدة المعرفة»). FSRS memory («نموذج الذاكرة
/// FSRS») and Elo difficulty («فرصة صح السؤال الجاي»)
/// live side by side, read by every feature from this one place.
class KnowledgeStates extends Table {
  TextColumn get kcId => text()();

  /// `word`, `grammar` or `feature`.
  TextColumn get kind => text()();
  RealColumn get difficulty => real()();
  RealColumn get stability => real()();
  DateTimeColumn get lastReview => dateTime()();
  IntColumn get reps => integer()();
  IntColumn get lapses => integer()();
  DateTimeColumn get firstLearned => dateTime()();
  DateTimeColumn get lastCorrect => dateTime().nullable()();

  /// Local dates (yyyy-mm-dd, comma separated) with a correct production
  /// answer, for mastery («إمتى المهارة تبقى متقنة»).
  TextColumn get productionDays => text().withDefault(const Constant(''))();
  RealColumn get eloDifficulty => real().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {kcId};
}

/// Small settings and learner answers (onboarding, reminders, sound...).
class KeyValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Answers the learner got wrong, for «أخطائي». Kept locally because the
/// outbox forgets events once the server has them.
class Mistakes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get itemId => text()();
  TextColumn get lessonId => text()();
  TextColumn get kcId => text()();
  TextColumn get answer => text()();
  TextColumn get correctAnswer => text()();
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();
}

/// The learner's own speaking recordings («Papo بيحفظ كلماتك وصوتك»). Kept on
/// the device only
/// unless the learner exports them.
class Recordings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get exerciseId => text()();
  TextColumn get sentence => text()();
  TextColumn get path => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(
  tables: [
    OutboxEvents,
    LessonCompletions,
    KnowledgeStates,
    KeyValues,
    Mistakes,
    Recordings,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  /// On-device file. drift_flutter opens it on a background isolate, so the
  /// first frame never waits for SQLite («الـ migration برا أول frame»).
  factory onDevice() => AppDatabase(driftDatabase(name: 'papo'));

  /// «مسح الحساب»: the learner asked to delete everything. Removes every row,
  /// queued events included — this is the one place that may («الـ migration ما
  /// تمسحش أحداث»).
  Future<void> wipeLearnerData() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // «الـ migration ما تمسحش أحداث»: migrations only add; outbox rows are
    // never touched.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(knowledgeStates);
        await m.createTable(keyValues);
        await m.createTable(mistakes);
        await m.createTable(recordings);
      }
      if (from < 3) {
        final t = lessonCompletions;
        for (final c in [t.seconds, t.graded, t.firstTry, t.spoken, t.fixed]) {
          await m.addColumn(t, c);
        }
      }
    },
    beforeOpen: (details) async {
      // «transaction واحدة وWAL»: WAL keeps reads fast while a lesson writes.
      await customStatement('PRAGMA journal_mode=WAL');
      await customStatement('PRAGMA foreign_keys=ON');
    },
  );
}

import 'dart:convert';

import 'package:papo/core/app_failure.dart';
import 'package:papo/core/clock.dart';
import 'package:papo/core/logging/app_logger.dart';
import 'package:papo/core/result.dart';
import 'package:papo/data/db/app_database.dart';
import 'package:papo/data/outbox/outbox_store.dart';

enum Skill { hoeren, lesen, schreiben, sprechen }

const List<String> cefrLevels = ['Pre-A1', 'A1', 'A2', 'B1', 'B2'];

/// A practice estimate as a range, never one number («تقدير CEFR بمدى», «تقدير
/// تدريبي»).
final class SkillRange {
  const new({
    required this.skill,
    required this.low,
    required this.high,
    required this.percent,
  });
  factory fromJson(Map<String, Object?> j) => SkillRange(
    skill: Skill.values.byName(j['skill']! as String),
    low: j['low']! as String,
    high: j['high']! as String,
    percent: j['percent'] as int? ?? 0,
  );
  final Skill skill;
  final String low;
  final String high;

  /// Share of points in that part of the check, for the pass line («مؤشر
  /// الجاهزية»).
  final int percent;

  Map<String, Object?> toJson() => {
    'skill': skill.name,
    'low': low,
    'high': high,
    'percent': percent,
  };
}

enum AssessmentKind { placement, mockExam }

final class AssessmentResult {
  const new({
    required this.kind,
    required this.level,
    required this.skills,
    required this.takenAt,
  });
  final AssessmentKind kind;
  final String level;
  final List<SkillRange> skills;
  final DateTime takenAt;
}

abstract interface class AssessmentRepository {
  Future<Result<AssessmentResult?>> latest();
  Future<Result<void>> save(AssessmentResult result);
}

class LocalAssessmentRepository implements AssessmentRepository {
  new({
    required this._db,
    required this._outbox,
    required this._clock,
    required this._ids,
    required this._logger,
  });

  final AppDatabase _db;
  final OutboxStore _outbox;
  final Clock _clock;
  final IdGenerator _ids;
  final AppLogger _logger;

  static const String _key = 'assessment.latest';

  AppFailure _storage(Object e) {
    _logger.error('assessment', {'failure': '${e.runtimeType}'});
    return const StorageFailure();
  }

  @override
  Future<Result<AssessmentResult?>> latest() => Result.guard(() async {
    final row = await (_db.select(
      _db.keyValues,
    )..where((t) => t.key.equals(_key))).getSingleOrNull();
    if (row == null) return null;
    final j = (jsonDecode(row.value) as Map).cast<String, Object?>();
    return AssessmentResult(
      kind: AssessmentKind.values.byName(j['kind']! as String),
      level: j['level']! as String,
      takenAt: DateTime.parse(j['takenAt']! as String),
      skills: [
        for (final s in j['skills']! as List<Object?>)
          SkillRange.fromJson((s! as Map).cast<String, Object?>()),
      ],
    );
  }, onError: _storage);

  @override
  Future<Result<void>> save(AssessmentResult r) => Result.guard(() async {
    final json = {
      'kind': r.kind.name,
      'level': r.level,
      'takenAt': r.takenAt.toIso8601String(),
      'skills': [for (final s in r.skills) s.toJson()],
    };
    await _db.transaction(() async {
      await _db
          .into(_db.keyValues)
          .insertOnConflictUpdate(
            KeyValuesCompanion.insert(key: _key, value: jsonEncode(json)),
          );
      await _outbox.append([
        NewEvent(
          eventId: _ids.newId(),
          type: 'assessment_finished',
          createdAt: _clock.now(),
          payload: json,
        ),
      ]);
    });
  }, onError: _storage);
}

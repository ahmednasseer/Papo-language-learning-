// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OutboxEventsTable extends OutboxEvents
    with TableInfo<$OutboxEventsTable, OutboxEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    eventId,
    type,
    payloadJson,
    schemaVersion,
    createdAt,
    status,
    attempts,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxEvent(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $OutboxEventsTable createAlias(String alias) {
    return $OutboxEventsTable(attachedDatabase, alias);
  }
}

class OutboxEvent extends DataClass implements Insertable<OutboxEvent> {
  final int seq;

  /// UUID made on the device; the server ignores repeats («UUID لكل حدث»).
  final String eventId;
  final String type;
  final String payloadJson;

  /// Event schema version, so the server can accept old apps («نسخة schema في
  /// كل حدث»).
  final int schemaVersion;
  final DateTime createdAt;
  final String status;
  final int attempts;
  final String? lastError;
  const OutboxEvent({
    required this.seq,
    required this.eventId,
    required this.type,
    required this.payloadJson,
    required this.schemaVersion,
    required this.createdAt,
    required this.status,
    required this.attempts,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['event_id'] = Variable<String>(eventId);
    map['type'] = Variable<String>(type);
    map['payload_json'] = Variable<String>(payloadJson);
    map['schema_version'] = Variable<int>(schemaVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  OutboxEventsCompanion toCompanion(bool nullToAbsent) {
    return OutboxEventsCompanion(
      seq: Value(seq),
      eventId: Value(eventId),
      type: Value(type),
      payloadJson: Value(payloadJson),
      schemaVersion: Value(schemaVersion),
      createdAt: Value(createdAt),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory OutboxEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxEvent(
      seq: serializer.fromJson<int>(json['seq']),
      eventId: serializer.fromJson<String>(json['eventId']),
      type: serializer.fromJson<String>(json['type']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'eventId': serializer.toJson<String>(eventId),
      'type': serializer.toJson<String>(type),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  OutboxEvent copyWith({
    int? seq,
    String? eventId,
    String? type,
    String? payloadJson,
    int? schemaVersion,
    DateTime? createdAt,
    String? status,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
  }) => OutboxEvent(
    seq: seq ?? this.seq,
    eventId: eventId ?? this.eventId,
    type: type ?? this.type,
    payloadJson: payloadJson ?? this.payloadJson,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  OutboxEvent copyWithCompanion(OutboxEventsCompanion data) {
    return OutboxEvent(
      seq: data.seq.present ? data.seq.value : this.seq,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      type: data.type.present ? data.type.value : this.type,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEvent(')
          ..write('seq: $seq, ')
          ..write('eventId: $eventId, ')
          ..write('type: $type, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    eventId,
    type,
    payloadJson,
    schemaVersion,
    createdAt,
    status,
    attempts,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxEvent &&
          other.seq == this.seq &&
          other.eventId == this.eventId &&
          other.type == this.type &&
          other.payloadJson == this.payloadJson &&
          other.schemaVersion == this.schemaVersion &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError);
}

class OutboxEventsCompanion extends UpdateCompanion<OutboxEvent> {
  final Value<int> seq;
  final Value<String> eventId;
  final Value<String> type;
  final Value<String> payloadJson;
  final Value<int> schemaVersion;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  const OutboxEventsCompanion({
    this.seq = const Value.absent(),
    this.eventId = const Value.absent(),
    this.type = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  OutboxEventsCompanion.insert({
    this.seq = const Value.absent(),
    required String eventId,
    required String type,
    required String payloadJson,
    required int schemaVersion,
    required DateTime createdAt,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : eventId = Value(eventId),
       type = Value(type),
       payloadJson = Value(payloadJson),
       schemaVersion = Value(schemaVersion),
       createdAt = Value(createdAt);
  static Insertable<OutboxEvent> custom({
    Expression<int>? seq,
    Expression<String>? eventId,
    Expression<String>? type,
    Expression<String>? payloadJson,
    Expression<int>? schemaVersion,
    Expression<DateTime>? createdAt,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (eventId != null) 'event_id': eventId,
      if (type != null) 'type': type,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
    });
  }

  OutboxEventsCompanion copyWith({
    Value<int>? seq,
    Value<String>? eventId,
    Value<String>? type,
    Value<String>? payloadJson,
    Value<int>? schemaVersion,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<int>? attempts,
    Value<String?>? lastError,
  }) {
    return OutboxEventsCompanion(
      seq: seq ?? this.seq,
      eventId: eventId ?? this.eventId,
      type: type ?? this.type,
      payloadJson: payloadJson ?? this.payloadJson,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEventsCompanion(')
          ..write('seq: $seq, ')
          ..write('eventId: $eventId, ')
          ..write('type: $type, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $LessonCompletionsTable extends LessonCompletions
    with TableInfo<$LessonCompletionsTable, LessonCompletion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonCompletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpPendingMeta = const VerificationMeta(
    'xpPending',
  );
  @override
  late final GeneratedColumn<int> xpPending = GeneratedColumn<int>(
    'xp_pending',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfectMeta = const VerificationMeta(
    'perfect',
  );
  @override
  late final GeneratedColumn<bool> perfect = GeneratedColumn<bool>(
    'perfect',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("perfect" IN (0, 1))',
    ),
  );
  static const VerificationMeta _newWordsMeta = const VerificationMeta(
    'newWords',
  );
  @override
  late final GeneratedColumn<int> newWords = GeneratedColumn<int>(
    'new_words',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _gradedMeta = const VerificationMeta('graded');
  @override
  late final GeneratedColumn<int> graded = GeneratedColumn<int>(
    'graded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstTryMeta = const VerificationMeta(
    'firstTry',
  );
  @override
  late final GeneratedColumn<int> firstTry = GeneratedColumn<int>(
    'first_try',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _spokenMeta = const VerificationMeta('spoken');
  @override
  late final GeneratedColumn<int> spoken = GeneratedColumn<int>(
    'spoken',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fixedMeta = const VerificationMeta('fixed');
  @override
  late final GeneratedColumn<int> fixed = GeneratedColumn<int>(
    'fixed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    completedAt,
    xpPending,
    perfect,
    newWords,
    seconds,
    graded,
    firstTry,
    spoken,
    fixed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_completions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonCompletion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('xp_pending')) {
      context.handle(
        _xpPendingMeta,
        xpPending.isAcceptableOrUnknown(data['xp_pending']!, _xpPendingMeta),
      );
    } else if (isInserting) {
      context.missing(_xpPendingMeta);
    }
    if (data.containsKey('perfect')) {
      context.handle(
        _perfectMeta,
        perfect.isAcceptableOrUnknown(data['perfect']!, _perfectMeta),
      );
    } else if (isInserting) {
      context.missing(_perfectMeta);
    }
    if (data.containsKey('new_words')) {
      context.handle(
        _newWordsMeta,
        newWords.isAcceptableOrUnknown(data['new_words']!, _newWordsMeta),
      );
    } else if (isInserting) {
      context.missing(_newWordsMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    }
    if (data.containsKey('graded')) {
      context.handle(
        _gradedMeta,
        graded.isAcceptableOrUnknown(data['graded']!, _gradedMeta),
      );
    }
    if (data.containsKey('first_try')) {
      context.handle(
        _firstTryMeta,
        firstTry.isAcceptableOrUnknown(data['first_try']!, _firstTryMeta),
      );
    }
    if (data.containsKey('spoken')) {
      context.handle(
        _spokenMeta,
        spoken.isAcceptableOrUnknown(data['spoken']!, _spokenMeta),
      );
    }
    if (data.containsKey('fixed')) {
      context.handle(
        _fixedMeta,
        fixed.isAcceptableOrUnknown(data['fixed']!, _fixedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonCompletion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonCompletion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      xpPending: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp_pending'],
      )!,
      perfect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}perfect'],
      )!,
      newWords: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_words'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      graded: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}graded'],
      )!,
      firstTry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_try'],
      )!,
      spoken: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}spoken'],
      )!,
      fixed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fixed'],
      )!,
    );
  }

  @override
  $LessonCompletionsTable createAlias(String alias) {
    return $LessonCompletionsTable(attachedDatabase, alias);
  }
}

class LessonCompletion extends DataClass
    implements Insertable<LessonCompletion> {
  final int id;
  final String lessonId;
  final DateTime completedAt;

  /// Device-side XP, overwritten by the server's number after sync («رقم
  /// السيرفر يكسب»).
  final int xpPending;
  final bool perfect;
  final int newWords;

  /// Facts for the lesson-end numbers and title («سلسلة احتفال نهاية الدرس»).
  /// Added in schema 3; older rows read 0, so their end screen hides them.
  final int seconds;
  final int graded;
  final int firstTry;
  final int spoken;
  final int fixed;
  const LessonCompletion({
    required this.id,
    required this.lessonId,
    required this.completedAt,
    required this.xpPending,
    required this.perfect,
    required this.newWords,
    required this.seconds,
    required this.graded,
    required this.firstTry,
    required this.spoken,
    required this.fixed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_id'] = Variable<String>(lessonId);
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['xp_pending'] = Variable<int>(xpPending);
    map['perfect'] = Variable<bool>(perfect);
    map['new_words'] = Variable<int>(newWords);
    map['seconds'] = Variable<int>(seconds);
    map['graded'] = Variable<int>(graded);
    map['first_try'] = Variable<int>(firstTry);
    map['spoken'] = Variable<int>(spoken);
    map['fixed'] = Variable<int>(fixed);
    return map;
  }

  LessonCompletionsCompanion toCompanion(bool nullToAbsent) {
    return LessonCompletionsCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      completedAt: Value(completedAt),
      xpPending: Value(xpPending),
      perfect: Value(perfect),
      newWords: Value(newWords),
      seconds: Value(seconds),
      graded: Value(graded),
      firstTry: Value(firstTry),
      spoken: Value(spoken),
      fixed: Value(fixed),
    );
  }

  factory LessonCompletion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonCompletion(
      id: serializer.fromJson<int>(json['id']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      xpPending: serializer.fromJson<int>(json['xpPending']),
      perfect: serializer.fromJson<bool>(json['perfect']),
      newWords: serializer.fromJson<int>(json['newWords']),
      seconds: serializer.fromJson<int>(json['seconds']),
      graded: serializer.fromJson<int>(json['graded']),
      firstTry: serializer.fromJson<int>(json['firstTry']),
      spoken: serializer.fromJson<int>(json['spoken']),
      fixed: serializer.fromJson<int>(json['fixed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonId': serializer.toJson<String>(lessonId),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'xpPending': serializer.toJson<int>(xpPending),
      'perfect': serializer.toJson<bool>(perfect),
      'newWords': serializer.toJson<int>(newWords),
      'seconds': serializer.toJson<int>(seconds),
      'graded': serializer.toJson<int>(graded),
      'firstTry': serializer.toJson<int>(firstTry),
      'spoken': serializer.toJson<int>(spoken),
      'fixed': serializer.toJson<int>(fixed),
    };
  }

  LessonCompletion copyWith({
    int? id,
    String? lessonId,
    DateTime? completedAt,
    int? xpPending,
    bool? perfect,
    int? newWords,
    int? seconds,
    int? graded,
    int? firstTry,
    int? spoken,
    int? fixed,
  }) => LessonCompletion(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    completedAt: completedAt ?? this.completedAt,
    xpPending: xpPending ?? this.xpPending,
    perfect: perfect ?? this.perfect,
    newWords: newWords ?? this.newWords,
    seconds: seconds ?? this.seconds,
    graded: graded ?? this.graded,
    firstTry: firstTry ?? this.firstTry,
    spoken: spoken ?? this.spoken,
    fixed: fixed ?? this.fixed,
  );
  LessonCompletion copyWithCompanion(LessonCompletionsCompanion data) {
    return LessonCompletion(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      xpPending: data.xpPending.present ? data.xpPending.value : this.xpPending,
      perfect: data.perfect.present ? data.perfect.value : this.perfect,
      newWords: data.newWords.present ? data.newWords.value : this.newWords,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      graded: data.graded.present ? data.graded.value : this.graded,
      firstTry: data.firstTry.present ? data.firstTry.value : this.firstTry,
      spoken: data.spoken.present ? data.spoken.value : this.spoken,
      fixed: data.fixed.present ? data.fixed.value : this.fixed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonCompletion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('completedAt: $completedAt, ')
          ..write('xpPending: $xpPending, ')
          ..write('perfect: $perfect, ')
          ..write('newWords: $newWords, ')
          ..write('seconds: $seconds, ')
          ..write('graded: $graded, ')
          ..write('firstTry: $firstTry, ')
          ..write('spoken: $spoken, ')
          ..write('fixed: $fixed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    completedAt,
    xpPending,
    perfect,
    newWords,
    seconds,
    graded,
    firstTry,
    spoken,
    fixed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonCompletion &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.completedAt == this.completedAt &&
          other.xpPending == this.xpPending &&
          other.perfect == this.perfect &&
          other.newWords == this.newWords &&
          other.seconds == this.seconds &&
          other.graded == this.graded &&
          other.firstTry == this.firstTry &&
          other.spoken == this.spoken &&
          other.fixed == this.fixed);
}

class LessonCompletionsCompanion extends UpdateCompanion<LessonCompletion> {
  final Value<int> id;
  final Value<String> lessonId;
  final Value<DateTime> completedAt;
  final Value<int> xpPending;
  final Value<bool> perfect;
  final Value<int> newWords;
  final Value<int> seconds;
  final Value<int> graded;
  final Value<int> firstTry;
  final Value<int> spoken;
  final Value<int> fixed;
  const LessonCompletionsCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.xpPending = const Value.absent(),
    this.perfect = const Value.absent(),
    this.newWords = const Value.absent(),
    this.seconds = const Value.absent(),
    this.graded = const Value.absent(),
    this.firstTry = const Value.absent(),
    this.spoken = const Value.absent(),
    this.fixed = const Value.absent(),
  });
  LessonCompletionsCompanion.insert({
    this.id = const Value.absent(),
    required String lessonId,
    required DateTime completedAt,
    required int xpPending,
    required bool perfect,
    required int newWords,
    this.seconds = const Value.absent(),
    this.graded = const Value.absent(),
    this.firstTry = const Value.absent(),
    this.spoken = const Value.absent(),
    this.fixed = const Value.absent(),
  }) : lessonId = Value(lessonId),
       completedAt = Value(completedAt),
       xpPending = Value(xpPending),
       perfect = Value(perfect),
       newWords = Value(newWords);
  static Insertable<LessonCompletion> custom({
    Expression<int>? id,
    Expression<String>? lessonId,
    Expression<DateTime>? completedAt,
    Expression<int>? xpPending,
    Expression<bool>? perfect,
    Expression<int>? newWords,
    Expression<int>? seconds,
    Expression<int>? graded,
    Expression<int>? firstTry,
    Expression<int>? spoken,
    Expression<int>? fixed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (completedAt != null) 'completed_at': completedAt,
      if (xpPending != null) 'xp_pending': xpPending,
      if (perfect != null) 'perfect': perfect,
      if (newWords != null) 'new_words': newWords,
      if (seconds != null) 'seconds': seconds,
      if (graded != null) 'graded': graded,
      if (firstTry != null) 'first_try': firstTry,
      if (spoken != null) 'spoken': spoken,
      if (fixed != null) 'fixed': fixed,
    });
  }

  LessonCompletionsCompanion copyWith({
    Value<int>? id,
    Value<String>? lessonId,
    Value<DateTime>? completedAt,
    Value<int>? xpPending,
    Value<bool>? perfect,
    Value<int>? newWords,
    Value<int>? seconds,
    Value<int>? graded,
    Value<int>? firstTry,
    Value<int>? spoken,
    Value<int>? fixed,
  }) {
    return LessonCompletionsCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      completedAt: completedAt ?? this.completedAt,
      xpPending: xpPending ?? this.xpPending,
      perfect: perfect ?? this.perfect,
      newWords: newWords ?? this.newWords,
      seconds: seconds ?? this.seconds,
      graded: graded ?? this.graded,
      firstTry: firstTry ?? this.firstTry,
      spoken: spoken ?? this.spoken,
      fixed: fixed ?? this.fixed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (xpPending.present) {
      map['xp_pending'] = Variable<int>(xpPending.value);
    }
    if (perfect.present) {
      map['perfect'] = Variable<bool>(perfect.value);
    }
    if (newWords.present) {
      map['new_words'] = Variable<int>(newWords.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (graded.present) {
      map['graded'] = Variable<int>(graded.value);
    }
    if (firstTry.present) {
      map['first_try'] = Variable<int>(firstTry.value);
    }
    if (spoken.present) {
      map['spoken'] = Variable<int>(spoken.value);
    }
    if (fixed.present) {
      map['fixed'] = Variable<int>(fixed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonCompletionsCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('completedAt: $completedAt, ')
          ..write('xpPending: $xpPending, ')
          ..write('perfect: $perfect, ')
          ..write('newWords: $newWords, ')
          ..write('seconds: $seconds, ')
          ..write('graded: $graded, ')
          ..write('firstTry: $firstTry, ')
          ..write('spoken: $spoken, ')
          ..write('fixed: $fixed')
          ..write(')'))
        .toString();
  }
}

class $KnowledgeStatesTable extends KnowledgeStates
    with TableInfo<$KnowledgeStatesTable, KnowledgeState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnowledgeStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kcIdMeta = const VerificationMeta('kcId');
  @override
  late final GeneratedColumn<String> kcId = GeneratedColumn<String>(
    'kc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewMeta = const VerificationMeta(
    'lastReview',
  );
  @override
  late final GeneratedColumn<DateTime> lastReview = GeneratedColumn<DateTime>(
    'last_review',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstLearnedMeta = const VerificationMeta(
    'firstLearned',
  );
  @override
  late final GeneratedColumn<DateTime> firstLearned = GeneratedColumn<DateTime>(
    'first_learned',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastCorrectMeta = const VerificationMeta(
    'lastCorrect',
  );
  @override
  late final GeneratedColumn<DateTime> lastCorrect = GeneratedColumn<DateTime>(
    'last_correct',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productionDaysMeta = const VerificationMeta(
    'productionDays',
  );
  @override
  late final GeneratedColumn<String> productionDays = GeneratedColumn<String>(
    'production_days',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _eloDifficultyMeta = const VerificationMeta(
    'eloDifficulty',
  );
  @override
  late final GeneratedColumn<double> eloDifficulty = GeneratedColumn<double>(
    'elo_difficulty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    kcId,
    kind,
    difficulty,
    stability,
    lastReview,
    reps,
    lapses,
    firstLearned,
    lastCorrect,
    productionDays,
    eloDifficulty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'knowledge_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnowledgeState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kc_id')) {
      context.handle(
        _kcIdMeta,
        kcId.isAcceptableOrUnknown(data['kc_id']!, _kcIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kcIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    } else if (isInserting) {
      context.missing(_stabilityMeta);
    }
    if (data.containsKey('last_review')) {
      context.handle(
        _lastReviewMeta,
        lastReview.isAcceptableOrUnknown(data['last_review']!, _lastReviewMeta),
      );
    } else if (isInserting) {
      context.missing(_lastReviewMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    if (data.containsKey('first_learned')) {
      context.handle(
        _firstLearnedMeta,
        firstLearned.isAcceptableOrUnknown(
          data['first_learned']!,
          _firstLearnedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstLearnedMeta);
    }
    if (data.containsKey('last_correct')) {
      context.handle(
        _lastCorrectMeta,
        lastCorrect.isAcceptableOrUnknown(
          data['last_correct']!,
          _lastCorrectMeta,
        ),
      );
    }
    if (data.containsKey('production_days')) {
      context.handle(
        _productionDaysMeta,
        productionDays.isAcceptableOrUnknown(
          data['production_days']!,
          _productionDaysMeta,
        ),
      );
    }
    if (data.containsKey('elo_difficulty')) {
      context.handle(
        _eloDifficultyMeta,
        eloDifficulty.isAcceptableOrUnknown(
          data['elo_difficulty']!,
          _eloDifficultyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kcId};
  @override
  KnowledgeState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnowledgeState(
      kcId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kc_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      )!,
      lastReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_review'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      firstLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_learned'],
      )!,
      lastCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_correct'],
      ),
      productionDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}production_days'],
      )!,
      eloDifficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elo_difficulty'],
      )!,
    );
  }

  @override
  $KnowledgeStatesTable createAlias(String alias) {
    return $KnowledgeStatesTable(attachedDatabase, alias);
  }
}

class KnowledgeState extends DataClass implements Insertable<KnowledgeState> {
  final String kcId;

  /// `word`, `grammar` or `feature`.
  final String kind;
  final double difficulty;
  final double stability;
  final DateTime lastReview;
  final int reps;
  final int lapses;
  final DateTime firstLearned;
  final DateTime? lastCorrect;

  /// Local dates (yyyy-mm-dd, comma separated) with a correct production
  /// answer, for mastery («إمتى المهارة تبقى متقنة»).
  final String productionDays;
  final double eloDifficulty;
  const KnowledgeState({
    required this.kcId,
    required this.kind,
    required this.difficulty,
    required this.stability,
    required this.lastReview,
    required this.reps,
    required this.lapses,
    required this.firstLearned,
    this.lastCorrect,
    required this.productionDays,
    required this.eloDifficulty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kc_id'] = Variable<String>(kcId);
    map['kind'] = Variable<String>(kind);
    map['difficulty'] = Variable<double>(difficulty);
    map['stability'] = Variable<double>(stability);
    map['last_review'] = Variable<DateTime>(lastReview);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['first_learned'] = Variable<DateTime>(firstLearned);
    if (!nullToAbsent || lastCorrect != null) {
      map['last_correct'] = Variable<DateTime>(lastCorrect);
    }
    map['production_days'] = Variable<String>(productionDays);
    map['elo_difficulty'] = Variable<double>(eloDifficulty);
    return map;
  }

  KnowledgeStatesCompanion toCompanion(bool nullToAbsent) {
    return KnowledgeStatesCompanion(
      kcId: Value(kcId),
      kind: Value(kind),
      difficulty: Value(difficulty),
      stability: Value(stability),
      lastReview: Value(lastReview),
      reps: Value(reps),
      lapses: Value(lapses),
      firstLearned: Value(firstLearned),
      lastCorrect: lastCorrect == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCorrect),
      productionDays: Value(productionDays),
      eloDifficulty: Value(eloDifficulty),
    );
  }

  factory KnowledgeState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnowledgeState(
      kcId: serializer.fromJson<String>(json['kcId']),
      kind: serializer.fromJson<String>(json['kind']),
      difficulty: serializer.fromJson<double>(json['difficulty']),
      stability: serializer.fromJson<double>(json['stability']),
      lastReview: serializer.fromJson<DateTime>(json['lastReview']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      firstLearned: serializer.fromJson<DateTime>(json['firstLearned']),
      lastCorrect: serializer.fromJson<DateTime?>(json['lastCorrect']),
      productionDays: serializer.fromJson<String>(json['productionDays']),
      eloDifficulty: serializer.fromJson<double>(json['eloDifficulty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kcId': serializer.toJson<String>(kcId),
      'kind': serializer.toJson<String>(kind),
      'difficulty': serializer.toJson<double>(difficulty),
      'stability': serializer.toJson<double>(stability),
      'lastReview': serializer.toJson<DateTime>(lastReview),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'firstLearned': serializer.toJson<DateTime>(firstLearned),
      'lastCorrect': serializer.toJson<DateTime?>(lastCorrect),
      'productionDays': serializer.toJson<String>(productionDays),
      'eloDifficulty': serializer.toJson<double>(eloDifficulty),
    };
  }

  KnowledgeState copyWith({
    String? kcId,
    String? kind,
    double? difficulty,
    double? stability,
    DateTime? lastReview,
    int? reps,
    int? lapses,
    DateTime? firstLearned,
    Value<DateTime?> lastCorrect = const Value.absent(),
    String? productionDays,
    double? eloDifficulty,
  }) => KnowledgeState(
    kcId: kcId ?? this.kcId,
    kind: kind ?? this.kind,
    difficulty: difficulty ?? this.difficulty,
    stability: stability ?? this.stability,
    lastReview: lastReview ?? this.lastReview,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    firstLearned: firstLearned ?? this.firstLearned,
    lastCorrect: lastCorrect.present ? lastCorrect.value : this.lastCorrect,
    productionDays: productionDays ?? this.productionDays,
    eloDifficulty: eloDifficulty ?? this.eloDifficulty,
  );
  KnowledgeState copyWithCompanion(KnowledgeStatesCompanion data) {
    return KnowledgeState(
      kcId: data.kcId.present ? data.kcId.value : this.kcId,
      kind: data.kind.present ? data.kind.value : this.kind,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      stability: data.stability.present ? data.stability.value : this.stability,
      lastReview: data.lastReview.present
          ? data.lastReview.value
          : this.lastReview,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      firstLearned: data.firstLearned.present
          ? data.firstLearned.value
          : this.firstLearned,
      lastCorrect: data.lastCorrect.present
          ? data.lastCorrect.value
          : this.lastCorrect,
      productionDays: data.productionDays.present
          ? data.productionDays.value
          : this.productionDays,
      eloDifficulty: data.eloDifficulty.present
          ? data.eloDifficulty.value
          : this.eloDifficulty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgeState(')
          ..write('kcId: $kcId, ')
          ..write('kind: $kind, ')
          ..write('difficulty: $difficulty, ')
          ..write('stability: $stability, ')
          ..write('lastReview: $lastReview, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('firstLearned: $firstLearned, ')
          ..write('lastCorrect: $lastCorrect, ')
          ..write('productionDays: $productionDays, ')
          ..write('eloDifficulty: $eloDifficulty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kcId,
    kind,
    difficulty,
    stability,
    lastReview,
    reps,
    lapses,
    firstLearned,
    lastCorrect,
    productionDays,
    eloDifficulty,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnowledgeState &&
          other.kcId == this.kcId &&
          other.kind == this.kind &&
          other.difficulty == this.difficulty &&
          other.stability == this.stability &&
          other.lastReview == this.lastReview &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.firstLearned == this.firstLearned &&
          other.lastCorrect == this.lastCorrect &&
          other.productionDays == this.productionDays &&
          other.eloDifficulty == this.eloDifficulty);
}

class KnowledgeStatesCompanion extends UpdateCompanion<KnowledgeState> {
  final Value<String> kcId;
  final Value<String> kind;
  final Value<double> difficulty;
  final Value<double> stability;
  final Value<DateTime> lastReview;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<DateTime> firstLearned;
  final Value<DateTime?> lastCorrect;
  final Value<String> productionDays;
  final Value<double> eloDifficulty;
  final Value<int> rowid;
  const KnowledgeStatesCompanion({
    this.kcId = const Value.absent(),
    this.kind = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.stability = const Value.absent(),
    this.lastReview = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.firstLearned = const Value.absent(),
    this.lastCorrect = const Value.absent(),
    this.productionDays = const Value.absent(),
    this.eloDifficulty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnowledgeStatesCompanion.insert({
    required String kcId,
    required String kind,
    required double difficulty,
    required double stability,
    required DateTime lastReview,
    required int reps,
    required int lapses,
    required DateTime firstLearned,
    this.lastCorrect = const Value.absent(),
    this.productionDays = const Value.absent(),
    this.eloDifficulty = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kcId = Value(kcId),
       kind = Value(kind),
       difficulty = Value(difficulty),
       stability = Value(stability),
       lastReview = Value(lastReview),
       reps = Value(reps),
       lapses = Value(lapses),
       firstLearned = Value(firstLearned);
  static Insertable<KnowledgeState> custom({
    Expression<String>? kcId,
    Expression<String>? kind,
    Expression<double>? difficulty,
    Expression<double>? stability,
    Expression<DateTime>? lastReview,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<DateTime>? firstLearned,
    Expression<DateTime>? lastCorrect,
    Expression<String>? productionDays,
    Expression<double>? eloDifficulty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kcId != null) 'kc_id': kcId,
      if (kind != null) 'kind': kind,
      if (difficulty != null) 'difficulty': difficulty,
      if (stability != null) 'stability': stability,
      if (lastReview != null) 'last_review': lastReview,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (firstLearned != null) 'first_learned': firstLearned,
      if (lastCorrect != null) 'last_correct': lastCorrect,
      if (productionDays != null) 'production_days': productionDays,
      if (eloDifficulty != null) 'elo_difficulty': eloDifficulty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnowledgeStatesCompanion copyWith({
    Value<String>? kcId,
    Value<String>? kind,
    Value<double>? difficulty,
    Value<double>? stability,
    Value<DateTime>? lastReview,
    Value<int>? reps,
    Value<int>? lapses,
    Value<DateTime>? firstLearned,
    Value<DateTime?>? lastCorrect,
    Value<String>? productionDays,
    Value<double>? eloDifficulty,
    Value<int>? rowid,
  }) {
    return KnowledgeStatesCompanion(
      kcId: kcId ?? this.kcId,
      kind: kind ?? this.kind,
      difficulty: difficulty ?? this.difficulty,
      stability: stability ?? this.stability,
      lastReview: lastReview ?? this.lastReview,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      firstLearned: firstLearned ?? this.firstLearned,
      lastCorrect: lastCorrect ?? this.lastCorrect,
      productionDays: productionDays ?? this.productionDays,
      eloDifficulty: eloDifficulty ?? this.eloDifficulty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kcId.present) {
      map['kc_id'] = Variable<String>(kcId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (lastReview.present) {
      map['last_review'] = Variable<DateTime>(lastReview.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (firstLearned.present) {
      map['first_learned'] = Variable<DateTime>(firstLearned.value);
    }
    if (lastCorrect.present) {
      map['last_correct'] = Variable<DateTime>(lastCorrect.value);
    }
    if (productionDays.present) {
      map['production_days'] = Variable<String>(productionDays.value);
    }
    if (eloDifficulty.present) {
      map['elo_difficulty'] = Variable<double>(eloDifficulty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnowledgeStatesCompanion(')
          ..write('kcId: $kcId, ')
          ..write('kind: $kind, ')
          ..write('difficulty: $difficulty, ')
          ..write('stability: $stability, ')
          ..write('lastReview: $lastReview, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('firstLearned: $firstLearned, ')
          ..write('lastCorrect: $lastCorrect, ')
          ..write('productionDays: $productionDays, ')
          ..write('eloDifficulty: $eloDifficulty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeyValuesTable extends KeyValues
    with TableInfo<$KeyValuesTable, KeyValue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyValuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_values';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyValue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KeyValue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyValue(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $KeyValuesTable createAlias(String alias) {
    return $KeyValuesTable(attachedDatabase, alias);
  }
}

class KeyValue extends DataClass implements Insertable<KeyValue> {
  final String key;
  final String value;
  const KeyValue({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KeyValuesCompanion toCompanion(bool nullToAbsent) {
    return KeyValuesCompanion(key: Value(key), value: Value(value));
  }

  factory KeyValue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyValue(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  KeyValue copyWith({String? key, String? value}) =>
      KeyValue(key: key ?? this.key, value: value ?? this.value);
  KeyValue copyWithCompanion(KeyValuesCompanion data) {
    return KeyValue(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyValue(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyValue && other.key == this.key && other.value == this.value);
}

class KeyValuesCompanion extends UpdateCompanion<KeyValue> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KeyValuesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeyValuesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<KeyValue> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeyValuesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return KeyValuesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyValuesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MistakesTable extends Mistakes with TableInfo<$MistakesTable, Mistake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MistakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcIdMeta = const VerificationMeta('kcId');
  @override
  late final GeneratedColumn<String> kcId = GeneratedColumn<String>(
    'kc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswerMeta = const VerificationMeta(
    'correctAnswer',
  );
  @override
  late final GeneratedColumn<String> correctAnswer = GeneratedColumn<String>(
    'correct_answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolvedMeta = const VerificationMeta(
    'resolved',
  );
  @override
  late final GeneratedColumn<bool> resolved = GeneratedColumn<bool>(
    'resolved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("resolved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    lessonId,
    kcId,
    answer,
    correctAnswer,
    reason,
    createdAt,
    resolved,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mistakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mistake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('kc_id')) {
      context.handle(
        _kcIdMeta,
        kcId.isAcceptableOrUnknown(data['kc_id']!, _kcIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kcIdMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    if (data.containsKey('correct_answer')) {
      context.handle(
        _correctAnswerMeta,
        correctAnswer.isAcceptableOrUnknown(
          data['correct_answer']!,
          _correctAnswerMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswerMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('resolved')) {
      context.handle(
        _resolvedMeta,
        resolved.isAcceptableOrUnknown(data['resolved']!, _resolvedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mistake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mistake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      kcId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kc_id'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
      correctAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correct_answer'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      resolved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}resolved'],
      )!,
    );
  }

  @override
  $MistakesTable createAlias(String alias) {
    return $MistakesTable(attachedDatabase, alias);
  }
}

class Mistake extends DataClass implements Insertable<Mistake> {
  final int id;
  final String itemId;
  final String lessonId;
  final String kcId;
  final String answer;
  final String correctAnswer;
  final String reason;
  final DateTime createdAt;
  final bool resolved;
  const Mistake({
    required this.id,
    required this.itemId,
    required this.lessonId,
    required this.kcId,
    required this.answer,
    required this.correctAnswer,
    required this.reason,
    required this.createdAt,
    required this.resolved,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item_id'] = Variable<String>(itemId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['kc_id'] = Variable<String>(kcId);
    map['answer'] = Variable<String>(answer);
    map['correct_answer'] = Variable<String>(correctAnswer);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['resolved'] = Variable<bool>(resolved);
    return map;
  }

  MistakesCompanion toCompanion(bool nullToAbsent) {
    return MistakesCompanion(
      id: Value(id),
      itemId: Value(itemId),
      lessonId: Value(lessonId),
      kcId: Value(kcId),
      answer: Value(answer),
      correctAnswer: Value(correctAnswer),
      reason: Value(reason),
      createdAt: Value(createdAt),
      resolved: Value(resolved),
    );
  }

  factory Mistake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mistake(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      kcId: serializer.fromJson<String>(json['kcId']),
      answer: serializer.fromJson<String>(json['answer']),
      correctAnswer: serializer.fromJson<String>(json['correctAnswer']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      resolved: serializer.fromJson<bool>(json['resolved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<String>(itemId),
      'lessonId': serializer.toJson<String>(lessonId),
      'kcId': serializer.toJson<String>(kcId),
      'answer': serializer.toJson<String>(answer),
      'correctAnswer': serializer.toJson<String>(correctAnswer),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'resolved': serializer.toJson<bool>(resolved),
    };
  }

  Mistake copyWith({
    int? id,
    String? itemId,
    String? lessonId,
    String? kcId,
    String? answer,
    String? correctAnswer,
    String? reason,
    DateTime? createdAt,
    bool? resolved,
  }) => Mistake(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    lessonId: lessonId ?? this.lessonId,
    kcId: kcId ?? this.kcId,
    answer: answer ?? this.answer,
    correctAnswer: correctAnswer ?? this.correctAnswer,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
    resolved: resolved ?? this.resolved,
  );
  Mistake copyWithCompanion(MistakesCompanion data) {
    return Mistake(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      kcId: data.kcId.present ? data.kcId.value : this.kcId,
      answer: data.answer.present ? data.answer.value : this.answer,
      correctAnswer: data.correctAnswer.present
          ? data.correctAnswer.value
          : this.correctAnswer,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resolved: data.resolved.present ? data.resolved.value : this.resolved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mistake(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('lessonId: $lessonId, ')
          ..write('kcId: $kcId, ')
          ..write('answer: $answer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolved: $resolved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    lessonId,
    kcId,
    answer,
    correctAnswer,
    reason,
    createdAt,
    resolved,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mistake &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.lessonId == this.lessonId &&
          other.kcId == this.kcId &&
          other.answer == this.answer &&
          other.correctAnswer == this.correctAnswer &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt &&
          other.resolved == this.resolved);
}

class MistakesCompanion extends UpdateCompanion<Mistake> {
  final Value<int> id;
  final Value<String> itemId;
  final Value<String> lessonId;
  final Value<String> kcId;
  final Value<String> answer;
  final Value<String> correctAnswer;
  final Value<String> reason;
  final Value<DateTime> createdAt;
  final Value<bool> resolved;
  const MistakesCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.kcId = const Value.absent(),
    this.answer = const Value.absent(),
    this.correctAnswer = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resolved = const Value.absent(),
  });
  MistakesCompanion.insert({
    this.id = const Value.absent(),
    required String itemId,
    required String lessonId,
    required String kcId,
    required String answer,
    required String correctAnswer,
    required String reason,
    required DateTime createdAt,
    this.resolved = const Value.absent(),
  }) : itemId = Value(itemId),
       lessonId = Value(lessonId),
       kcId = Value(kcId),
       answer = Value(answer),
       correctAnswer = Value(correctAnswer),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<Mistake> custom({
    Expression<int>? id,
    Expression<String>? itemId,
    Expression<String>? lessonId,
    Expression<String>? kcId,
    Expression<String>? answer,
    Expression<String>? correctAnswer,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
    Expression<bool>? resolved,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (kcId != null) 'kc_id': kcId,
      if (answer != null) 'answer': answer,
      if (correctAnswer != null) 'correct_answer': correctAnswer,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
      if (resolved != null) 'resolved': resolved,
    });
  }

  MistakesCompanion copyWith({
    Value<int>? id,
    Value<String>? itemId,
    Value<String>? lessonId,
    Value<String>? kcId,
    Value<String>? answer,
    Value<String>? correctAnswer,
    Value<String>? reason,
    Value<DateTime>? createdAt,
    Value<bool>? resolved,
  }) {
    return MistakesCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      lessonId: lessonId ?? this.lessonId,
      kcId: kcId ?? this.kcId,
      answer: answer ?? this.answer,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      resolved: resolved ?? this.resolved,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (kcId.present) {
      map['kc_id'] = Variable<String>(kcId.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (correctAnswer.present) {
      map['correct_answer'] = Variable<String>(correctAnswer.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resolved.present) {
      map['resolved'] = Variable<bool>(resolved.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MistakesCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('lessonId: $lessonId, ')
          ..write('kcId: $kcId, ')
          ..write('answer: $answer, ')
          ..write('correctAnswer: $correctAnswer, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt, ')
          ..write('resolved: $resolved')
          ..write(')'))
        .toString();
  }
}

class $RecordingsTable extends Recordings
    with TableInfo<$RecordingsTable, Recording> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceMeta = const VerificationMeta(
    'sentence',
  );
  @override
  late final GeneratedColumn<String> sentence = GeneratedColumn<String>(
    'sentence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    exerciseId,
    sentence,
    path,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recordings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recording> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sentence')) {
      context.handle(
        _sentenceMeta,
        sentence.isAcceptableOrUnknown(data['sentence']!, _sentenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sentenceMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recording map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recording(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      sentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecordingsTable createAlias(String alias) {
    return $RecordingsTable(attachedDatabase, alias);
  }
}

class Recording extends DataClass implements Insertable<Recording> {
  final int id;
  final String exerciseId;
  final String sentence;
  final String path;
  final DateTime createdAt;
  const Recording({
    required this.id,
    required this.exerciseId,
    required this.sentence,
    required this.path,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sentence'] = Variable<String>(sentence);
    map['path'] = Variable<String>(path);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecordingsCompanion toCompanion(bool nullToAbsent) {
    return RecordingsCompanion(
      id: Value(id),
      exerciseId: Value(exerciseId),
      sentence: Value(sentence),
      path: Value(path),
      createdAt: Value(createdAt),
    );
  }

  factory Recording.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recording(
      id: serializer.fromJson<int>(json['id']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sentence: serializer.fromJson<String>(json['sentence']),
      path: serializer.fromJson<String>(json['path']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sentence': serializer.toJson<String>(sentence),
      'path': serializer.toJson<String>(path),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Recording copyWith({
    int? id,
    String? exerciseId,
    String? sentence,
    String? path,
    DateTime? createdAt,
  }) => Recording(
    id: id ?? this.id,
    exerciseId: exerciseId ?? this.exerciseId,
    sentence: sentence ?? this.sentence,
    path: path ?? this.path,
    createdAt: createdAt ?? this.createdAt,
  );
  Recording copyWithCompanion(RecordingsCompanion data) {
    return Recording(
      id: data.id.present ? data.id.value : this.id,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sentence: data.sentence.present ? data.sentence.value : this.sentence,
      path: data.path.present ? data.path.value : this.path,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recording(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sentence: $sentence, ')
          ..write('path: $path, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, exerciseId, sentence, path, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recording &&
          other.id == this.id &&
          other.exerciseId == this.exerciseId &&
          other.sentence == this.sentence &&
          other.path == this.path &&
          other.createdAt == this.createdAt);
}

class RecordingsCompanion extends UpdateCompanion<Recording> {
  final Value<int> id;
  final Value<String> exerciseId;
  final Value<String> sentence;
  final Value<String> path;
  final Value<DateTime> createdAt;
  const RecordingsCompanion({
    this.id = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sentence = const Value.absent(),
    this.path = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecordingsCompanion.insert({
    this.id = const Value.absent(),
    required String exerciseId,
    required String sentence,
    required String path,
    required DateTime createdAt,
  }) : exerciseId = Value(exerciseId),
       sentence = Value(sentence),
       path = Value(path),
       createdAt = Value(createdAt);
  static Insertable<Recording> custom({
    Expression<int>? id,
    Expression<String>? exerciseId,
    Expression<String>? sentence,
    Expression<String>? path,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sentence != null) 'sentence': sentence,
      if (path != null) 'path': path,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecordingsCompanion copyWith({
    Value<int>? id,
    Value<String>? exerciseId,
    Value<String>? sentence,
    Value<String>? path,
    Value<DateTime>? createdAt,
  }) {
    return RecordingsCompanion(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      sentence: sentence ?? this.sentence,
      path: path ?? this.path,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sentence.present) {
      map['sentence'] = Variable<String>(sentence.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordingsCompanion(')
          ..write('id: $id, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sentence: $sentence, ')
          ..write('path: $path, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OutboxEventsTable outboxEvents = $OutboxEventsTable(this);
  late final $LessonCompletionsTable lessonCompletions =
      $LessonCompletionsTable(this);
  late final $KnowledgeStatesTable knowledgeStates = $KnowledgeStatesTable(
    this,
  );
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  late final $MistakesTable mistakes = $MistakesTable(this);
  late final $RecordingsTable recordings = $RecordingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    outboxEvents,
    lessonCompletions,
    knowledgeStates,
    keyValues,
    mistakes,
    recordings,
  ];
}

typedef $$OutboxEventsTableCreateCompanionBuilder =
    OutboxEventsCompanion Function({
      Value<int> seq,
      required String eventId,
      required String type,
      required String payloadJson,
      required int schemaVersion,
      required DateTime createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
    });
typedef $$OutboxEventsTableUpdateCompanionBuilder =
    OutboxEventsCompanion Function({
      Value<int> seq,
      Value<String> eventId,
      Value<String> type,
      Value<String> payloadJson,
      Value<int> schemaVersion,
      Value<DateTime> createdAt,
      Value<String> status,
      Value<int> attempts,
      Value<String?> lastError,
    });

class $$OutboxEventsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEventsTable> {
  $$OutboxEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$OutboxEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEventsTable,
          OutboxEvent,
          $$OutboxEventsTableFilterComposer,
          $$OutboxEventsTableOrderingComposer,
          $$OutboxEventsTableAnnotationComposer,
          $$OutboxEventsTableCreateCompanionBuilder,
          $$OutboxEventsTableUpdateCompanionBuilder,
          (
            OutboxEvent,
            BaseReferences<_$AppDatabase, $OutboxEventsTable, OutboxEvent>,
          ),
          OutboxEvent,
          PrefetchHooks Function()
        > {
  $$OutboxEventsTableTableManager(_$AppDatabase db, $OutboxEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxEventsCompanion(
                seq: seq,
                eventId: eventId,
                type: type,
                payloadJson: payloadJson,
                schemaVersion: schemaVersion,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String eventId,
                required String type,
                required String payloadJson,
                required int schemaVersion,
                required DateTime createdAt,
                Value<String> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => OutboxEventsCompanion.insert(
                seq: seq,
                eventId: eventId,
                type: type,
                payloadJson: payloadJson,
                schemaVersion: schemaVersion,
                createdAt: createdAt,
                status: status,
                attempts: attempts,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxEventsTable, OutboxEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxEventsTable,
                    OutboxEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEventsTable,
      OutboxEvent,
      $$OutboxEventsTableFilterComposer,
      $$OutboxEventsTableOrderingComposer,
      $$OutboxEventsTableAnnotationComposer,
      $$OutboxEventsTableCreateCompanionBuilder,
      $$OutboxEventsTableUpdateCompanionBuilder,
      (
        OutboxEvent,
        BaseReferences<_$AppDatabase, $OutboxEventsTable, OutboxEvent>,
      ),
      OutboxEvent,
      PrefetchHooks Function()
    >;
typedef $$LessonCompletionsTableCreateCompanionBuilder =
    LessonCompletionsCompanion Function({
      Value<int> id,
      required String lessonId,
      required DateTime completedAt,
      required int xpPending,
      required bool perfect,
      required int newWords,
      Value<int> seconds,
      Value<int> graded,
      Value<int> firstTry,
      Value<int> spoken,
      Value<int> fixed,
    });
typedef $$LessonCompletionsTableUpdateCompanionBuilder =
    LessonCompletionsCompanion Function({
      Value<int> id,
      Value<String> lessonId,
      Value<DateTime> completedAt,
      Value<int> xpPending,
      Value<bool> perfect,
      Value<int> newWords,
      Value<int> seconds,
      Value<int> graded,
      Value<int> firstTry,
      Value<int> spoken,
      Value<int> fixed,
    });

class $$LessonCompletionsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonCompletionsTable> {
  $$LessonCompletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xpPending => $composableBuilder(
    column: $table.xpPending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get perfect => $composableBuilder(
    column: $table.perfect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newWords => $composableBuilder(
    column: $table.newWords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graded => $composableBuilder(
    column: $table.graded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstTry => $composableBuilder(
    column: $table.firstTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spoken => $composableBuilder(
    column: $table.spoken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixed => $composableBuilder(
    column: $table.fixed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonCompletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonCompletionsTable> {
  $$LessonCompletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xpPending => $composableBuilder(
    column: $table.xpPending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get perfect => $composableBuilder(
    column: $table.perfect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newWords => $composableBuilder(
    column: $table.newWords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graded => $composableBuilder(
    column: $table.graded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstTry => $composableBuilder(
    column: $table.firstTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spoken => $composableBuilder(
    column: $table.spoken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixed => $composableBuilder(
    column: $table.fixed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonCompletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonCompletionsTable> {
  $$LessonCompletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get xpPending =>
      $composableBuilder(column: $table.xpPending, builder: (column) => column);

  GeneratedColumn<bool> get perfect =>
      $composableBuilder(column: $table.perfect, builder: (column) => column);

  GeneratedColumn<int> get newWords =>
      $composableBuilder(column: $table.newWords, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get graded =>
      $composableBuilder(column: $table.graded, builder: (column) => column);

  GeneratedColumn<int> get firstTry =>
      $composableBuilder(column: $table.firstTry, builder: (column) => column);

  GeneratedColumn<int> get spoken =>
      $composableBuilder(column: $table.spoken, builder: (column) => column);

  GeneratedColumn<int> get fixed =>
      $composableBuilder(column: $table.fixed, builder: (column) => column);
}

class $$LessonCompletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonCompletionsTable,
          LessonCompletion,
          $$LessonCompletionsTableFilterComposer,
          $$LessonCompletionsTableOrderingComposer,
          $$LessonCompletionsTableAnnotationComposer,
          $$LessonCompletionsTableCreateCompanionBuilder,
          $$LessonCompletionsTableUpdateCompanionBuilder,
          (
            LessonCompletion,
            BaseReferences<
              _$AppDatabase,
              $LessonCompletionsTable,
              LessonCompletion
            >,
          ),
          LessonCompletion,
          PrefetchHooks Function()
        > {
  $$LessonCompletionsTableTableManager(
    _$AppDatabase db,
    $LessonCompletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonCompletionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonCompletionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonCompletionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> xpPending = const Value.absent(),
                Value<bool> perfect = const Value.absent(),
                Value<int> newWords = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> graded = const Value.absent(),
                Value<int> firstTry = const Value.absent(),
                Value<int> spoken = const Value.absent(),
                Value<int> fixed = const Value.absent(),
              }) => LessonCompletionsCompanion(
                id: id,
                lessonId: lessonId,
                completedAt: completedAt,
                xpPending: xpPending,
                perfect: perfect,
                newWords: newWords,
                seconds: seconds,
                graded: graded,
                firstTry: firstTry,
                spoken: spoken,
                fixed: fixed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lessonId,
                required DateTime completedAt,
                required int xpPending,
                required bool perfect,
                required int newWords,
                Value<int> seconds = const Value.absent(),
                Value<int> graded = const Value.absent(),
                Value<int> firstTry = const Value.absent(),
                Value<int> spoken = const Value.absent(),
                Value<int> fixed = const Value.absent(),
              }) => LessonCompletionsCompanion.insert(
                id: id,
                lessonId: lessonId,
                completedAt: completedAt,
                xpPending: xpPending,
                perfect: perfect,
                newWords: newWords,
                seconds: seconds,
                graded: graded,
                firstTry: firstTry,
                spoken: spoken,
                fixed: fixed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonCompletionsTable, LessonCompletion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LessonCompletionsTable,
                    LessonCompletion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonCompletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonCompletionsTable,
      LessonCompletion,
      $$LessonCompletionsTableFilterComposer,
      $$LessonCompletionsTableOrderingComposer,
      $$LessonCompletionsTableAnnotationComposer,
      $$LessonCompletionsTableCreateCompanionBuilder,
      $$LessonCompletionsTableUpdateCompanionBuilder,
      (
        LessonCompletion,
        BaseReferences<
          _$AppDatabase,
          $LessonCompletionsTable,
          LessonCompletion
        >,
      ),
      LessonCompletion,
      PrefetchHooks Function()
    >;
typedef $$KnowledgeStatesTableCreateCompanionBuilder =
    KnowledgeStatesCompanion Function({
      required String kcId,
      required String kind,
      required double difficulty,
      required double stability,
      required DateTime lastReview,
      required int reps,
      required int lapses,
      required DateTime firstLearned,
      Value<DateTime?> lastCorrect,
      Value<String> productionDays,
      Value<double> eloDifficulty,
      Value<int> rowid,
    });
typedef $$KnowledgeStatesTableUpdateCompanionBuilder =
    KnowledgeStatesCompanion Function({
      Value<String> kcId,
      Value<String> kind,
      Value<double> difficulty,
      Value<double> stability,
      Value<DateTime> lastReview,
      Value<int> reps,
      Value<int> lapses,
      Value<DateTime> firstLearned,
      Value<DateTime?> lastCorrect,
      Value<String> productionDays,
      Value<double> eloDifficulty,
      Value<int> rowid,
    });

class $$KnowledgeStatesTableFilterComposer
    extends Composer<_$AppDatabase, $KnowledgeStatesTable> {
  $$KnowledgeStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kcId => $composableBuilder(
    column: $table.kcId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstLearned => $composableBuilder(
    column: $table.firstLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productionDays => $composableBuilder(
    column: $table.productionDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get eloDifficulty => $composableBuilder(
    column: $table.eloDifficulty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnowledgeStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $KnowledgeStatesTable> {
  $$KnowledgeStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kcId => $composableBuilder(
    column: $table.kcId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstLearned => $composableBuilder(
    column: $table.firstLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productionDays => $composableBuilder(
    column: $table.productionDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eloDifficulty => $composableBuilder(
    column: $table.eloDifficulty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnowledgeStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnowledgeStatesTable> {
  $$KnowledgeStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kcId =>
      $composableBuilder(column: $table.kcId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReview => $composableBuilder(
    column: $table.lastReview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get firstLearned => $composableBuilder(
    column: $table.firstLearned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastCorrect => $composableBuilder(
    column: $table.lastCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productionDays => $composableBuilder(
    column: $table.productionDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get eloDifficulty => $composableBuilder(
    column: $table.eloDifficulty,
    builder: (column) => column,
  );
}

class $$KnowledgeStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnowledgeStatesTable,
          KnowledgeState,
          $$KnowledgeStatesTableFilterComposer,
          $$KnowledgeStatesTableOrderingComposer,
          $$KnowledgeStatesTableAnnotationComposer,
          $$KnowledgeStatesTableCreateCompanionBuilder,
          $$KnowledgeStatesTableUpdateCompanionBuilder,
          (
            KnowledgeState,
            BaseReferences<
              _$AppDatabase,
              $KnowledgeStatesTable,
              KnowledgeState
            >,
          ),
          KnowledgeState,
          PrefetchHooks Function()
        > {
  $$KnowledgeStatesTableTableManager(
    _$AppDatabase db,
    $KnowledgeStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnowledgeStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnowledgeStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnowledgeStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kcId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<double> difficulty = const Value.absent(),
                Value<double> stability = const Value.absent(),
                Value<DateTime> lastReview = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime> firstLearned = const Value.absent(),
                Value<DateTime?> lastCorrect = const Value.absent(),
                Value<String> productionDays = const Value.absent(),
                Value<double> eloDifficulty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnowledgeStatesCompanion(
                kcId: kcId,
                kind: kind,
                difficulty: difficulty,
                stability: stability,
                lastReview: lastReview,
                reps: reps,
                lapses: lapses,
                firstLearned: firstLearned,
                lastCorrect: lastCorrect,
                productionDays: productionDays,
                eloDifficulty: eloDifficulty,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kcId,
                required String kind,
                required double difficulty,
                required double stability,
                required DateTime lastReview,
                required int reps,
                required int lapses,
                required DateTime firstLearned,
                Value<DateTime?> lastCorrect = const Value.absent(),
                Value<String> productionDays = const Value.absent(),
                Value<double> eloDifficulty = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnowledgeStatesCompanion.insert(
                kcId: kcId,
                kind: kind,
                difficulty: difficulty,
                stability: stability,
                lastReview: lastReview,
                reps: reps,
                lapses: lapses,
                firstLearned: firstLearned,
                lastCorrect: lastCorrect,
                productionDays: productionDays,
                eloDifficulty: eloDifficulty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnowledgeStatesTable, KnowledgeState>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $KnowledgeStatesTable,
                    KnowledgeState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KnowledgeStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnowledgeStatesTable,
      KnowledgeState,
      $$KnowledgeStatesTableFilterComposer,
      $$KnowledgeStatesTableOrderingComposer,
      $$KnowledgeStatesTableAnnotationComposer,
      $$KnowledgeStatesTableCreateCompanionBuilder,
      $$KnowledgeStatesTableUpdateCompanionBuilder,
      (
        KnowledgeState,
        BaseReferences<_$AppDatabase, $KnowledgeStatesTable, KnowledgeState>,
      ),
      KnowledgeState,
      PrefetchHooks Function()
    >;
typedef $$KeyValuesTableCreateCompanionBuilder = KeyValuesCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$KeyValuesTableUpdateCompanionBuilder = KeyValuesCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$KeyValuesTableFilterComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyValuesTableOrderingComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyValuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $KeyValuesTable> {
  $$KeyValuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KeyValuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KeyValuesTable,
          KeyValue,
          $$KeyValuesTableFilterComposer,
          $$KeyValuesTableOrderingComposer,
          $$KeyValuesTableAnnotationComposer,
          $$KeyValuesTableCreateCompanionBuilder,
          $$KeyValuesTableUpdateCompanionBuilder,
          (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
          KeyValue,
          PrefetchHooks Function()
        > {
  $$KeyValuesTableTableManager(_$AppDatabase db, $KeyValuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyValuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyValuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyValuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => KeyValuesCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeyValuesTable, KeyValue>(table),
                  BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeyValuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KeyValuesTable,
      KeyValue,
      $$KeyValuesTableFilterComposer,
      $$KeyValuesTableOrderingComposer,
      $$KeyValuesTableAnnotationComposer,
      $$KeyValuesTableCreateCompanionBuilder,
      $$KeyValuesTableUpdateCompanionBuilder,
      (KeyValue, BaseReferences<_$AppDatabase, $KeyValuesTable, KeyValue>),
      KeyValue,
      PrefetchHooks Function()
    >;
typedef $$MistakesTableCreateCompanionBuilder = MistakesCompanion Function({
  Value<int> id,
  required String itemId,
  required String lessonId,
  required String kcId,
  required String answer,
  required String correctAnswer,
  required String reason,
  required DateTime createdAt,
  Value<bool> resolved,
});
typedef $$MistakesTableUpdateCompanionBuilder = MistakesCompanion Function({
  Value<int> id,
  Value<String> itemId,
  Value<String> lessonId,
  Value<String> kcId,
  Value<String> answer,
  Value<String> correctAnswer,
  Value<String> reason,
  Value<DateTime> createdAt,
  Value<bool> resolved,
});

class $$MistakesTableFilterComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kcId => $composableBuilder(
    column: $table.kcId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MistakesTableOrderingComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kcId => $composableBuilder(
    column: $table.kcId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get resolved => $composableBuilder(
    column: $table.resolved,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MistakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MistakesTable> {
  $$MistakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get kcId =>
      $composableBuilder(column: $table.kcId, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);

  GeneratedColumn<String> get correctAnswer => $composableBuilder(
    column: $table.correctAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get resolved =>
      $composableBuilder(column: $table.resolved, builder: (column) => column);
}

class $$MistakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MistakesTable,
          Mistake,
          $$MistakesTableFilterComposer,
          $$MistakesTableOrderingComposer,
          $$MistakesTableAnnotationComposer,
          $$MistakesTableCreateCompanionBuilder,
          $$MistakesTableUpdateCompanionBuilder,
          (Mistake, BaseReferences<_$AppDatabase, $MistakesTable, Mistake>),
          Mistake,
          PrefetchHooks Function()
        > {
  $$MistakesTableTableManager(_$AppDatabase db, $MistakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MistakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MistakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MistakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String> kcId = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<String> correctAnswer = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> resolved = const Value.absent(),
              }) => MistakesCompanion(
                id: id,
                itemId: itemId,
                lessonId: lessonId,
                kcId: kcId,
                answer: answer,
                correctAnswer: correctAnswer,
                reason: reason,
                createdAt: createdAt,
                resolved: resolved,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String itemId,
                required String lessonId,
                required String kcId,
                required String answer,
                required String correctAnswer,
                required String reason,
                required DateTime createdAt,
                Value<bool> resolved = const Value.absent(),
              }) => MistakesCompanion.insert(
                id: id,
                itemId: itemId,
                lessonId: lessonId,
                kcId: kcId,
                answer: answer,
                correctAnswer: correctAnswer,
                reason: reason,
                createdAt: createdAt,
                resolved: resolved,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MistakesTable, Mistake>(table),
                  BaseReferences<_$AppDatabase, $MistakesTable, Mistake>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MistakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MistakesTable,
      Mistake,
      $$MistakesTableFilterComposer,
      $$MistakesTableOrderingComposer,
      $$MistakesTableAnnotationComposer,
      $$MistakesTableCreateCompanionBuilder,
      $$MistakesTableUpdateCompanionBuilder,
      (Mistake, BaseReferences<_$AppDatabase, $MistakesTable, Mistake>),
      Mistake,
      PrefetchHooks Function()
    >;
typedef $$RecordingsTableCreateCompanionBuilder = RecordingsCompanion Function({
  Value<int> id,
  required String exerciseId,
  required String sentence,
  required String path,
  required DateTime createdAt,
});
typedef $$RecordingsTableUpdateCompanionBuilder = RecordingsCompanion Function({
  Value<int> id,
  Value<String> exerciseId,
  Value<String> sentence,
  Value<String> path,
  Value<DateTime> createdAt,
});

class $$RecordingsTableFilterComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecordingsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentence => $composableBuilder(
    column: $table.sentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecordingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecordingsTable> {
  $$RecordingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sentence =>
      $composableBuilder(column: $table.sentence, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RecordingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecordingsTable,
          Recording,
          $$RecordingsTableFilterComposer,
          $$RecordingsTableOrderingComposer,
          $$RecordingsTableAnnotationComposer,
          $$RecordingsTableCreateCompanionBuilder,
          $$RecordingsTableUpdateCompanionBuilder,
          (
            Recording,
            BaseReferences<_$AppDatabase, $RecordingsTable, Recording>,
          ),
          Recording,
          PrefetchHooks Function()
        > {
  $$RecordingsTableTableManager(_$AppDatabase db, $RecordingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<String> sentence = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecordingsCompanion(
                id: id,
                exerciseId: exerciseId,
                sentence: sentence,
                path: path,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String exerciseId,
                required String sentence,
                required String path,
                required DateTime createdAt,
              }) => RecordingsCompanion.insert(
                id: id,
                exerciseId: exerciseId,
                sentence: sentence,
                path: path,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordingsTable, Recording>(table),
                  BaseReferences<_$AppDatabase, $RecordingsTable, Recording>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecordingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecordingsTable,
      Recording,
      $$RecordingsTableFilterComposer,
      $$RecordingsTableOrderingComposer,
      $$RecordingsTableAnnotationComposer,
      $$RecordingsTableCreateCompanionBuilder,
      $$RecordingsTableUpdateCompanionBuilder,
      (Recording, BaseReferences<_$AppDatabase, $RecordingsTable, Recording>),
      Recording,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OutboxEventsTableTableManager get outboxEvents =>
      $$OutboxEventsTableTableManager(_db, _db.outboxEvents);
  $$LessonCompletionsTableTableManager get lessonCompletions =>
      $$LessonCompletionsTableTableManager(_db, _db.lessonCompletions);
  $$KnowledgeStatesTableTableManager get knowledgeStates =>
      $$KnowledgeStatesTableTableManager(_db, _db.knowledgeStates);
  $$KeyValuesTableTableManager get keyValues =>
      $$KeyValuesTableTableManager(_db, _db.keyValues);
  $$MistakesTableTableManager get mistakes =>
      $$MistakesTableTableManager(_db, _db.mistakes);
  $$RecordingsTableTableManager get recordings =>
      $$RecordingsTableTableManager(_db, _db.recordings);
}

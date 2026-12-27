// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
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

class $AttemptsTable extends Attempts with TableInfo<$AttemptsTable, Attempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientEventIdMeta = const VerificationMeta(
    'clientEventId',
  );
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
    'client_event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionIdMeta = const VerificationMeta(
    'revisionId',
  );
  @override
  late final GeneratedColumn<String> revisionId = GeneratedColumn<String>(
    'revision_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<String> topicId = GeneratedColumn<String>(
    'topic_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedOptionIdMeta = const VerificationMeta(
    'selectedOptionId',
  );
  @override
  late final GeneratedColumn<String> selectedOptionId = GeneratedColumn<String>(
    'selected_option_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCorrectMeta = const VerificationMeta(
    'isCorrect',
  );
  @override
  late final GeneratedColumn<bool> isCorrect = GeneratedColumn<bool>(
    'is_correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _packVersionMeta = const VerificationMeta(
    'packVersion',
  );
  @override
  late final GeneratedColumn<int> packVersion = GeneratedColumn<int>(
    'pack_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMsMeta = const VerificationMeta(
    'responseMs',
  );
  @override
  late final GeneratedColumn<int> responseMs = GeneratedColumn<int>(
    'response_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<int> syncState = GeneratedColumn<int>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientEventId,
    sessionId,
    mode,
    sourceId,
    questionId,
    revisionId,
    topicId,
    selectedOptionId,
    isCorrect,
    packVersion,
    responseMs,
    answeredAt,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_event_id')) {
      context.handle(
        _clientEventIdMeta,
        clientEventId.isAcceptableOrUnknown(
          data['client_event_id']!,
          _clientEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('revision_id')) {
      context.handle(
        _revisionIdMeta,
        revisionId.isAcceptableOrUnknown(data['revision_id']!, _revisionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionIdMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_topicIdMeta);
    }
    if (data.containsKey('selected_option_id')) {
      context.handle(
        _selectedOptionIdMeta,
        selectedOptionId.isAcceptableOrUnknown(
          data['selected_option_id']!,
          _selectedOptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedOptionIdMeta);
    }
    if (data.containsKey('is_correct')) {
      context.handle(
        _isCorrectMeta,
        isCorrect.isAcceptableOrUnknown(data['is_correct']!, _isCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_isCorrectMeta);
    }
    if (data.containsKey('pack_version')) {
      context.handle(
        _packVersionMeta,
        packVersion.isAcceptableOrUnknown(
          data['pack_version']!,
          _packVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packVersionMeta);
    }
    if (data.containsKey('response_ms')) {
      context.handle(
        _responseMsMeta,
        responseMs.isAcceptableOrUnknown(data['response_ms']!, _responseMsMeta),
      );
    } else if (isInserting) {
      context.missing(_responseMsMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientEventId};
  @override
  Attempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attempt(
      clientEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_event_id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      revisionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision_id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_id'],
      )!,
      selectedOptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option_id'],
      )!,
      isCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_correct'],
      )!,
      packVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_version'],
      )!,
      responseMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}response_ms'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_state'],
      )!,
    );
  }

  @override
  $AttemptsTable createAlias(String alias) {
    return $AttemptsTable(attachedDatabase, alias);
  }
}

class Attempt extends DataClass implements Insertable<Attempt> {
  /// UUIDv7 generated on the device; idempotency key for a later sync.
  final String clientEventId;
  final String sessionId;

  /// `topic`, `ticket` or `mistakes`.
  final String mode;

  /// Topic or ticket id the session was started from (empty for mistakes).
  final String sourceId;
  final String questionId;
  final String revisionId;
  final String topicId;
  final String selectedOptionId;
  final bool isCorrect;
  final int packVersion;
  final int responseMs;
  final DateTime answeredAt;

  /// Outbox state: 0 = not uploaded yet, 1 = on the server (uploaded or
  /// pulled from another device), 2 = refused by the server (never retried).
  final int syncState;
  const Attempt({
    required this.clientEventId,
    required this.sessionId,
    required this.mode,
    required this.sourceId,
    required this.questionId,
    required this.revisionId,
    required this.topicId,
    required this.selectedOptionId,
    required this.isCorrect,
    required this.packVersion,
    required this.responseMs,
    required this.answeredAt,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_event_id'] = Variable<String>(clientEventId);
    map['session_id'] = Variable<String>(sessionId);
    map['mode'] = Variable<String>(mode);
    map['source_id'] = Variable<String>(sourceId);
    map['question_id'] = Variable<String>(questionId);
    map['revision_id'] = Variable<String>(revisionId);
    map['topic_id'] = Variable<String>(topicId);
    map['selected_option_id'] = Variable<String>(selectedOptionId);
    map['is_correct'] = Variable<bool>(isCorrect);
    map['pack_version'] = Variable<int>(packVersion);
    map['response_ms'] = Variable<int>(responseMs);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    map['sync_state'] = Variable<int>(syncState);
    return map;
  }

  AttemptsCompanion toCompanion(bool nullToAbsent) {
    return AttemptsCompanion(
      clientEventId: Value(clientEventId),
      sessionId: Value(sessionId),
      mode: Value(mode),
      sourceId: Value(sourceId),
      questionId: Value(questionId),
      revisionId: Value(revisionId),
      topicId: Value(topicId),
      selectedOptionId: Value(selectedOptionId),
      isCorrect: Value(isCorrect),
      packVersion: Value(packVersion),
      responseMs: Value(responseMs),
      answeredAt: Value(answeredAt),
      syncState: Value(syncState),
    );
  }

  factory Attempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attempt(
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      mode: serializer.fromJson<String>(json['mode']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      revisionId: serializer.fromJson<String>(json['revisionId']),
      topicId: serializer.fromJson<String>(json['topicId']),
      selectedOptionId: serializer.fromJson<String>(json['selectedOptionId']),
      isCorrect: serializer.fromJson<bool>(json['isCorrect']),
      packVersion: serializer.fromJson<int>(json['packVersion']),
      responseMs: serializer.fromJson<int>(json['responseMs']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      syncState: serializer.fromJson<int>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientEventId': serializer.toJson<String>(clientEventId),
      'sessionId': serializer.toJson<String>(sessionId),
      'mode': serializer.toJson<String>(mode),
      'sourceId': serializer.toJson<String>(sourceId),
      'questionId': serializer.toJson<String>(questionId),
      'revisionId': serializer.toJson<String>(revisionId),
      'topicId': serializer.toJson<String>(topicId),
      'selectedOptionId': serializer.toJson<String>(selectedOptionId),
      'isCorrect': serializer.toJson<bool>(isCorrect),
      'packVersion': serializer.toJson<int>(packVersion),
      'responseMs': serializer.toJson<int>(responseMs),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'syncState': serializer.toJson<int>(syncState),
    };
  }

  Attempt copyWith({
    String? clientEventId,
    String? sessionId,
    String? mode,
    String? sourceId,
    String? questionId,
    String? revisionId,
    String? topicId,
    String? selectedOptionId,
    bool? isCorrect,
    int? packVersion,
    int? responseMs,
    DateTime? answeredAt,
    int? syncState,
  }) => Attempt(
    clientEventId: clientEventId ?? this.clientEventId,
    sessionId: sessionId ?? this.sessionId,
    mode: mode ?? this.mode,
    sourceId: sourceId ?? this.sourceId,
    questionId: questionId ?? this.questionId,
    revisionId: revisionId ?? this.revisionId,
    topicId: topicId ?? this.topicId,
    selectedOptionId: selectedOptionId ?? this.selectedOptionId,
    isCorrect: isCorrect ?? this.isCorrect,
    packVersion: packVersion ?? this.packVersion,
    responseMs: responseMs ?? this.responseMs,
    answeredAt: answeredAt ?? this.answeredAt,
    syncState: syncState ?? this.syncState,
  );
  Attempt copyWithCompanion(AttemptsCompanion data) {
    return Attempt(
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      mode: data.mode.present ? data.mode.value : this.mode,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      revisionId: data.revisionId.present
          ? data.revisionId.value
          : this.revisionId,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      selectedOptionId: data.selectedOptionId.present
          ? data.selectedOptionId.value
          : this.selectedOptionId,
      isCorrect: data.isCorrect.present ? data.isCorrect.value : this.isCorrect,
      packVersion: data.packVersion.present
          ? data.packVersion.value
          : this.packVersion,
      responseMs: data.responseMs.present
          ? data.responseMs.value
          : this.responseMs,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attempt(')
          ..write('clientEventId: $clientEventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('mode: $mode, ')
          ..write('sourceId: $sourceId, ')
          ..write('questionId: $questionId, ')
          ..write('revisionId: $revisionId, ')
          ..write('topicId: $topicId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('packVersion: $packVersion, ')
          ..write('responseMs: $responseMs, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientEventId,
    sessionId,
    mode,
    sourceId,
    questionId,
    revisionId,
    topicId,
    selectedOptionId,
    isCorrect,
    packVersion,
    responseMs,
    answeredAt,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attempt &&
          other.clientEventId == this.clientEventId &&
          other.sessionId == this.sessionId &&
          other.mode == this.mode &&
          other.sourceId == this.sourceId &&
          other.questionId == this.questionId &&
          other.revisionId == this.revisionId &&
          other.topicId == this.topicId &&
          other.selectedOptionId == this.selectedOptionId &&
          other.isCorrect == this.isCorrect &&
          other.packVersion == this.packVersion &&
          other.responseMs == this.responseMs &&
          other.answeredAt == this.answeredAt &&
          other.syncState == this.syncState);
}

class AttemptsCompanion extends UpdateCompanion<Attempt> {
  final Value<String> clientEventId;
  final Value<String> sessionId;
  final Value<String> mode;
  final Value<String> sourceId;
  final Value<String> questionId;
  final Value<String> revisionId;
  final Value<String> topicId;
  final Value<String> selectedOptionId;
  final Value<bool> isCorrect;
  final Value<int> packVersion;
  final Value<int> responseMs;
  final Value<DateTime> answeredAt;
  final Value<int> syncState;
  final Value<int> rowid;
  const AttemptsCompanion({
    this.clientEventId = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.mode = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.revisionId = const Value.absent(),
    this.topicId = const Value.absent(),
    this.selectedOptionId = const Value.absent(),
    this.isCorrect = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.responseMs = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptsCompanion.insert({
    required String clientEventId,
    required String sessionId,
    required String mode,
    required String sourceId,
    required String questionId,
    required String revisionId,
    required String topicId,
    required String selectedOptionId,
    required bool isCorrect,
    required int packVersion,
    required int responseMs,
    required DateTime answeredAt,
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientEventId = Value(clientEventId),
       sessionId = Value(sessionId),
       mode = Value(mode),
       sourceId = Value(sourceId),
       questionId = Value(questionId),
       revisionId = Value(revisionId),
       topicId = Value(topicId),
       selectedOptionId = Value(selectedOptionId),
       isCorrect = Value(isCorrect),
       packVersion = Value(packVersion),
       responseMs = Value(responseMs),
       answeredAt = Value(answeredAt);
  static Insertable<Attempt> custom({
    Expression<String>? clientEventId,
    Expression<String>? sessionId,
    Expression<String>? mode,
    Expression<String>? sourceId,
    Expression<String>? questionId,
    Expression<String>? revisionId,
    Expression<String>? topicId,
    Expression<String>? selectedOptionId,
    Expression<bool>? isCorrect,
    Expression<int>? packVersion,
    Expression<int>? responseMs,
    Expression<DateTime>? answeredAt,
    Expression<int>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (sessionId != null) 'session_id': sessionId,
      if (mode != null) 'mode': mode,
      if (sourceId != null) 'source_id': sourceId,
      if (questionId != null) 'question_id': questionId,
      if (revisionId != null) 'revision_id': revisionId,
      if (topicId != null) 'topic_id': topicId,
      if (selectedOptionId != null) 'selected_option_id': selectedOptionId,
      if (isCorrect != null) 'is_correct': isCorrect,
      if (packVersion != null) 'pack_version': packVersion,
      if (responseMs != null) 'response_ms': responseMs,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptsCompanion copyWith({
    Value<String>? clientEventId,
    Value<String>? sessionId,
    Value<String>? mode,
    Value<String>? sourceId,
    Value<String>? questionId,
    Value<String>? revisionId,
    Value<String>? topicId,
    Value<String>? selectedOptionId,
    Value<bool>? isCorrect,
    Value<int>? packVersion,
    Value<int>? responseMs,
    Value<DateTime>? answeredAt,
    Value<int>? syncState,
    Value<int>? rowid,
  }) {
    return AttemptsCompanion(
      clientEventId: clientEventId ?? this.clientEventId,
      sessionId: sessionId ?? this.sessionId,
      mode: mode ?? this.mode,
      sourceId: sourceId ?? this.sourceId,
      questionId: questionId ?? this.questionId,
      revisionId: revisionId ?? this.revisionId,
      topicId: topicId ?? this.topicId,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      isCorrect: isCorrect ?? this.isCorrect,
      packVersion: packVersion ?? this.packVersion,
      responseMs: responseMs ?? this.responseMs,
      answeredAt: answeredAt ?? this.answeredAt,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (revisionId.present) {
      map['revision_id'] = Variable<String>(revisionId.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<String>(topicId.value);
    }
    if (selectedOptionId.present) {
      map['selected_option_id'] = Variable<String>(selectedOptionId.value);
    }
    if (isCorrect.present) {
      map['is_correct'] = Variable<bool>(isCorrect.value);
    }
    if (packVersion.present) {
      map['pack_version'] = Variable<int>(packVersion.value);
    }
    if (responseMs.present) {
      map['response_ms'] = Variable<int>(responseMs.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<int>(syncState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsCompanion(')
          ..write('clientEventId: $clientEventId, ')
          ..write('sessionId: $sessionId, ')
          ..write('mode: $mode, ')
          ..write('sourceId: $sourceId, ')
          ..write('questionId: $questionId, ')
          ..write('revisionId: $revisionId, ')
          ..write('topicId: $topicId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('isCorrect: $isCorrect, ')
          ..write('packVersion: $packVersion, ')
          ..write('responseMs: $responseMs, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExamSessionsTable extends ExamSessions
    with TableInfo<$ExamSessionsTable, ExamSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExamSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configCodeMeta = const VerificationMeta(
    'configCode',
  );
  @override
  late final GeneratedColumn<String> configCode = GeneratedColumn<String>(
    'config_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configVersionMeta = const VerificationMeta(
    'configVersion',
  );
  @override
  late final GeneratedColumn<int> configVersion = GeneratedColumn<int>(
    'config_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _licenseCategoryMeta = const VerificationMeta(
    'licenseCategory',
  );
  @override
  late final GeneratedColumn<String> licenseCategory = GeneratedColumn<String>(
    'license_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packVersionMeta = const VerificationMeta(
    'packVersion',
  );
  @override
  late final GeneratedColumn<int> packVersion = GeneratedColumn<int>(
    'pack_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minCorrectMeta = const VerificationMeta(
    'minCorrect',
  );
  @override
  late final GeneratedColumn<int> minCorrect = GeneratedColumn<int>(
    'min_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectMeta = const VerificationMeta(
    'incorrect',
  );
  @override
  late final GeneratedColumn<int> incorrect = GeneratedColumn<int>(
    'incorrect',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unansweredMeta = const VerificationMeta(
    'unanswered',
  );
  @override
  late final GeneratedColumn<int> unanswered = GeneratedColumn<int>(
    'unanswered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<bool> passed = GeneratedColumn<bool>(
    'passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("passed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _endReasonMeta = const VerificationMeta(
    'endReason',
  );
  @override
  late final GeneratedColumn<String> endReason = GeneratedColumn<String>(
    'end_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedSecMeta = const VerificationMeta(
    'elapsedSec',
  );
  @override
  late final GeneratedColumn<int> elapsedSec = GeneratedColumn<int>(
    'elapsed_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<int> syncState = GeneratedColumn<int>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    configCode,
    configVersion,
    licenseCategory,
    packVersion,
    questionCount,
    minCorrect,
    correct,
    incorrect,
    unanswered,
    passed,
    endReason,
    elapsedSec,
    startedAt,
    finishedAt,
    syncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exam_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExamSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('config_code')) {
      context.handle(
        _configCodeMeta,
        configCode.isAcceptableOrUnknown(data['config_code']!, _configCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_configCodeMeta);
    }
    if (data.containsKey('config_version')) {
      context.handle(
        _configVersionMeta,
        configVersion.isAcceptableOrUnknown(
          data['config_version']!,
          _configVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_configVersionMeta);
    }
    if (data.containsKey('license_category')) {
      context.handle(
        _licenseCategoryMeta,
        licenseCategory.isAcceptableOrUnknown(
          data['license_category']!,
          _licenseCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licenseCategoryMeta);
    }
    if (data.containsKey('pack_version')) {
      context.handle(
        _packVersionMeta,
        packVersion.isAcceptableOrUnknown(
          data['pack_version']!,
          _packVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packVersionMeta);
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('min_correct')) {
      context.handle(
        _minCorrectMeta,
        minCorrect.isAcceptableOrUnknown(data['min_correct']!, _minCorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_minCorrectMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('incorrect')) {
      context.handle(
        _incorrectMeta,
        incorrect.isAcceptableOrUnknown(data['incorrect']!, _incorrectMeta),
      );
    } else if (isInserting) {
      context.missing(_incorrectMeta);
    }
    if (data.containsKey('unanswered')) {
      context.handle(
        _unansweredMeta,
        unanswered.isAcceptableOrUnknown(data['unanswered']!, _unansweredMeta),
      );
    } else if (isInserting) {
      context.missing(_unansweredMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    } else if (isInserting) {
      context.missing(_passedMeta);
    }
    if (data.containsKey('end_reason')) {
      context.handle(
        _endReasonMeta,
        endReason.isAcceptableOrUnknown(data['end_reason']!, _endReasonMeta),
      );
    } else if (isInserting) {
      context.missing(_endReasonMeta);
    }
    if (data.containsKey('elapsed_sec')) {
      context.handle(
        _elapsedSecMeta,
        elapsedSec.isAcceptableOrUnknown(data['elapsed_sec']!, _elapsedSecMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedSecMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_finishedAtMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExamSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExamSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      configCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_code'],
      )!,
      configVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}config_version'],
      )!,
      licenseCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}license_category'],
      )!,
      packVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pack_version'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      minCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_correct'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      incorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect'],
      )!,
      unanswered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unanswered'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}passed'],
      )!,
      endReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_reason'],
      )!,
      elapsedSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_sec'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sync_state'],
      )!,
    );
  }

  @override
  $ExamSessionsTable createAlias(String alias) {
    return $ExamSessionsTable(attachedDatabase, alias);
  }
}

class ExamSession extends DataClass implements Insertable<ExamSession> {
  final String id;
  final String configCode;
  final int configVersion;
  final String licenseCategory;
  final int packVersion;
  final int questionCount;
  final int minCorrect;
  final int correct;
  final int incorrect;
  final int unanswered;
  final bool passed;

  /// `submitted` or `timeUp`.
  final String endReason;
  final int elapsedSec;
  final DateTime startedAt;
  final DateTime finishedAt;

  /// Outbox state, as in [Attempts.syncState].
  final int syncState;
  const ExamSession({
    required this.id,
    required this.configCode,
    required this.configVersion,
    required this.licenseCategory,
    required this.packVersion,
    required this.questionCount,
    required this.minCorrect,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.passed,
    required this.endReason,
    required this.elapsedSec,
    required this.startedAt,
    required this.finishedAt,
    required this.syncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['config_code'] = Variable<String>(configCode);
    map['config_version'] = Variable<int>(configVersion);
    map['license_category'] = Variable<String>(licenseCategory);
    map['pack_version'] = Variable<int>(packVersion);
    map['question_count'] = Variable<int>(questionCount);
    map['min_correct'] = Variable<int>(minCorrect);
    map['correct'] = Variable<int>(correct);
    map['incorrect'] = Variable<int>(incorrect);
    map['unanswered'] = Variable<int>(unanswered);
    map['passed'] = Variable<bool>(passed);
    map['end_reason'] = Variable<String>(endReason);
    map['elapsed_sec'] = Variable<int>(elapsedSec);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['finished_at'] = Variable<DateTime>(finishedAt);
    map['sync_state'] = Variable<int>(syncState);
    return map;
  }

  ExamSessionsCompanion toCompanion(bool nullToAbsent) {
    return ExamSessionsCompanion(
      id: Value(id),
      configCode: Value(configCode),
      configVersion: Value(configVersion),
      licenseCategory: Value(licenseCategory),
      packVersion: Value(packVersion),
      questionCount: Value(questionCount),
      minCorrect: Value(minCorrect),
      correct: Value(correct),
      incorrect: Value(incorrect),
      unanswered: Value(unanswered),
      passed: Value(passed),
      endReason: Value(endReason),
      elapsedSec: Value(elapsedSec),
      startedAt: Value(startedAt),
      finishedAt: Value(finishedAt),
      syncState: Value(syncState),
    );
  }

  factory ExamSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExamSession(
      id: serializer.fromJson<String>(json['id']),
      configCode: serializer.fromJson<String>(json['configCode']),
      configVersion: serializer.fromJson<int>(json['configVersion']),
      licenseCategory: serializer.fromJson<String>(json['licenseCategory']),
      packVersion: serializer.fromJson<int>(json['packVersion']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      minCorrect: serializer.fromJson<int>(json['minCorrect']),
      correct: serializer.fromJson<int>(json['correct']),
      incorrect: serializer.fromJson<int>(json['incorrect']),
      unanswered: serializer.fromJson<int>(json['unanswered']),
      passed: serializer.fromJson<bool>(json['passed']),
      endReason: serializer.fromJson<String>(json['endReason']),
      elapsedSec: serializer.fromJson<int>(json['elapsedSec']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime>(json['finishedAt']),
      syncState: serializer.fromJson<int>(json['syncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'configCode': serializer.toJson<String>(configCode),
      'configVersion': serializer.toJson<int>(configVersion),
      'licenseCategory': serializer.toJson<String>(licenseCategory),
      'packVersion': serializer.toJson<int>(packVersion),
      'questionCount': serializer.toJson<int>(questionCount),
      'minCorrect': serializer.toJson<int>(minCorrect),
      'correct': serializer.toJson<int>(correct),
      'incorrect': serializer.toJson<int>(incorrect),
      'unanswered': serializer.toJson<int>(unanswered),
      'passed': serializer.toJson<bool>(passed),
      'endReason': serializer.toJson<String>(endReason),
      'elapsedSec': serializer.toJson<int>(elapsedSec),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime>(finishedAt),
      'syncState': serializer.toJson<int>(syncState),
    };
  }

  ExamSession copyWith({
    String? id,
    String? configCode,
    int? configVersion,
    String? licenseCategory,
    int? packVersion,
    int? questionCount,
    int? minCorrect,
    int? correct,
    int? incorrect,
    int? unanswered,
    bool? passed,
    String? endReason,
    int? elapsedSec,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? syncState,
  }) => ExamSession(
    id: id ?? this.id,
    configCode: configCode ?? this.configCode,
    configVersion: configVersion ?? this.configVersion,
    licenseCategory: licenseCategory ?? this.licenseCategory,
    packVersion: packVersion ?? this.packVersion,
    questionCount: questionCount ?? this.questionCount,
    minCorrect: minCorrect ?? this.minCorrect,
    correct: correct ?? this.correct,
    incorrect: incorrect ?? this.incorrect,
    unanswered: unanswered ?? this.unanswered,
    passed: passed ?? this.passed,
    endReason: endReason ?? this.endReason,
    elapsedSec: elapsedSec ?? this.elapsedSec,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt ?? this.finishedAt,
    syncState: syncState ?? this.syncState,
  );
  ExamSession copyWithCompanion(ExamSessionsCompanion data) {
    return ExamSession(
      id: data.id.present ? data.id.value : this.id,
      configCode: data.configCode.present
          ? data.configCode.value
          : this.configCode,
      configVersion: data.configVersion.present
          ? data.configVersion.value
          : this.configVersion,
      licenseCategory: data.licenseCategory.present
          ? data.licenseCategory.value
          : this.licenseCategory,
      packVersion: data.packVersion.present
          ? data.packVersion.value
          : this.packVersion,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      minCorrect: data.minCorrect.present
          ? data.minCorrect.value
          : this.minCorrect,
      correct: data.correct.present ? data.correct.value : this.correct,
      incorrect: data.incorrect.present ? data.incorrect.value : this.incorrect,
      unanswered: data.unanswered.present
          ? data.unanswered.value
          : this.unanswered,
      passed: data.passed.present ? data.passed.value : this.passed,
      endReason: data.endReason.present ? data.endReason.value : this.endReason,
      elapsedSec: data.elapsedSec.present
          ? data.elapsedSec.value
          : this.elapsedSec,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExamSession(')
          ..write('id: $id, ')
          ..write('configCode: $configCode, ')
          ..write('configVersion: $configVersion, ')
          ..write('licenseCategory: $licenseCategory, ')
          ..write('packVersion: $packVersion, ')
          ..write('questionCount: $questionCount, ')
          ..write('minCorrect: $minCorrect, ')
          ..write('correct: $correct, ')
          ..write('incorrect: $incorrect, ')
          ..write('unanswered: $unanswered, ')
          ..write('passed: $passed, ')
          ..write('endReason: $endReason, ')
          ..write('elapsedSec: $elapsedSec, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('syncState: $syncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    configCode,
    configVersion,
    licenseCategory,
    packVersion,
    questionCount,
    minCorrect,
    correct,
    incorrect,
    unanswered,
    passed,
    endReason,
    elapsedSec,
    startedAt,
    finishedAt,
    syncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExamSession &&
          other.id == this.id &&
          other.configCode == this.configCode &&
          other.configVersion == this.configVersion &&
          other.licenseCategory == this.licenseCategory &&
          other.packVersion == this.packVersion &&
          other.questionCount == this.questionCount &&
          other.minCorrect == this.minCorrect &&
          other.correct == this.correct &&
          other.incorrect == this.incorrect &&
          other.unanswered == this.unanswered &&
          other.passed == this.passed &&
          other.endReason == this.endReason &&
          other.elapsedSec == this.elapsedSec &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.syncState == this.syncState);
}

class ExamSessionsCompanion extends UpdateCompanion<ExamSession> {
  final Value<String> id;
  final Value<String> configCode;
  final Value<int> configVersion;
  final Value<String> licenseCategory;
  final Value<int> packVersion;
  final Value<int> questionCount;
  final Value<int> minCorrect;
  final Value<int> correct;
  final Value<int> incorrect;
  final Value<int> unanswered;
  final Value<bool> passed;
  final Value<String> endReason;
  final Value<int> elapsedSec;
  final Value<DateTime> startedAt;
  final Value<DateTime> finishedAt;
  final Value<int> syncState;
  final Value<int> rowid;
  const ExamSessionsCompanion({
    this.id = const Value.absent(),
    this.configCode = const Value.absent(),
    this.configVersion = const Value.absent(),
    this.licenseCategory = const Value.absent(),
    this.packVersion = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.minCorrect = const Value.absent(),
    this.correct = const Value.absent(),
    this.incorrect = const Value.absent(),
    this.unanswered = const Value.absent(),
    this.passed = const Value.absent(),
    this.endReason = const Value.absent(),
    this.elapsedSec = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExamSessionsCompanion.insert({
    required String id,
    required String configCode,
    required int configVersion,
    required String licenseCategory,
    required int packVersion,
    required int questionCount,
    required int minCorrect,
    required int correct,
    required int incorrect,
    required int unanswered,
    required bool passed,
    required String endReason,
    required int elapsedSec,
    required DateTime startedAt,
    required DateTime finishedAt,
    this.syncState = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       configCode = Value(configCode),
       configVersion = Value(configVersion),
       licenseCategory = Value(licenseCategory),
       packVersion = Value(packVersion),
       questionCount = Value(questionCount),
       minCorrect = Value(minCorrect),
       correct = Value(correct),
       incorrect = Value(incorrect),
       unanswered = Value(unanswered),
       passed = Value(passed),
       endReason = Value(endReason),
       elapsedSec = Value(elapsedSec),
       startedAt = Value(startedAt),
       finishedAt = Value(finishedAt);
  static Insertable<ExamSession> custom({
    Expression<String>? id,
    Expression<String>? configCode,
    Expression<int>? configVersion,
    Expression<String>? licenseCategory,
    Expression<int>? packVersion,
    Expression<int>? questionCount,
    Expression<int>? minCorrect,
    Expression<int>? correct,
    Expression<int>? incorrect,
    Expression<int>? unanswered,
    Expression<bool>? passed,
    Expression<String>? endReason,
    Expression<int>? elapsedSec,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? syncState,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (configCode != null) 'config_code': configCode,
      if (configVersion != null) 'config_version': configVersion,
      if (licenseCategory != null) 'license_category': licenseCategory,
      if (packVersion != null) 'pack_version': packVersion,
      if (questionCount != null) 'question_count': questionCount,
      if (minCorrect != null) 'min_correct': minCorrect,
      if (correct != null) 'correct': correct,
      if (incorrect != null) 'incorrect': incorrect,
      if (unanswered != null) 'unanswered': unanswered,
      if (passed != null) 'passed': passed,
      if (endReason != null) 'end_reason': endReason,
      if (elapsedSec != null) 'elapsed_sec': elapsedSec,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (syncState != null) 'sync_state': syncState,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExamSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? configCode,
    Value<int>? configVersion,
    Value<String>? licenseCategory,
    Value<int>? packVersion,
    Value<int>? questionCount,
    Value<int>? minCorrect,
    Value<int>? correct,
    Value<int>? incorrect,
    Value<int>? unanswered,
    Value<bool>? passed,
    Value<String>? endReason,
    Value<int>? elapsedSec,
    Value<DateTime>? startedAt,
    Value<DateTime>? finishedAt,
    Value<int>? syncState,
    Value<int>? rowid,
  }) {
    return ExamSessionsCompanion(
      id: id ?? this.id,
      configCode: configCode ?? this.configCode,
      configVersion: configVersion ?? this.configVersion,
      licenseCategory: licenseCategory ?? this.licenseCategory,
      packVersion: packVersion ?? this.packVersion,
      questionCount: questionCount ?? this.questionCount,
      minCorrect: minCorrect ?? this.minCorrect,
      correct: correct ?? this.correct,
      incorrect: incorrect ?? this.incorrect,
      unanswered: unanswered ?? this.unanswered,
      passed: passed ?? this.passed,
      endReason: endReason ?? this.endReason,
      elapsedSec: elapsedSec ?? this.elapsedSec,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      syncState: syncState ?? this.syncState,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (configCode.present) {
      map['config_code'] = Variable<String>(configCode.value);
    }
    if (configVersion.present) {
      map['config_version'] = Variable<int>(configVersion.value);
    }
    if (licenseCategory.present) {
      map['license_category'] = Variable<String>(licenseCategory.value);
    }
    if (packVersion.present) {
      map['pack_version'] = Variable<int>(packVersion.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (minCorrect.present) {
      map['min_correct'] = Variable<int>(minCorrect.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (incorrect.present) {
      map['incorrect'] = Variable<int>(incorrect.value);
    }
    if (unanswered.present) {
      map['unanswered'] = Variable<int>(unanswered.value);
    }
    if (passed.present) {
      map['passed'] = Variable<bool>(passed.value);
    }
    if (endReason.present) {
      map['end_reason'] = Variable<String>(endReason.value);
    }
    if (elapsedSec.present) {
      map['elapsed_sec'] = Variable<int>(elapsedSec.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<int>(syncState.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExamSessionsCompanion(')
          ..write('id: $id, ')
          ..write('configCode: $configCode, ')
          ..write('configVersion: $configVersion, ')
          ..write('licenseCategory: $licenseCategory, ')
          ..write('packVersion: $packVersion, ')
          ..write('questionCount: $questionCount, ')
          ..write('minCorrect: $minCorrect, ')
          ..write('correct: $correct, ')
          ..write('incorrect: $incorrect, ')
          ..write('unanswered: $unanswered, ')
          ..write('passed: $passed, ')
          ..write('endReason: $endReason, ')
          ..write('elapsedSec: $elapsedSec, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('syncState: $syncState, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSettingsTable extends PendingSettings
    with TableInfo<$PendingSettingsTable, PendingSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientEventIdMeta = const VerificationMeta(
    'clientEventId',
  );
  @override
  late final GeneratedColumn<String> clientEventId = GeneratedColumn<String>(
    'client_event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    key,
    value,
    deleted,
    updatedAt,
    clientEventId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSetting> instance, {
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
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('client_event_id')) {
      context.handle(
        _clientEventIdMeta,
        clientEventId.isAcceptableOrUnknown(
          data['client_event_id']!,
          _clientEventIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEventIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  PendingSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      clientEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_event_id'],
      )!,
    );
  }

  @override
  $PendingSettingsTable createAlias(String alias) {
    return $PendingSettingsTable(attachedDatabase, alias);
  }
}

class PendingSetting extends DataClass implements Insertable<PendingSetting> {
  final String key;
  final String value;
  final bool deleted;
  final DateTime updatedAt;
  final String clientEventId;
  const PendingSetting({
    required this.key,
    required this.value,
    required this.deleted,
    required this.updatedAt,
    required this.clientEventId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['client_event_id'] = Variable<String>(clientEventId);
    return map;
  }

  PendingSettingsCompanion toCompanion(bool nullToAbsent) {
    return PendingSettingsCompanion(
      key: Value(key),
      value: Value(value),
      deleted: Value(deleted),
      updatedAt: Value(updatedAt),
      clientEventId: Value(clientEventId),
    );
  }

  factory PendingSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      clientEventId: serializer.fromJson<String>(json['clientEventId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'deleted': serializer.toJson<bool>(deleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'clientEventId': serializer.toJson<String>(clientEventId),
    };
  }

  PendingSetting copyWith({
    String? key,
    String? value,
    bool? deleted,
    DateTime? updatedAt,
    String? clientEventId,
  }) => PendingSetting(
    key: key ?? this.key,
    value: value ?? this.value,
    deleted: deleted ?? this.deleted,
    updatedAt: updatedAt ?? this.updatedAt,
    clientEventId: clientEventId ?? this.clientEventId,
  );
  PendingSetting copyWithCompanion(PendingSettingsCompanion data) {
    return PendingSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      clientEventId: data.clientEventId.present
          ? data.clientEventId.value
          : this.clientEventId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSetting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('clientEventId: $clientEventId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(key, value, deleted, updatedAt, clientEventId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSetting &&
          other.key == this.key &&
          other.value == this.value &&
          other.deleted == this.deleted &&
          other.updatedAt == this.updatedAt &&
          other.clientEventId == this.clientEventId);
}

class PendingSettingsCompanion extends UpdateCompanion<PendingSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<bool> deleted;
  final Value<DateTime> updatedAt;
  final Value<String> clientEventId;
  final Value<int> rowid;
  const PendingSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.clientEventId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSettingsCompanion.insert({
    required String key,
    required String value,
    required bool deleted,
    required DateTime updatedAt,
    required String clientEventId,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       deleted = Value(deleted),
       updatedAt = Value(updatedAt),
       clientEventId = Value(clientEventId);
  static Insertable<PendingSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<bool>? deleted,
    Expression<DateTime>? updatedAt,
    Expression<String>? clientEventId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (deleted != null) 'deleted': deleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (clientEventId != null) 'client_event_id': clientEventId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<bool>? deleted,
    Value<DateTime>? updatedAt,
    Value<String>? clientEventId,
    Value<int>? rowid,
  }) {
    return PendingSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
      clientEventId: clientEventId ?? this.clientEventId,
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
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (clientEventId.present) {
      map['client_event_id'] = Variable<String>(clientEventId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('clientEventId: $clientEventId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiCacheTable extends AiCache with TableInfo<$AiCacheTable, AiCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cacheKey, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  AiCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiCacheData(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $AiCacheTable createAlias(String alias) {
    return $AiCacheTable(attachedDatabase, alias);
  }
}

class AiCacheData extends DataClass implements Insertable<AiCacheData> {
  final String cacheKey;
  final String payload;
  final DateTime fetchedAt;
  const AiCacheData({
    required this.cacheKey,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  AiCacheCompanion toCompanion(bool nullToAbsent) {
    return AiCacheCompanion(
      cacheKey: Value(cacheKey),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AiCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiCacheData(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AiCacheData copyWith({
    String? cacheKey,
    String? payload,
    DateTime? fetchedAt,
  }) => AiCacheData(
    cacheKey: cacheKey ?? this.cacheKey,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AiCacheData copyWithCompanion(AiCacheCompanion data) {
    return AiCacheData(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheData(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiCacheData &&
          other.cacheKey == this.cacheKey &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class AiCacheCompanion extends UpdateCompanion<AiCacheData> {
  final Value<String> cacheKey;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const AiCacheCompanion({
    this.cacheKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiCacheCompanion.insert({
    required String cacheKey,
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<AiCacheData> custom({
    Expression<String>? cacheKey,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiCacheCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? payload,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return AiCacheCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiCacheCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KeyValuesTable keyValues = $KeyValuesTable(this);
  late final $AttemptsTable attempts = $AttemptsTable(this);
  late final $ExamSessionsTable examSessions = $ExamSessionsTable(this);
  late final $PendingSettingsTable pendingSettings = $PendingSettingsTable(
    this,
  );
  late final $AiCacheTable aiCache = $AiCacheTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    keyValues,
    attempts,
    examSessions,
    pendingSettings,
    aiCache,
  ];
}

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
typedef $$AttemptsTableCreateCompanionBuilder = AttemptsCompanion Function({
  required String clientEventId,
  required String sessionId,
  required String mode,
  required String sourceId,
  required String questionId,
  required String revisionId,
  required String topicId,
  required String selectedOptionId,
  required bool isCorrect,
  required int packVersion,
  required int responseMs,
  required DateTime answeredAt,
  Value<int> syncState,
  Value<int> rowid,
});
typedef $$AttemptsTableUpdateCompanionBuilder = AttemptsCompanion Function({
  Value<String> clientEventId,
  Value<String> sessionId,
  Value<String> mode,
  Value<String> sourceId,
  Value<String> questionId,
  Value<String> revisionId,
  Value<String> topicId,
  Value<String> selectedOptionId,
  Value<bool> isCorrect,
  Value<int> packVersion,
  Value<int> responseMs,
  Value<DateTime> answeredAt,
  Value<int> syncState,
  Value<int> rowid,
});

class $$AttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrect => $composableBuilder(
    column: $table.isCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsTable> {
  $$AttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get revisionId => $composableBuilder(
    column: $table.revisionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get selectedOptionId => $composableBuilder(
    column: $table.selectedOptionId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrect =>
      $composableBuilder(column: $table.isCorrect, builder: (column) => column);

  GeneratedColumn<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get responseMs => $composableBuilder(
    column: $table.responseMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$AttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsTable,
          Attempt,
          $$AttemptsTableFilterComposer,
          $$AttemptsTableOrderingComposer,
          $$AttemptsTableAnnotationComposer,
          $$AttemptsTableCreateCompanionBuilder,
          $$AttemptsTableUpdateCompanionBuilder,
          (Attempt, BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>),
          Attempt,
          PrefetchHooks Function()
        > {
  $$AttemptsTableTableManager(_$AppDatabase db, $AttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientEventId = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String> revisionId = const Value.absent(),
                Value<String> topicId = const Value.absent(),
                Value<String> selectedOptionId = const Value.absent(),
                Value<bool> isCorrect = const Value.absent(),
                Value<int> packVersion = const Value.absent(),
                Value<int> responseMs = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<int> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptsCompanion(
                clientEventId: clientEventId,
                sessionId: sessionId,
                mode: mode,
                sourceId: sourceId,
                questionId: questionId,
                revisionId: revisionId,
                topicId: topicId,
                selectedOptionId: selectedOptionId,
                isCorrect: isCorrect,
                packVersion: packVersion,
                responseMs: responseMs,
                answeredAt: answeredAt,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientEventId,
                required String sessionId,
                required String mode,
                required String sourceId,
                required String questionId,
                required String revisionId,
                required String topicId,
                required String selectedOptionId,
                required bool isCorrect,
                required int packVersion,
                required int responseMs,
                required DateTime answeredAt,
                Value<int> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptsCompanion.insert(
                clientEventId: clientEventId,
                sessionId: sessionId,
                mode: mode,
                sourceId: sourceId,
                questionId: questionId,
                revisionId: revisionId,
                topicId: topicId,
                selectedOptionId: selectedOptionId,
                isCorrect: isCorrect,
                packVersion: packVersion,
                responseMs: responseMs,
                answeredAt: answeredAt,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsTable, Attempt>(table),
                  BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>(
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

typedef $$AttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsTable,
      Attempt,
      $$AttemptsTableFilterComposer,
      $$AttemptsTableOrderingComposer,
      $$AttemptsTableAnnotationComposer,
      $$AttemptsTableCreateCompanionBuilder,
      $$AttemptsTableUpdateCompanionBuilder,
      (Attempt, BaseReferences<_$AppDatabase, $AttemptsTable, Attempt>),
      Attempt,
      PrefetchHooks Function()
    >;
typedef $$ExamSessionsTableCreateCompanionBuilder =
    ExamSessionsCompanion Function({
      required String id,
      required String configCode,
      required int configVersion,
      required String licenseCategory,
      required int packVersion,
      required int questionCount,
      required int minCorrect,
      required int correct,
      required int incorrect,
      required int unanswered,
      required bool passed,
      required String endReason,
      required int elapsedSec,
      required DateTime startedAt,
      required DateTime finishedAt,
      Value<int> syncState,
      Value<int> rowid,
    });
typedef $$ExamSessionsTableUpdateCompanionBuilder =
    ExamSessionsCompanion Function({
      Value<String> id,
      Value<String> configCode,
      Value<int> configVersion,
      Value<String> licenseCategory,
      Value<int> packVersion,
      Value<int> questionCount,
      Value<int> minCorrect,
      Value<int> correct,
      Value<int> incorrect,
      Value<int> unanswered,
      Value<bool> passed,
      Value<String> endReason,
      Value<int> elapsedSec,
      Value<DateTime> startedAt,
      Value<DateTime> finishedAt,
      Value<int> syncState,
      Value<int> rowid,
    });

class $$ExamSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configCode => $composableBuilder(
    column: $table.configCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenseCategory => $composableBuilder(
    column: $table.licenseCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minCorrect => $composableBuilder(
    column: $table.minCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrect => $composableBuilder(
    column: $table.incorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedSec => $composableBuilder(
    column: $table.elapsedSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExamSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configCode => $composableBuilder(
    column: $table.configCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenseCategory => $composableBuilder(
    column: $table.licenseCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minCorrect => $composableBuilder(
    column: $table.minCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrect => $composableBuilder(
    column: $table.incorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedSec => $composableBuilder(
    column: $table.elapsedSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExamSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExamSessionsTable> {
  $$ExamSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get configCode => $composableBuilder(
    column: $table.configCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get configVersion => $composableBuilder(
    column: $table.configVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get licenseCategory => $composableBuilder(
    column: $table.licenseCategory,
    builder: (column) => column,
  );

  GeneratedColumn<int> get packVersion => $composableBuilder(
    column: $table.packVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minCorrect => $composableBuilder(
    column: $table.minCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<int> get incorrect =>
      $composableBuilder(column: $table.incorrect, builder: (column) => column);

  GeneratedColumn<int> get unanswered => $composableBuilder(
    column: $table.unanswered,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<String> get endReason =>
      $composableBuilder(column: $table.endReason, builder: (column) => column);

  GeneratedColumn<int> get elapsedSec => $composableBuilder(
    column: $table.elapsedSec,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);
}

class $$ExamSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExamSessionsTable,
          ExamSession,
          $$ExamSessionsTableFilterComposer,
          $$ExamSessionsTableOrderingComposer,
          $$ExamSessionsTableAnnotationComposer,
          $$ExamSessionsTableCreateCompanionBuilder,
          $$ExamSessionsTableUpdateCompanionBuilder,
          (
            ExamSession,
            BaseReferences<_$AppDatabase, $ExamSessionsTable, ExamSession>,
          ),
          ExamSession,
          PrefetchHooks Function()
        > {
  $$ExamSessionsTableTableManager(_$AppDatabase db, $ExamSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExamSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExamSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExamSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> configCode = const Value.absent(),
                Value<int> configVersion = const Value.absent(),
                Value<String> licenseCategory = const Value.absent(),
                Value<int> packVersion = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<int> minCorrect = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<int> incorrect = const Value.absent(),
                Value<int> unanswered = const Value.absent(),
                Value<bool> passed = const Value.absent(),
                Value<String> endReason = const Value.absent(),
                Value<int> elapsedSec = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime> finishedAt = const Value.absent(),
                Value<int> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSessionsCompanion(
                id: id,
                configCode: configCode,
                configVersion: configVersion,
                licenseCategory: licenseCategory,
                packVersion: packVersion,
                questionCount: questionCount,
                minCorrect: minCorrect,
                correct: correct,
                incorrect: incorrect,
                unanswered: unanswered,
                passed: passed,
                endReason: endReason,
                elapsedSec: elapsedSec,
                startedAt: startedAt,
                finishedAt: finishedAt,
                syncState: syncState,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String configCode,
                required int configVersion,
                required String licenseCategory,
                required int packVersion,
                required int questionCount,
                required int minCorrect,
                required int correct,
                required int incorrect,
                required int unanswered,
                required bool passed,
                required String endReason,
                required int elapsedSec,
                required DateTime startedAt,
                required DateTime finishedAt,
                Value<int> syncState = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExamSessionsCompanion.insert(
                id: id,
                configCode: configCode,
                configVersion: configVersion,
                licenseCategory: licenseCategory,
                packVersion: packVersion,
                questionCount: questionCount,
                minCorrect: minCorrect,
                correct: correct,
                incorrect: incorrect,
                unanswered: unanswered,
                passed: passed,
                endReason: endReason,
                elapsedSec: elapsedSec,
                startedAt: startedAt,
                finishedAt: finishedAt,
                syncState: syncState,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExamSessionsTable, ExamSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExamSessionsTable,
                    ExamSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExamSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExamSessionsTable,
      ExamSession,
      $$ExamSessionsTableFilterComposer,
      $$ExamSessionsTableOrderingComposer,
      $$ExamSessionsTableAnnotationComposer,
      $$ExamSessionsTableCreateCompanionBuilder,
      $$ExamSessionsTableUpdateCompanionBuilder,
      (
        ExamSession,
        BaseReferences<_$AppDatabase, $ExamSessionsTable, ExamSession>,
      ),
      ExamSession,
      PrefetchHooks Function()
    >;
typedef $$PendingSettingsTableCreateCompanionBuilder =
    PendingSettingsCompanion Function({
      required String key,
      required String value,
      required bool deleted,
      required DateTime updatedAt,
      required String clientEventId,
      Value<int> rowid,
    });
typedef $$PendingSettingsTableUpdateCompanionBuilder =
    PendingSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<bool> deleted,
      Value<DateTime> updatedAt,
      Value<String> clientEventId,
      Value<int> rowid,
    });

class $$PendingSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSettingsTable> {
  $$PendingSettingsTableFilterComposer({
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

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSettingsTable> {
  $$PendingSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSettingsTable> {
  $$PendingSettingsTableAnnotationComposer({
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

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get clientEventId => $composableBuilder(
    column: $table.clientEventId,
    builder: (column) => column,
  );
}

class $$PendingSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingSettingsTable,
          PendingSetting,
          $$PendingSettingsTableFilterComposer,
          $$PendingSettingsTableOrderingComposer,
          $$PendingSettingsTableAnnotationComposer,
          $$PendingSettingsTableCreateCompanionBuilder,
          $$PendingSettingsTableUpdateCompanionBuilder,
          (
            PendingSetting,
            BaseReferences<
              _$AppDatabase,
              $PendingSettingsTable,
              PendingSetting
            >,
          ),
          PendingSetting,
          PrefetchHooks Function()
        > {
  $$PendingSettingsTableTableManager(
    _$AppDatabase db,
    $PendingSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> clientEventId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSettingsCompanion(
                key: key,
                value: value,
                deleted: deleted,
                updatedAt: updatedAt,
                clientEventId: clientEventId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required bool deleted,
                required DateTime updatedAt,
                required String clientEventId,
                Value<int> rowid = const Value.absent(),
              }) => PendingSettingsCompanion.insert(
                key: key,
                value: value,
                deleted: deleted,
                updatedAt: updatedAt,
                clientEventId: clientEventId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingSettingsTable, PendingSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingSettingsTable,
                    PendingSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingSettingsTable,
      PendingSetting,
      $$PendingSettingsTableFilterComposer,
      $$PendingSettingsTableOrderingComposer,
      $$PendingSettingsTableAnnotationComposer,
      $$PendingSettingsTableCreateCompanionBuilder,
      $$PendingSettingsTableUpdateCompanionBuilder,
      (
        PendingSetting,
        BaseReferences<_$AppDatabase, $PendingSettingsTable, PendingSetting>,
      ),
      PendingSetting,
      PrefetchHooks Function()
    >;
typedef $$AiCacheTableCreateCompanionBuilder = AiCacheCompanion Function({
  required String cacheKey,
  required String payload,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$AiCacheTableUpdateCompanionBuilder = AiCacheCompanion Function({
  Value<String> cacheKey,
  Value<String> payload,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$AiCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiCacheTable> {
  $$AiCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$AiCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiCacheTable,
          AiCacheData,
          $$AiCacheTableFilterComposer,
          $$AiCacheTableOrderingComposer,
          $$AiCacheTableAnnotationComposer,
          $$AiCacheTableCreateCompanionBuilder,
          $$AiCacheTableUpdateCompanionBuilder,
          (
            AiCacheData,
            BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>,
          ),
          AiCacheData,
          PrefetchHooks Function()
        > {
  $$AiCacheTableTableManager(_$AppDatabase db, $AiCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion(
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String payload,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => AiCacheCompanion.insert(
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiCacheTable, AiCacheData>(table),
                  BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>(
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

typedef $$AiCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiCacheTable,
      AiCacheData,
      $$AiCacheTableFilterComposer,
      $$AiCacheTableOrderingComposer,
      $$AiCacheTableAnnotationComposer,
      $$AiCacheTableCreateCompanionBuilder,
      $$AiCacheTableUpdateCompanionBuilder,
      (AiCacheData, BaseReferences<_$AppDatabase, $AiCacheTable, AiCacheData>),
      AiCacheData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KeyValuesTableTableManager get keyValues =>
      $$KeyValuesTableTableManager(_db, _db.keyValues);
  $$AttemptsTableTableManager get attempts =>
      $$AttemptsTableTableManager(_db, _db.attempts);
  $$ExamSessionsTableTableManager get examSessions =>
      $$ExamSessionsTableTableManager(_db, _db.examSessions);
  $$PendingSettingsTableTableManager get pendingSettings =>
      $$PendingSettingsTableTableManager(_db, _db.pendingSettings);
  $$AiCacheTableTableManager get aiCache =>
      $$AiCacheTableTableManager(_db, _db.aiCache);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $OutboxItemsTable extends OutboxItems
    with TableInfo<$OutboxItemsTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxKind>($OutboxItemsTable.$converterkind);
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OutboxItemsTable.$convertercreatedAt);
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> nextAttemptAt =
      GeneratedColumn<int>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($OutboxItemsTable.$converternextAttemptAtn);
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxState>($OutboxItemsTable.$converterstate);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    kind,
    payloadJson,
    createdAt,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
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
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      kind: $OutboxItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      createdAt: $OutboxItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: $OutboxItemsTable.$converternextAttemptAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}next_attempt_at'],
        ),
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      state: $OutboxItemsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
    );
  }

  @override
  $OutboxItemsTable createAlias(String alias) {
    return $OutboxItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxKind, String, String> $converterkind =
      const EnumNameConverter<OutboxKind>(OutboxKind.values);
  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcInstant();
  static TypeConverter<DateTime, int> $converternextAttemptAt =
      const UtcInstant();
  static TypeConverter<DateTime?, int?> $converternextAttemptAtn =
      NullAwareTypeConverter.wrap($converternextAttemptAt);
  static JsonTypeConverter2<OutboxState, String, String> $converterstate =
      const EnumNameConverter<OutboxState>(OutboxState.values);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  /// A UUID made on the phone.
  final String id;

  /// The account that recorded it; only that account ever sends it.
  final String accountId;
  final OutboxKind kind;

  /// The request, as JSON (see `OutboxKind`).
  final String payloadJson;

  /// When it was queued, unique and increasing: the order it is sent in.
  final DateTime createdAt;

  /// Failed attempts so far, for the backoff.
  final int attempts;

  /// Not to be sent before then; null when it may go now.
  final DateTime? nextAttemptAt;

  /// The API error code of the last failed attempt, if any.
  final String? lastErrorCode;
  final OutboxState state;
  const OutboxRow({
    required this.id,
    required this.accountId,
    required this.kind,
    required this.payloadJson,
    required this.createdAt,
    required this.attempts,
    this.nextAttemptAt,
    this.lastErrorCode,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    {
      map['kind'] = Variable<String>(
        $OutboxItemsTable.$converterkind.toSql(kind),
      );
    }
    map['payload_json'] = Variable<String>(payloadJson);
    {
      map['created_at'] = Variable<int>(
        $OutboxItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<int>(
        $OutboxItemsTable.$converternextAttemptAtn.toSql(nextAttemptAt),
      );
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    {
      map['state'] = Variable<String>(
        $OutboxItemsTable.$converterstate.toSql(state),
      );
    }
    return map;
  }

  OutboxItemsCompanion toCompanion(bool nullToAbsent) {
    return OutboxItemsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      kind: Value(kind),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      state: Value(state),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      kind: $OutboxItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      state: $OutboxItemsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'kind': serializer.toJson<String>(
        $OutboxItemsTable.$converterkind.toJson(kind),
      ),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'state': serializer.toJson<String>(
        $OutboxItemsTable.$converterstate.toJson(state),
      ),
    };
  }

  OutboxRow copyWith({
    String? id,
    String? accountId,
    OutboxKind? kind,
    String? payloadJson,
    DateTime? createdAt,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    OutboxState? state,
  }) => OutboxRow(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    kind: kind ?? this.kind,
    payloadJson: payloadJson ?? this.payloadJson,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    state: state ?? this.state,
  );
  OutboxRow copyWithCompanion(OutboxItemsCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      kind: data.kind.present ? data.kind.value : this.kind,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    kind,
    payloadJson,
    createdAt,
    attempts,
    nextAttemptAt,
    lastErrorCode,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.kind == this.kind &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastErrorCode == this.lastErrorCode &&
          other.state == this.state);
}

class OutboxItemsCompanion extends UpdateCompanion<OutboxRow> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<OutboxKind> kind;
  final Value<String> payloadJson;
  final Value<DateTime> createdAt;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> lastErrorCode;
  final Value<OutboxState> state;
  final Value<int> rowid;
  const OutboxItemsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.kind = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxItemsCompanion.insert({
    required String id,
    required String accountId,
    required OutboxKind kind,
    required String payloadJson,
    required DateTime createdAt,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    required OutboxState state,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       kind = Value(kind),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt),
       state = Value(state);
  static Insertable<OutboxRow> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<String>? kind,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<int>? attempts,
    Expression<int>? nextAttemptAt,
    Expression<String>? lastErrorCode,
    Expression<String>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (kind != null) 'kind': kind,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<OutboxKind>? kind,
    Value<String>? payloadJson,
    Value<DateTime>? createdAt,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<String?>? lastErrorCode,
    Value<OutboxState>? state,
    Value<int>? rowid,
  }) {
    return OutboxItemsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      kind: kind ?? this.kind,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $OutboxItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $OutboxItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<int>(
        $OutboxItemsTable.$converternextAttemptAtn.toSql(nextAttemptAt.value),
      );
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $OutboxItemsTable.$converterstate.toSql(state.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItemsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('kind: $kind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedStudentsTable extends CachedStudents
    with TableInfo<$CachedStudentsTable, CachedStudentsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedStudentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _circleIdMeta = const VerificationMeta(
    'circleId',
  );
  @override
  late final GeneratedColumn<String> circleId = GeneratedColumn<String>(
    'circle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentsJsonMeta = const VerificationMeta(
    'studentsJson',
  );
  @override
  late final GeneratedColumn<String> studentsJson = GeneratedColumn<String>(
    'students_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fetchedAt =
      GeneratedColumn<int>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CachedStudentsTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    circleId,
    studentsJson,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_students';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedStudentsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('circle_id')) {
      context.handle(
        _circleIdMeta,
        circleId.isAcceptableOrUnknown(data['circle_id']!, _circleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_circleIdMeta);
    }
    if (data.containsKey('students_json')) {
      context.handle(
        _studentsJsonMeta,
        studentsJson.isAcceptableOrUnknown(
          data['students_json']!,
          _studentsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, circleId};
  @override
  CachedStudentsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedStudentsRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      circleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}circle_id'],
      )!,
      studentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}students_json'],
      )!,
      fetchedAt: $CachedStudentsTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $CachedStudentsTable createAlias(String alias) {
    return $CachedStudentsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterfetchedAt = const UtcInstant();
}

class CachedStudentsRow extends DataClass
    implements Insertable<CachedStudentsRow> {
  final String accountId;
  final String circleId;

  /// A JSON array of students (`StudentDto`), in the server's order.
  final String studentsJson;
  final DateTime fetchedAt;
  const CachedStudentsRow({
    required this.accountId,
    required this.circleId,
    required this.studentsJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['circle_id'] = Variable<String>(circleId);
    map['students_json'] = Variable<String>(studentsJson);
    {
      map['fetched_at'] = Variable<int>(
        $CachedStudentsTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  CachedStudentsCompanion toCompanion(bool nullToAbsent) {
    return CachedStudentsCompanion(
      accountId: Value(accountId),
      circleId: Value(circleId),
      studentsJson: Value(studentsJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedStudentsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedStudentsRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      circleId: serializer.fromJson<String>(json['circleId']),
      studentsJson: serializer.fromJson<String>(json['studentsJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'circleId': serializer.toJson<String>(circleId),
      'studentsJson': serializer.toJson<String>(studentsJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedStudentsRow copyWith({
    String? accountId,
    String? circleId,
    String? studentsJson,
    DateTime? fetchedAt,
  }) => CachedStudentsRow(
    accountId: accountId ?? this.accountId,
    circleId: circleId ?? this.circleId,
    studentsJson: studentsJson ?? this.studentsJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedStudentsRow copyWithCompanion(CachedStudentsCompanion data) {
    return CachedStudentsRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      circleId: data.circleId.present ? data.circleId.value : this.circleId,
      studentsJson: data.studentsJson.present
          ? data.studentsJson.value
          : this.studentsJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedStudentsRow(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('studentsJson: $studentsJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, circleId, studentsJson, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedStudentsRow &&
          other.accountId == this.accountId &&
          other.circleId == this.circleId &&
          other.studentsJson == this.studentsJson &&
          other.fetchedAt == this.fetchedAt);
}

class CachedStudentsCompanion extends UpdateCompanion<CachedStudentsRow> {
  final Value<String> accountId;
  final Value<String> circleId;
  final Value<String> studentsJson;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedStudentsCompanion({
    this.accountId = const Value.absent(),
    this.circleId = const Value.absent(),
    this.studentsJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedStudentsCompanion.insert({
    required String accountId,
    required String circleId,
    required String studentsJson,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       circleId = Value(circleId),
       studentsJson = Value(studentsJson),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedStudentsRow> custom({
    Expression<String>? accountId,
    Expression<String>? circleId,
    Expression<String>? studentsJson,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (circleId != null) 'circle_id': circleId,
      if (studentsJson != null) 'students_json': studentsJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedStudentsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? circleId,
    Value<String>? studentsJson,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedStudentsCompanion(
      accountId: accountId ?? this.accountId,
      circleId: circleId ?? this.circleId,
      studentsJson: studentsJson ?? this.studentsJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (circleId.present) {
      map['circle_id'] = Variable<String>(circleId.value);
    }
    if (studentsJson.present) {
      map['students_json'] = Variable<String>(studentsJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(
        $CachedStudentsTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedStudentsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('studentsJson: $studentsJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedProgressTable extends CachedProgress
    with TableInfo<$CachedProgressTable, CachedProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressJsonMeta = const VerificationMeta(
    'progressJson',
  );
  @override
  late final GeneratedColumn<String> progressJson = GeneratedColumn<String>(
    'progress_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fetchedAt =
      GeneratedColumn<int>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CachedProgressTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    studentId,
    progressJson,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('progress_json')) {
      context.handle(
        _progressJsonMeta,
        progressJson.isAcceptableOrUnknown(
          data['progress_json']!,
          _progressJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_progressJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, studentId};
  @override
  CachedProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedProgressRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_id'],
      )!,
      progressJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress_json'],
      )!,
      fetchedAt: $CachedProgressTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $CachedProgressTable createAlias(String alias) {
    return $CachedProgressTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterfetchedAt = const UtcInstant();
}

class CachedProgressRow extends DataClass
    implements Insertable<CachedProgressRow> {
  final String accountId;
  final String studentId;

  /// The progress (`StudentProgressDto`) as JSON.
  final String progressJson;
  final DateTime fetchedAt;
  const CachedProgressRow({
    required this.accountId,
    required this.studentId,
    required this.progressJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['student_id'] = Variable<String>(studentId);
    map['progress_json'] = Variable<String>(progressJson);
    {
      map['fetched_at'] = Variable<int>(
        $CachedProgressTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  CachedProgressCompanion toCompanion(bool nullToAbsent) {
    return CachedProgressCompanion(
      accountId: Value(accountId),
      studentId: Value(studentId),
      progressJson: Value(progressJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedProgressRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      studentId: serializer.fromJson<String>(json['studentId']),
      progressJson: serializer.fromJson<String>(json['progressJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'studentId': serializer.toJson<String>(studentId),
      'progressJson': serializer.toJson<String>(progressJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedProgressRow copyWith({
    String? accountId,
    String? studentId,
    String? progressJson,
    DateTime? fetchedAt,
  }) => CachedProgressRow(
    accountId: accountId ?? this.accountId,
    studentId: studentId ?? this.studentId,
    progressJson: progressJson ?? this.progressJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedProgressRow copyWithCompanion(CachedProgressCompanion data) {
    return CachedProgressRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      progressJson: data.progressJson.present
          ? data.progressJson.value
          : this.progressJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedProgressRow(')
          ..write('accountId: $accountId, ')
          ..write('studentId: $studentId, ')
          ..write('progressJson: $progressJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(accountId, studentId, progressJson, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedProgressRow &&
          other.accountId == this.accountId &&
          other.studentId == this.studentId &&
          other.progressJson == this.progressJson &&
          other.fetchedAt == this.fetchedAt);
}

class CachedProgressCompanion extends UpdateCompanion<CachedProgressRow> {
  final Value<String> accountId;
  final Value<String> studentId;
  final Value<String> progressJson;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedProgressCompanion({
    this.accountId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.progressJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProgressCompanion.insert({
    required String accountId,
    required String studentId,
    required String progressJson,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       studentId = Value(studentId),
       progressJson = Value(progressJson),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedProgressRow> custom({
    Expression<String>? accountId,
    Expression<String>? studentId,
    Expression<String>? progressJson,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (studentId != null) 'student_id': studentId,
      if (progressJson != null) 'progress_json': progressJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProgressCompanion copyWith({
    Value<String>? accountId,
    Value<String>? studentId,
    Value<String>? progressJson,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedProgressCompanion(
      accountId: accountId ?? this.accountId,
      studentId: studentId ?? this.studentId,
      progressJson: progressJson ?? this.progressJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (progressJson.present) {
      map['progress_json'] = Variable<String>(progressJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(
        $CachedProgressTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedProgressCompanion(')
          ..write('accountId: $accountId, ')
          ..write('studentId: $studentId, ')
          ..write('progressJson: $progressJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedRecitationsTable extends CachedRecitations
    with TableInfo<$CachedRecitationsTable, CachedRecitationsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedRecitationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<String> studentId = GeneratedColumn<String>(
    'student_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recitationsJsonMeta = const VerificationMeta(
    'recitationsJson',
  );
  @override
  late final GeneratedColumn<String> recitationsJson = GeneratedColumn<String>(
    'recitations_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fetchedAt =
      GeneratedColumn<int>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CachedRecitationsTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    studentId,
    recitationsJson,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_recitations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedRecitationsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studentIdMeta);
    }
    if (data.containsKey('recitations_json')) {
      context.handle(
        _recitationsJsonMeta,
        recitationsJson.isAcceptableOrUnknown(
          data['recitations_json']!,
          _recitationsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recitationsJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, studentId};
  @override
  CachedRecitationsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedRecitationsRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_id'],
      )!,
      recitationsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recitations_json'],
      )!,
      fetchedAt: $CachedRecitationsTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $CachedRecitationsTable createAlias(String alias) {
    return $CachedRecitationsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterfetchedAt = const UtcInstant();
}

class CachedRecitationsRow extends DataClass
    implements Insertable<CachedRecitationsRow> {
  final String accountId;
  final String studentId;

  /// A JSON array of recitations (`RecitationDto`).
  final String recitationsJson;
  final DateTime fetchedAt;
  const CachedRecitationsRow({
    required this.accountId,
    required this.studentId,
    required this.recitationsJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['student_id'] = Variable<String>(studentId);
    map['recitations_json'] = Variable<String>(recitationsJson);
    {
      map['fetched_at'] = Variable<int>(
        $CachedRecitationsTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  CachedRecitationsCompanion toCompanion(bool nullToAbsent) {
    return CachedRecitationsCompanion(
      accountId: Value(accountId),
      studentId: Value(studentId),
      recitationsJson: Value(recitationsJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedRecitationsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedRecitationsRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      studentId: serializer.fromJson<String>(json['studentId']),
      recitationsJson: serializer.fromJson<String>(json['recitationsJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'studentId': serializer.toJson<String>(studentId),
      'recitationsJson': serializer.toJson<String>(recitationsJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedRecitationsRow copyWith({
    String? accountId,
    String? studentId,
    String? recitationsJson,
    DateTime? fetchedAt,
  }) => CachedRecitationsRow(
    accountId: accountId ?? this.accountId,
    studentId: studentId ?? this.studentId,
    recitationsJson: recitationsJson ?? this.recitationsJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedRecitationsRow copyWithCompanion(CachedRecitationsCompanion data) {
    return CachedRecitationsRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      recitationsJson: data.recitationsJson.present
          ? data.recitationsJson.value
          : this.recitationsJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedRecitationsRow(')
          ..write('accountId: $accountId, ')
          ..write('studentId: $studentId, ')
          ..write('recitationsJson: $recitationsJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(accountId, studentId, recitationsJson, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedRecitationsRow &&
          other.accountId == this.accountId &&
          other.studentId == this.studentId &&
          other.recitationsJson == this.recitationsJson &&
          other.fetchedAt == this.fetchedAt);
}

class CachedRecitationsCompanion extends UpdateCompanion<CachedRecitationsRow> {
  final Value<String> accountId;
  final Value<String> studentId;
  final Value<String> recitationsJson;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedRecitationsCompanion({
    this.accountId = const Value.absent(),
    this.studentId = const Value.absent(),
    this.recitationsJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedRecitationsCompanion.insert({
    required String accountId,
    required String studentId,
    required String recitationsJson,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       studentId = Value(studentId),
       recitationsJson = Value(recitationsJson),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedRecitationsRow> custom({
    Expression<String>? accountId,
    Expression<String>? studentId,
    Expression<String>? recitationsJson,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (studentId != null) 'student_id': studentId,
      if (recitationsJson != null) 'recitations_json': recitationsJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedRecitationsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? studentId,
    Value<String>? recitationsJson,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedRecitationsCompanion(
      accountId: accountId ?? this.accountId,
      studentId: studentId ?? this.studentId,
      recitationsJson: recitationsJson ?? this.recitationsJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<String>(studentId.value);
    }
    if (recitationsJson.present) {
      map['recitations_json'] = Variable<String>(recitationsJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(
        $CachedRecitationsTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedRecitationsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('studentId: $studentId, ')
          ..write('recitationsJson: $recitationsJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSessionsTable extends CachedSessions
    with TableInfo<$CachedSessionsTable, CachedSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _circleIdMeta = const VerificationMeta(
    'circleId',
  );
  @override
  late final GeneratedColumn<String> circleId = GeneratedColumn<String>(
    'circle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sheetJsonMeta = const VerificationMeta(
    'sheetJson',
  );
  @override
  late final GeneratedColumn<String> sheetJson = GeneratedColumn<String>(
    'sheet_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> fetchedAt =
      GeneratedColumn<int>(
        'fetched_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CachedSessionsTable.$converterfetchedAt);
  @override
  List<GeneratedColumn> get $columns => [
    accountId,
    circleId,
    date,
    sheetJson,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('circle_id')) {
      context.handle(
        _circleIdMeta,
        circleId.isAcceptableOrUnknown(data['circle_id']!, _circleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_circleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('sheet_json')) {
      context.handle(
        _sheetJsonMeta,
        sheetJson.isAcceptableOrUnknown(data['sheet_json']!, _sheetJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sheetJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, circleId, date};
  @override
  CachedSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSessionRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      circleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}circle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      sheetJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sheet_json'],
      )!,
      fetchedAt: $CachedSessionsTable.$converterfetchedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fetched_at'],
        )!,
      ),
    );
  }

  @override
  $CachedSessionsTable createAlias(String alias) {
    return $CachedSessionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterfetchedAt = const UtcInstant();
}

class CachedSessionRow extends DataClass
    implements Insertable<CachedSessionRow> {
  final String accountId;
  final String circleId;

  /// The session date, `YYYY-MM-DD` in Asia/Damascus.
  final String date;

  /// The sheet (`TodaySessionResponseDto`) as JSON.
  final String sheetJson;
  final DateTime fetchedAt;
  const CachedSessionRow({
    required this.accountId,
    required this.circleId,
    required this.date,
    required this.sheetJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['circle_id'] = Variable<String>(circleId);
    map['date'] = Variable<String>(date);
    map['sheet_json'] = Variable<String>(sheetJson);
    {
      map['fetched_at'] = Variable<int>(
        $CachedSessionsTable.$converterfetchedAt.toSql(fetchedAt),
      );
    }
    return map;
  }

  CachedSessionsCompanion toCompanion(bool nullToAbsent) {
    return CachedSessionsCompanion(
      accountId: Value(accountId),
      circleId: Value(circleId),
      date: Value(date),
      sheetJson: Value(sheetJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSessionRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      circleId: serializer.fromJson<String>(json['circleId']),
      date: serializer.fromJson<String>(json['date']),
      sheetJson: serializer.fromJson<String>(json['sheetJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'circleId': serializer.toJson<String>(circleId),
      'date': serializer.toJson<String>(date),
      'sheetJson': serializer.toJson<String>(sheetJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedSessionRow copyWith({
    String? accountId,
    String? circleId,
    String? date,
    String? sheetJson,
    DateTime? fetchedAt,
  }) => CachedSessionRow(
    accountId: accountId ?? this.accountId,
    circleId: circleId ?? this.circleId,
    date: date ?? this.date,
    sheetJson: sheetJson ?? this.sheetJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedSessionRow copyWithCompanion(CachedSessionsCompanion data) {
    return CachedSessionRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      circleId: data.circleId.present ? data.circleId.value : this.circleId,
      date: data.date.present ? data.date.value : this.date,
      sheetJson: data.sheetJson.present ? data.sheetJson.value : this.sheetJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSessionRow(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('date: $date, ')
          ..write('sheetJson: $sheetJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(accountId, circleId, date, sheetJson, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSessionRow &&
          other.accountId == this.accountId &&
          other.circleId == this.circleId &&
          other.date == this.date &&
          other.sheetJson == this.sheetJson &&
          other.fetchedAt == this.fetchedAt);
}

class CachedSessionsCompanion extends UpdateCompanion<CachedSessionRow> {
  final Value<String> accountId;
  final Value<String> circleId;
  final Value<String> date;
  final Value<String> sheetJson;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedSessionsCompanion({
    this.accountId = const Value.absent(),
    this.circleId = const Value.absent(),
    this.date = const Value.absent(),
    this.sheetJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSessionsCompanion.insert({
    required String accountId,
    required String circleId,
    required String date,
    required String sheetJson,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       circleId = Value(circleId),
       date = Value(date),
       sheetJson = Value(sheetJson),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedSessionRow> custom({
    Expression<String>? accountId,
    Expression<String>? circleId,
    Expression<String>? date,
    Expression<String>? sheetJson,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (circleId != null) 'circle_id': circleId,
      if (date != null) 'date': date,
      if (sheetJson != null) 'sheet_json': sheetJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSessionsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? circleId,
    Value<String>? date,
    Value<String>? sheetJson,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedSessionsCompanion(
      accountId: accountId ?? this.accountId,
      circleId: circleId ?? this.circleId,
      date: date ?? this.date,
      sheetJson: sheetJson ?? this.sheetJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (circleId.present) {
      map['circle_id'] = Variable<String>(circleId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (sheetJson.present) {
      map['sheet_json'] = Variable<String>(sheetJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(
        $CachedSessionsTable.$converterfetchedAt.toSql(fetchedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSessionsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('date: $date, ')
          ..write('sheetJson: $sheetJson, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EndedSessionsTable extends EndedSessions
    with TableInfo<$EndedSessionsTable, EndedSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EndedSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _circleIdMeta = const VerificationMeta(
    'circleId',
  );
  @override
  late final GeneratedColumn<String> circleId = GeneratedColumn<String>(
    'circle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> endedAt =
      GeneratedColumn<int>(
        'ended_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EndedSessionsTable.$converterendedAt);
  @override
  List<GeneratedColumn> get $columns => [accountId, circleId, date, endedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ended_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<EndedSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('circle_id')) {
      context.handle(
        _circleIdMeta,
        circleId.isAcceptableOrUnknown(data['circle_id']!, _circleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_circleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {accountId, circleId, date};
  @override
  EndedSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EndedSessionRow(
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      circleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}circle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      endedAt: $EndedSessionsTable.$converterendedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ended_at'],
        )!,
      ),
    );
  }

  @override
  $EndedSessionsTable createAlias(String alias) {
    return $EndedSessionsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterendedAt = const UtcInstant();
}

class EndedSessionRow extends DataClass implements Insertable<EndedSessionRow> {
  final String accountId;
  final String circleId;

  /// The class date, `YYYY-MM-DD` in Asia/Damascus.
  final String date;
  final DateTime endedAt;
  const EndedSessionRow({
    required this.accountId,
    required this.circleId,
    required this.date,
    required this.endedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['account_id'] = Variable<String>(accountId);
    map['circle_id'] = Variable<String>(circleId);
    map['date'] = Variable<String>(date);
    {
      map['ended_at'] = Variable<int>(
        $EndedSessionsTable.$converterendedAt.toSql(endedAt),
      );
    }
    return map;
  }

  EndedSessionsCompanion toCompanion(bool nullToAbsent) {
    return EndedSessionsCompanion(
      accountId: Value(accountId),
      circleId: Value(circleId),
      date: Value(date),
      endedAt: Value(endedAt),
    );
  }

  factory EndedSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EndedSessionRow(
      accountId: serializer.fromJson<String>(json['accountId']),
      circleId: serializer.fromJson<String>(json['circleId']),
      date: serializer.fromJson<String>(json['date']),
      endedAt: serializer.fromJson<DateTime>(json['endedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'accountId': serializer.toJson<String>(accountId),
      'circleId': serializer.toJson<String>(circleId),
      'date': serializer.toJson<String>(date),
      'endedAt': serializer.toJson<DateTime>(endedAt),
    };
  }

  EndedSessionRow copyWith({
    String? accountId,
    String? circleId,
    String? date,
    DateTime? endedAt,
  }) => EndedSessionRow(
    accountId: accountId ?? this.accountId,
    circleId: circleId ?? this.circleId,
    date: date ?? this.date,
    endedAt: endedAt ?? this.endedAt,
  );
  EndedSessionRow copyWithCompanion(EndedSessionsCompanion data) {
    return EndedSessionRow(
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      circleId: data.circleId.present ? data.circleId.value : this.circleId,
      date: data.date.present ? data.date.value : this.date,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EndedSessionRow(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('date: $date, ')
          ..write('endedAt: $endedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(accountId, circleId, date, endedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EndedSessionRow &&
          other.accountId == this.accountId &&
          other.circleId == this.circleId &&
          other.date == this.date &&
          other.endedAt == this.endedAt);
}

class EndedSessionsCompanion extends UpdateCompanion<EndedSessionRow> {
  final Value<String> accountId;
  final Value<String> circleId;
  final Value<String> date;
  final Value<DateTime> endedAt;
  final Value<int> rowid;
  const EndedSessionsCompanion({
    this.accountId = const Value.absent(),
    this.circleId = const Value.absent(),
    this.date = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EndedSessionsCompanion.insert({
    required String accountId,
    required String circleId,
    required String date,
    required DateTime endedAt,
    this.rowid = const Value.absent(),
  }) : accountId = Value(accountId),
       circleId = Value(circleId),
       date = Value(date),
       endedAt = Value(endedAt);
  static Insertable<EndedSessionRow> custom({
    Expression<String>? accountId,
    Expression<String>? circleId,
    Expression<String>? date,
    Expression<int>? endedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (circleId != null) 'circle_id': circleId,
      if (date != null) 'date': date,
      if (endedAt != null) 'ended_at': endedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EndedSessionsCompanion copyWith({
    Value<String>? accountId,
    Value<String>? circleId,
    Value<String>? date,
    Value<DateTime>? endedAt,
    Value<int>? rowid,
  }) {
    return EndedSessionsCompanion(
      accountId: accountId ?? this.accountId,
      circleId: circleId ?? this.circleId,
      date: date ?? this.date,
      endedAt: endedAt ?? this.endedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (circleId.present) {
      map['circle_id'] = Variable<String>(circleId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(
        $EndedSessionsTable.$converterendedAt.toSql(endedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EndedSessionsCompanion(')
          ..write('accountId: $accountId, ')
          ..write('circleId: $circleId, ')
          ..write('date: $date, ')
          ..write('endedAt: $endedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $OutboxItemsTable outboxItems = $OutboxItemsTable(this);
  late final $CachedStudentsTable cachedStudents = $CachedStudentsTable(this);
  late final $CachedProgressTable cachedProgress = $CachedProgressTable(this);
  late final $CachedRecitationsTable cachedRecitations =
      $CachedRecitationsTable(this);
  late final $CachedSessionsTable cachedSessions = $CachedSessionsTable(this);
  late final $EndedSessionsTable endedSessions = $EndedSessionsTable(this);
  late final Index outboxItemsAccountCreated = Index(
    'outbox_items_account_created',
    'CREATE INDEX outbox_items_account_created ON outbox_items (account_id, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    outboxItems,
    cachedStudents,
    cachedProgress,
    cachedRecitations,
    cachedSessions,
    endedSessions,
    outboxItemsAccountCreated,
  ];
}

typedef $$OutboxItemsTableCreateCompanionBuilder =
    OutboxItemsCompanion Function({
      required String id,
      required String accountId,
      required OutboxKind kind,
      required String payloadJson,
      required DateTime createdAt,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      required OutboxState state,
      Value<int> rowid,
    });
typedef $$OutboxItemsTableUpdateCompanionBuilder =
    OutboxItemsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<OutboxKind> kind,
      Value<String> payloadJson,
      Value<DateTime> createdAt,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<String?> lastErrorCode,
      Value<OutboxState> state,
      Value<int> rowid,
    });

class $$OutboxItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableFilterComposer({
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

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxKind, OutboxKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxState, OutboxState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$OutboxItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableOrderingComposer({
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

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxItemsTable> {
  $$OutboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get nextAttemptAt =>
      $composableBuilder(
        column: $table.nextAttemptAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OutboxState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$OutboxItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxItemsTable,
          OutboxRow,
          $$OutboxItemsTableFilterComposer,
          $$OutboxItemsTableOrderingComposer,
          $$OutboxItemsTableAnnotationComposer,
          $$OutboxItemsTableCreateCompanionBuilder,
          $$OutboxItemsTableUpdateCompanionBuilder,
          (
            OutboxRow,
            BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxRow>,
          ),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxItemsTableTableManager(_$AppDatabase db, $OutboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<OutboxKind> kind = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<OutboxState> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion(
                id: id,
                accountId: accountId,
                kind: kind,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required OutboxKind kind,
                required String payloadJson,
                required DateTime createdAt,
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                required OutboxState state,
                Value<int> rowid = const Value.absent(),
              }) => OutboxItemsCompanion.insert(
                id: id,
                accountId: accountId,
                kind: kind,
                payloadJson: payloadJson,
                createdAt: createdAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                lastErrorCode: lastErrorCode,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxItemsTable, OutboxRow>(table),
                  BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxRow>(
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

typedef $$OutboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxItemsTable,
      OutboxRow,
      $$OutboxItemsTableFilterComposer,
      $$OutboxItemsTableOrderingComposer,
      $$OutboxItemsTableAnnotationComposer,
      $$OutboxItemsTableCreateCompanionBuilder,
      $$OutboxItemsTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxItemsTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$CachedStudentsTableCreateCompanionBuilder =
    CachedStudentsCompanion Function({
      required String accountId,
      required String circleId,
      required String studentsJson,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedStudentsTableUpdateCompanionBuilder =
    CachedStudentsCompanion Function({
      Value<String> accountId,
      Value<String> circleId,
      Value<String> studentsJson,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedStudentsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentsJson => $composableBuilder(
    column: $table.studentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CachedStudentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentsJson => $composableBuilder(
    column: $table.studentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedStudentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedStudentsTable> {
  $$CachedStudentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get circleId =>
      $composableBuilder(column: $table.circleId, builder: (column) => column);

  GeneratedColumn<String> get studentsJson => $composableBuilder(
    column: $table.studentsJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedStudentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedStudentsTable,
          CachedStudentsRow,
          $$CachedStudentsTableFilterComposer,
          $$CachedStudentsTableOrderingComposer,
          $$CachedStudentsTableAnnotationComposer,
          $$CachedStudentsTableCreateCompanionBuilder,
          $$CachedStudentsTableUpdateCompanionBuilder,
          (
            CachedStudentsRow,
            BaseReferences<
              _$AppDatabase,
              $CachedStudentsTable,
              CachedStudentsRow
            >,
          ),
          CachedStudentsRow,
          PrefetchHooks Function()
        > {
  $$CachedStudentsTableTableManager(
    _$AppDatabase db,
    $CachedStudentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedStudentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedStudentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedStudentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> circleId = const Value.absent(),
                Value<String> studentsJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedStudentsCompanion(
                accountId: accountId,
                circleId: circleId,
                studentsJson: studentsJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String circleId,
                required String studentsJson,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedStudentsCompanion.insert(
                accountId: accountId,
                circleId: circleId,
                studentsJson: studentsJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedStudentsTable, CachedStudentsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedStudentsTable,
                    CachedStudentsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedStudentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedStudentsTable,
      CachedStudentsRow,
      $$CachedStudentsTableFilterComposer,
      $$CachedStudentsTableOrderingComposer,
      $$CachedStudentsTableAnnotationComposer,
      $$CachedStudentsTableCreateCompanionBuilder,
      $$CachedStudentsTableUpdateCompanionBuilder,
      (
        CachedStudentsRow,
        BaseReferences<_$AppDatabase, $CachedStudentsTable, CachedStudentsRow>,
      ),
      CachedStudentsRow,
      PrefetchHooks Function()
    >;
typedef $$CachedProgressTableCreateCompanionBuilder =
    CachedProgressCompanion Function({
      required String accountId,
      required String studentId,
      required String progressJson,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedProgressTableUpdateCompanionBuilder =
    CachedProgressCompanion Function({
      Value<String> accountId,
      Value<String> studentId,
      Value<String> progressJson,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedProgressTableFilterComposer
    extends Composer<_$AppDatabase, $CachedProgressTable> {
  $$CachedProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressJson => $composableBuilder(
    column: $table.progressJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CachedProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedProgressTable> {
  $$CachedProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressJson => $composableBuilder(
    column: $table.progressJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedProgressTable> {
  $$CachedProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get progressJson => $composableBuilder(
    column: $table.progressJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedProgressTable,
          CachedProgressRow,
          $$CachedProgressTableFilterComposer,
          $$CachedProgressTableOrderingComposer,
          $$CachedProgressTableAnnotationComposer,
          $$CachedProgressTableCreateCompanionBuilder,
          $$CachedProgressTableUpdateCompanionBuilder,
          (
            CachedProgressRow,
            BaseReferences<
              _$AppDatabase,
              $CachedProgressTable,
              CachedProgressRow
            >,
          ),
          CachedProgressRow,
          PrefetchHooks Function()
        > {
  $$CachedProgressTableTableManager(
    _$AppDatabase db,
    $CachedProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> studentId = const Value.absent(),
                Value<String> progressJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProgressCompanion(
                accountId: accountId,
                studentId: studentId,
                progressJson: progressJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String studentId,
                required String progressJson,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedProgressCompanion.insert(
                accountId: accountId,
                studentId: studentId,
                progressJson: progressJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedProgressTable, CachedProgressRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedProgressTable,
                    CachedProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedProgressTable,
      CachedProgressRow,
      $$CachedProgressTableFilterComposer,
      $$CachedProgressTableOrderingComposer,
      $$CachedProgressTableAnnotationComposer,
      $$CachedProgressTableCreateCompanionBuilder,
      $$CachedProgressTableUpdateCompanionBuilder,
      (
        CachedProgressRow,
        BaseReferences<_$AppDatabase, $CachedProgressTable, CachedProgressRow>,
      ),
      CachedProgressRow,
      PrefetchHooks Function()
    >;
typedef $$CachedRecitationsTableCreateCompanionBuilder =
    CachedRecitationsCompanion Function({
      required String accountId,
      required String studentId,
      required String recitationsJson,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedRecitationsTableUpdateCompanionBuilder =
    CachedRecitationsCompanion Function({
      Value<String> accountId,
      Value<String> studentId,
      Value<String> recitationsJson,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedRecitationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedRecitationsTable> {
  $$CachedRecitationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recitationsJson => $composableBuilder(
    column: $table.recitationsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CachedRecitationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedRecitationsTable> {
  $$CachedRecitationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recitationsJson => $composableBuilder(
    column: $table.recitationsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedRecitationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedRecitationsTable> {
  $$CachedRecitationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<String> get recitationsJson => $composableBuilder(
    column: $table.recitationsJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedRecitationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedRecitationsTable,
          CachedRecitationsRow,
          $$CachedRecitationsTableFilterComposer,
          $$CachedRecitationsTableOrderingComposer,
          $$CachedRecitationsTableAnnotationComposer,
          $$CachedRecitationsTableCreateCompanionBuilder,
          $$CachedRecitationsTableUpdateCompanionBuilder,
          (
            CachedRecitationsRow,
            BaseReferences<
              _$AppDatabase,
              $CachedRecitationsTable,
              CachedRecitationsRow
            >,
          ),
          CachedRecitationsRow,
          PrefetchHooks Function()
        > {
  $$CachedRecitationsTableTableManager(
    _$AppDatabase db,
    $CachedRecitationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedRecitationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedRecitationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedRecitationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> studentId = const Value.absent(),
                Value<String> recitationsJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedRecitationsCompanion(
                accountId: accountId,
                studentId: studentId,
                recitationsJson: recitationsJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String studentId,
                required String recitationsJson,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedRecitationsCompanion.insert(
                accountId: accountId,
                studentId: studentId,
                recitationsJson: recitationsJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedRecitationsTable, CachedRecitationsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedRecitationsTable,
                    CachedRecitationsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedRecitationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedRecitationsTable,
      CachedRecitationsRow,
      $$CachedRecitationsTableFilterComposer,
      $$CachedRecitationsTableOrderingComposer,
      $$CachedRecitationsTableAnnotationComposer,
      $$CachedRecitationsTableCreateCompanionBuilder,
      $$CachedRecitationsTableUpdateCompanionBuilder,
      (
        CachedRecitationsRow,
        BaseReferences<
          _$AppDatabase,
          $CachedRecitationsTable,
          CachedRecitationsRow
        >,
      ),
      CachedRecitationsRow,
      PrefetchHooks Function()
    >;
typedef $$CachedSessionsTableCreateCompanionBuilder =
    CachedSessionsCompanion Function({
      required String accountId,
      required String circleId,
      required String date,
      required String sheetJson,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedSessionsTableUpdateCompanionBuilder =
    CachedSessionsCompanion Function({
      Value<String> accountId,
      Value<String> circleId,
      Value<String> date,
      Value<String> sheetJson,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSessionsTable> {
  $$CachedSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sheetJson => $composableBuilder(
    column: $table.sheetJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get fetchedAt =>
      $composableBuilder(
        column: $table.fetchedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$CachedSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSessionsTable> {
  $$CachedSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sheetJson => $composableBuilder(
    column: $table.sheetJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSessionsTable> {
  $$CachedSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get circleId =>
      $composableBuilder(column: $table.circleId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get sheetJson =>
      $composableBuilder(column: $table.sheetJson, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSessionsTable,
          CachedSessionRow,
          $$CachedSessionsTableFilterComposer,
          $$CachedSessionsTableOrderingComposer,
          $$CachedSessionsTableAnnotationComposer,
          $$CachedSessionsTableCreateCompanionBuilder,
          $$CachedSessionsTableUpdateCompanionBuilder,
          (
            CachedSessionRow,
            BaseReferences<
              _$AppDatabase,
              $CachedSessionsTable,
              CachedSessionRow
            >,
          ),
          CachedSessionRow,
          PrefetchHooks Function()
        > {
  $$CachedSessionsTableTableManager(
    _$AppDatabase db,
    $CachedSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> circleId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> sheetJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSessionsCompanion(
                accountId: accountId,
                circleId: circleId,
                date: date,
                sheetJson: sheetJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String circleId,
                required String date,
                required String sheetJson,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedSessionsCompanion.insert(
                accountId: accountId,
                circleId: circleId,
                date: date,
                sheetJson: sheetJson,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedSessionsTable, CachedSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedSessionsTable,
                    CachedSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSessionsTable,
      CachedSessionRow,
      $$CachedSessionsTableFilterComposer,
      $$CachedSessionsTableOrderingComposer,
      $$CachedSessionsTableAnnotationComposer,
      $$CachedSessionsTableCreateCompanionBuilder,
      $$CachedSessionsTableUpdateCompanionBuilder,
      (
        CachedSessionRow,
        BaseReferences<_$AppDatabase, $CachedSessionsTable, CachedSessionRow>,
      ),
      CachedSessionRow,
      PrefetchHooks Function()
    >;
typedef $$EndedSessionsTableCreateCompanionBuilder =
    EndedSessionsCompanion Function({
      required String accountId,
      required String circleId,
      required String date,
      required DateTime endedAt,
      Value<int> rowid,
    });
typedef $$EndedSessionsTableUpdateCompanionBuilder =
    EndedSessionsCompanion Function({
      Value<String> accountId,
      Value<String> circleId,
      Value<String> date,
      Value<DateTime> endedAt,
      Value<int> rowid,
    });

class $$EndedSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $EndedSessionsTable> {
  $$EndedSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get endedAt =>
      $composableBuilder(
        column: $table.endedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$EndedSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $EndedSessionsTable> {
  $$EndedSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get circleId => $composableBuilder(
    column: $table.circleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EndedSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EndedSessionsTable> {
  $$EndedSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get circleId =>
      $composableBuilder(column: $table.circleId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);
}

class $$EndedSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EndedSessionsTable,
          EndedSessionRow,
          $$EndedSessionsTableFilterComposer,
          $$EndedSessionsTableOrderingComposer,
          $$EndedSessionsTableAnnotationComposer,
          $$EndedSessionsTableCreateCompanionBuilder,
          $$EndedSessionsTableUpdateCompanionBuilder,
          (
            EndedSessionRow,
            BaseReferences<_$AppDatabase, $EndedSessionsTable, EndedSessionRow>,
          ),
          EndedSessionRow,
          PrefetchHooks Function()
        > {
  $$EndedSessionsTableTableManager(_$AppDatabase db, $EndedSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EndedSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EndedSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EndedSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> accountId = const Value.absent(),
                Value<String> circleId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<DateTime> endedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EndedSessionsCompanion(
                accountId: accountId,
                circleId: circleId,
                date: date,
                endedAt: endedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String accountId,
                required String circleId,
                required String date,
                required DateTime endedAt,
                Value<int> rowid = const Value.absent(),
              }) => EndedSessionsCompanion.insert(
                accountId: accountId,
                circleId: circleId,
                date: date,
                endedAt: endedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EndedSessionsTable, EndedSessionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EndedSessionsTable,
                    EndedSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EndedSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EndedSessionsTable,
      EndedSessionRow,
      $$EndedSessionsTableFilterComposer,
      $$EndedSessionsTableOrderingComposer,
      $$EndedSessionsTableAnnotationComposer,
      $$EndedSessionsTableCreateCompanionBuilder,
      $$EndedSessionsTableUpdateCompanionBuilder,
      (
        EndedSessionRow,
        BaseReferences<_$AppDatabase, $EndedSessionsTable, EndedSessionRow>,
      ),
      EndedSessionRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$OutboxItemsTableTableManager get outboxItems =>
      $$OutboxItemsTableTableManager(_db, _db.outboxItems);
  $$CachedStudentsTableTableManager get cachedStudents =>
      $$CachedStudentsTableTableManager(_db, _db.cachedStudents);
  $$CachedProgressTableTableManager get cachedProgress =>
      $$CachedProgressTableTableManager(_db, _db.cachedProgress);
  $$CachedRecitationsTableTableManager get cachedRecitations =>
      $$CachedRecitationsTableTableManager(_db, _db.cachedRecitations);
  $$CachedSessionsTableTableManager get cachedSessions =>
      $$CachedSessionsTableTableManager(_db, _db.cachedSessions);
  $$EndedSessionsTableTableManager get endedSessions =>
      $$EndedSessionsTableTableManager(_db, _db.endedSessions);
}

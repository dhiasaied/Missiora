// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MissionsTable extends Missions with TableInfo<$MissionsTable, MissionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _versionMeta = const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>('version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _serverJsonMeta = const VerificationMeta('serverJson');
  @override
  late final GeneratedColumn<String> serverJson = GeneratedColumn<String>(
      'server_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _viewJsonMeta = const VerificationMeta('viewJson');
  @override
  late final GeneratedColumn<String> viewJson = GeneratedColumn<String>(
      'view_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _windowStartMeta = const VerificationMeta('windowStart');
  @override
  late final GeneratedColumn<DateTime> windowStart = GeneratedColumn<DateTime>(
      'window_start', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>('seen', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("seen" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [id, version, serverJson, viewJson, windowStart, seen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'missions';
  @override
  VerificationContext validateIntegrity(Insertable<MissionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta, version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('server_json')) {
      context.handle(
          _serverJsonMeta, serverJson.isAcceptableOrUnknown(data['server_json']!, _serverJsonMeta));
    } else if (isInserting) {
      context.missing(_serverJsonMeta);
    }
    if (data.containsKey('view_json')) {
      context.handle(
          _viewJsonMeta, viewJson.isAcceptableOrUnknown(data['view_json']!, _viewJsonMeta));
    } else if (isInserting) {
      context.missing(_viewJsonMeta);
    }
    if (data.containsKey('window_start')) {
      context.handle(_windowStartMeta,
          windowStart.isAcceptableOrUnknown(data['window_start']!, _windowStartMeta));
    } else if (isInserting) {
      context.missing(_windowStartMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(_seenMeta, seen.isAcceptableOrUnknown(data['seen']!, _seenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MissionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MissionRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      version:
          attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      serverJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}server_json'])!,
      viewJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}view_json'])!,
      windowStart: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}window_start'])!,
      seen: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}seen'])!,
    );
  }

  @override
  $MissionsTable createAlias(String alias) {
    return $MissionsTable(attachedDatabase, alias);
  }
}

class MissionRow extends DataClass implements Insertable<MissionRow> {
  final String id;
  final int version;
  final String serverJson;
  final String viewJson;
  final DateTime windowStart;

  /// False until the worker opens a mission that arrived while working.
  final bool seen;
  const MissionRow(
      {required this.id,
      required this.version,
      required this.serverJson,
      required this.viewJson,
      required this.windowStart,
      required this.seen});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['version'] = Variable<int>(version);
    map['server_json'] = Variable<String>(serverJson);
    map['view_json'] = Variable<String>(viewJson);
    map['window_start'] = Variable<DateTime>(windowStart);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  MissionsCompanion toCompanion(bool nullToAbsent) {
    return MissionsCompanion(
      id: Value(id),
      version: Value(version),
      serverJson: Value(serverJson),
      viewJson: Value(viewJson),
      windowStart: Value(windowStart),
      seen: Value(seen),
    );
  }

  factory MissionRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MissionRow(
      id: serializer.fromJson<String>(json['id']),
      version: serializer.fromJson<int>(json['version']),
      serverJson: serializer.fromJson<String>(json['serverJson']),
      viewJson: serializer.fromJson<String>(json['viewJson']),
      windowStart: serializer.fromJson<DateTime>(json['windowStart']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'version': serializer.toJson<int>(version),
      'serverJson': serializer.toJson<String>(serverJson),
      'viewJson': serializer.toJson<String>(viewJson),
      'windowStart': serializer.toJson<DateTime>(windowStart),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  MissionRow copyWith(
          {String? id,
          int? version,
          String? serverJson,
          String? viewJson,
          DateTime? windowStart,
          bool? seen}) =>
      MissionRow(
        id: id ?? this.id,
        version: version ?? this.version,
        serverJson: serverJson ?? this.serverJson,
        viewJson: viewJson ?? this.viewJson,
        windowStart: windowStart ?? this.windowStart,
        seen: seen ?? this.seen,
      );
  MissionRow copyWithCompanion(MissionsCompanion data) {
    return MissionRow(
      id: data.id.present ? data.id.value : this.id,
      version: data.version.present ? data.version.value : this.version,
      serverJson: data.serverJson.present ? data.serverJson.value : this.serverJson,
      viewJson: data.viewJson.present ? data.viewJson.value : this.viewJson,
      windowStart: data.windowStart.present ? data.windowStart.value : this.windowStart,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MissionRow(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('serverJson: $serverJson, ')
          ..write('viewJson: $viewJson, ')
          ..write('windowStart: $windowStart, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, version, serverJson, viewJson, windowStart, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MissionRow &&
          other.id == this.id &&
          other.version == this.version &&
          other.serverJson == this.serverJson &&
          other.viewJson == this.viewJson &&
          other.windowStart == this.windowStart &&
          other.seen == this.seen);
}

class MissionsCompanion extends UpdateCompanion<MissionRow> {
  final Value<String> id;
  final Value<int> version;
  final Value<String> serverJson;
  final Value<String> viewJson;
  final Value<DateTime> windowStart;
  final Value<bool> seen;
  final Value<int> rowid;
  const MissionsCompanion({
    this.id = const Value.absent(),
    this.version = const Value.absent(),
    this.serverJson = const Value.absent(),
    this.viewJson = const Value.absent(),
    this.windowStart = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MissionsCompanion.insert({
    required String id,
    required int version,
    required String serverJson,
    required String viewJson,
    required DateTime windowStart,
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        version = Value(version),
        serverJson = Value(serverJson),
        viewJson = Value(viewJson),
        windowStart = Value(windowStart);
  static Insertable<MissionRow> custom({
    Expression<String>? id,
    Expression<int>? version,
    Expression<String>? serverJson,
    Expression<String>? viewJson,
    Expression<DateTime>? windowStart,
    Expression<bool>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (version != null) 'version': version,
      if (serverJson != null) 'server_json': serverJson,
      if (viewJson != null) 'view_json': viewJson,
      if (windowStart != null) 'window_start': windowStart,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MissionsCompanion copyWith(
      {Value<String>? id,
      Value<int>? version,
      Value<String>? serverJson,
      Value<String>? viewJson,
      Value<DateTime>? windowStart,
      Value<bool>? seen,
      Value<int>? rowid}) {
    return MissionsCompanion(
      id: id ?? this.id,
      version: version ?? this.version,
      serverJson: serverJson ?? this.serverJson,
      viewJson: viewJson ?? this.viewJson,
      windowStart: windowStart ?? this.windowStart,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (serverJson.present) {
      map['server_json'] = Variable<String>(serverJson.value);
    }
    if (viewJson.present) {
      map['view_json'] = Variable<String>(viewJson.value);
    }
    if (windowStart.present) {
      map['window_start'] = Variable<DateTime>(windowStart.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MissionsCompanion(')
          ..write('id: $id, ')
          ..write('version: $version, ')
          ..write('serverJson: $serverJson, ')
          ..write('viewJson: $viewJson, ')
          ..write('windowStart: $windowStart, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>('seq', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _missionIdMeta = const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>('type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta = const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseVersionMeta = const VerificationMeta('baseVersion');
  @override
  late final GeneratedColumn<int> baseVersion = GeneratedColumn<int>(
      'base_version', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _occurredAtMeta = const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
      'occurred_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _insistsMeta = const VerificationMeta('insists');
  @override
  late final GeneratedColumn<bool> insists = GeneratedColumn<bool>('insists', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("insists" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  late final GeneratedColumnWithTypeConverter<OutboxState, String> state = GeneratedColumn<String>(
          'state', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true)
      .withConverter<OutboxState>($OutboxTable.$converterstate);
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>('attempts', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta('nextAttemptAt');
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt = GeneratedColumn<DateTime>(
      'next_attempt_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>('error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _conflictJsonMeta = const VerificationMeta('conflictJson');
  @override
  late final GeneratedColumn<String> conflictJson = GeneratedColumn<String>(
      'conflict_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _canOverrideMeta = const VerificationMeta('canOverride');
  @override
  late final GeneratedColumn<bool> canOverride = GeneratedColumn<bool>(
      'can_override', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("can_override" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _finishedAtMeta = const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        seq,
        id,
        missionId,
        type,
        payload,
        baseVersion,
        occurredAt,
        insists,
        state,
        attempts,
        nextAttemptAt,
        error,
        conflictJson,
        canOverride,
        finishedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(
          _missionIdMeta, missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta, payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('base_version')) {
      context.handle(_baseVersionMeta,
          baseVersion.isAcceptableOrUnknown(data['base_version']!, _baseVersionMeta));
    } else if (isInserting) {
      context.missing(_baseVersionMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta, occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta));
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('insists')) {
      context.handle(_insistsMeta, insists.isAcceptableOrUnknown(data['insists']!, _insistsMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(
          _attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(_nextAttemptAtMeta,
          nextAttemptAt.isAcceptableOrUnknown(data['next_attempt_at']!, _nextAttemptAtMeta));
    }
    if (data.containsKey('error')) {
      context.handle(_errorMeta, error.isAcceptableOrUnknown(data['error']!, _errorMeta));
    }
    if (data.containsKey('conflict_json')) {
      context.handle(_conflictJsonMeta,
          conflictJson.isAcceptableOrUnknown(data['conflict_json']!, _conflictJsonMeta));
    }
    if (data.containsKey('can_override')) {
      context.handle(_canOverrideMeta,
          canOverride.isAcceptableOrUnknown(data['can_override']!, _canOverrideMeta));
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta, finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      baseVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_version'])!,
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}occurred_at'])!,
      insists:
          attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}insists'])!,
      state: $OutboxTable.$converterstate.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!),
      attempts:
          attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      nextAttemptAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}next_attempt_at']),
      error:
          attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}error']),
      conflictJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}conflict_json']),
      canOverride: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}can_override'])!,
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}finished_at']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxState, String, String> $converterstate =
      const EnumNameConverter<OutboxState>(OutboxState.values);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String id;
  final String missionId;
  final String type;
  final String payload;
  final int baseVersion;
  final DateTime occurredAt;
  final bool insists;
  final OutboxState state;
  final int attempts;
  final DateTime? nextAttemptAt;
  final String? error;
  final String? conflictJson;
  final bool canOverride;
  final DateTime? finishedAt;
  const OutboxRow(
      {required this.seq,
      required this.id,
      required this.missionId,
      required this.type,
      required this.payload,
      required this.baseVersion,
      required this.occurredAt,
      required this.insists,
      required this.state,
      required this.attempts,
      this.nextAttemptAt,
      this.error,
      this.conflictJson,
      required this.canOverride,
      this.finishedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['id'] = Variable<String>(id);
    map['mission_id'] = Variable<String>(missionId);
    map['type'] = Variable<String>(type);
    map['payload'] = Variable<String>(payload);
    map['base_version'] = Variable<int>(baseVersion);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['insists'] = Variable<bool>(insists);
    {
      map['state'] = Variable<String>($OutboxTable.$converterstate.toSql(state));
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || conflictJson != null) {
      map['conflict_json'] = Variable<String>(conflictJson);
    }
    map['can_override'] = Variable<bool>(canOverride);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      id: Value(id),
      missionId: Value(missionId),
      type: Value(type),
      payload: Value(payload),
      baseVersion: Value(baseVersion),
      occurredAt: Value(occurredAt),
      insists: Value(insists),
      state: Value(state),
      attempts: Value(attempts),
      nextAttemptAt:
          nextAttemptAt == null && nullToAbsent ? const Value.absent() : Value(nextAttemptAt),
      error: error == null && nullToAbsent ? const Value.absent() : Value(error),
      conflictJson:
          conflictJson == null && nullToAbsent ? const Value.absent() : Value(conflictJson),
      canOverride: Value(canOverride),
      finishedAt: finishedAt == null && nullToAbsent ? const Value.absent() : Value(finishedAt),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      type: serializer.fromJson<String>(json['type']),
      payload: serializer.fromJson<String>(json['payload']),
      baseVersion: serializer.fromJson<int>(json['baseVersion']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      insists: serializer.fromJson<bool>(json['insists']),
      state: $OutboxTable.$converterstate.fromJson(serializer.fromJson<String>(json['state'])),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      error: serializer.fromJson<String?>(json['error']),
      conflictJson: serializer.fromJson<String?>(json['conflictJson']),
      canOverride: serializer.fromJson<bool>(json['canOverride']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'id': serializer.toJson<String>(id),
      'missionId': serializer.toJson<String>(missionId),
      'type': serializer.toJson<String>(type),
      'payload': serializer.toJson<String>(payload),
      'baseVersion': serializer.toJson<int>(baseVersion),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'insists': serializer.toJson<bool>(insists),
      'state': serializer.toJson<String>($OutboxTable.$converterstate.toJson(state)),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'error': serializer.toJson<String?>(error),
      'conflictJson': serializer.toJson<String?>(conflictJson),
      'canOverride': serializer.toJson<bool>(canOverride),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  OutboxRow copyWith(
          {int? seq,
          String? id,
          String? missionId,
          String? type,
          String? payload,
          int? baseVersion,
          DateTime? occurredAt,
          bool? insists,
          OutboxState? state,
          int? attempts,
          Value<DateTime?> nextAttemptAt = const Value.absent(),
          Value<String?> error = const Value.absent(),
          Value<String?> conflictJson = const Value.absent(),
          bool? canOverride,
          Value<DateTime?> finishedAt = const Value.absent()}) =>
      OutboxRow(
        seq: seq ?? this.seq,
        id: id ?? this.id,
        missionId: missionId ?? this.missionId,
        type: type ?? this.type,
        payload: payload ?? this.payload,
        baseVersion: baseVersion ?? this.baseVersion,
        occurredAt: occurredAt ?? this.occurredAt,
        insists: insists ?? this.insists,
        state: state ?? this.state,
        attempts: attempts ?? this.attempts,
        nextAttemptAt: nextAttemptAt.present ? nextAttemptAt.value : this.nextAttemptAt,
        error: error.present ? error.value : this.error,
        conflictJson: conflictJson.present ? conflictJson.value : this.conflictJson,
        canOverride: canOverride ?? this.canOverride,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
      );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      baseVersion: data.baseVersion.present ? data.baseVersion.value : this.baseVersion,
      occurredAt: data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      insists: data.insists.present ? data.insists.value : this.insists,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present ? data.nextAttemptAt.value : this.nextAttemptAt,
      error: data.error.present ? data.error.value : this.error,
      conflictJson: data.conflictJson.present ? data.conflictJson.value : this.conflictJson,
      canOverride: data.canOverride.present ? data.canOverride.value : this.canOverride,
      finishedAt: data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('insists: $insists, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('error: $error, ')
          ..write('conflictJson: $conflictJson, ')
          ..write('canOverride: $canOverride, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, id, missionId, type, payload, baseVersion, occurredAt,
      insists, state, attempts, nextAttemptAt, error, conflictJson, canOverride, finishedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.baseVersion == this.baseVersion &&
          other.occurredAt == this.occurredAt &&
          other.insists == this.insists &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.error == this.error &&
          other.conflictJson == this.conflictJson &&
          other.canOverride == this.canOverride &&
          other.finishedAt == this.finishedAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> id;
  final Value<String> missionId;
  final Value<String> type;
  final Value<String> payload;
  final Value<int> baseVersion;
  final Value<DateTime> occurredAt;
  final Value<bool> insists;
  final Value<OutboxState> state;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<String?> error;
  final Value<String?> conflictJson;
  final Value<bool> canOverride;
  final Value<DateTime?> finishedAt;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.baseVersion = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.insists = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.error = const Value.absent(),
    this.conflictJson = const Value.absent(),
    this.canOverride = const Value.absent(),
    this.finishedAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String id,
    required String missionId,
    required String type,
    required String payload,
    required int baseVersion,
    required DateTime occurredAt,
    this.insists = const Value.absent(),
    required OutboxState state,
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.error = const Value.absent(),
    this.conflictJson = const Value.absent(),
    this.canOverride = const Value.absent(),
    this.finishedAt = const Value.absent(),
  })  : id = Value(id),
        missionId = Value(missionId),
        type = Value(type),
        payload = Value(payload),
        baseVersion = Value(baseVersion),
        occurredAt = Value(occurredAt),
        state = Value(state);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? missionId,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<int>? baseVersion,
    Expression<DateTime>? occurredAt,
    Expression<bool>? insists,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<String>? error,
    Expression<String>? conflictJson,
    Expression<bool>? canOverride,
    Expression<DateTime>? finishedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (baseVersion != null) 'base_version': baseVersion,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (insists != null) 'insists': insists,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (error != null) 'error': error,
      if (conflictJson != null) 'conflict_json': conflictJson,
      if (canOverride != null) 'can_override': canOverride,
      if (finishedAt != null) 'finished_at': finishedAt,
    });
  }

  OutboxCompanion copyWith(
      {Value<int>? seq,
      Value<String>? id,
      Value<String>? missionId,
      Value<String>? type,
      Value<String>? payload,
      Value<int>? baseVersion,
      Value<DateTime>? occurredAt,
      Value<bool>? insists,
      Value<OutboxState>? state,
      Value<int>? attempts,
      Value<DateTime?>? nextAttemptAt,
      Value<String?>? error,
      Value<String?>? conflictJson,
      Value<bool>? canOverride,
      Value<DateTime?>? finishedAt}) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      baseVersion: baseVersion ?? this.baseVersion,
      occurredAt: occurredAt ?? this.occurredAt,
      insists: insists ?? this.insists,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      error: error ?? this.error,
      conflictJson: conflictJson ?? this.conflictJson,
      canOverride: canOverride ?? this.canOverride,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (baseVersion.present) {
      map['base_version'] = Variable<int>(baseVersion.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (insists.present) {
      map['insists'] = Variable<bool>(insists.value);
    }
    if (state.present) {
      map['state'] = Variable<String>($OutboxTable.$converterstate.toSql(state.value));
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (conflictJson.present) {
      map['conflict_json'] = Variable<String>(conflictJson.value);
    }
    if (canOverride.present) {
      map['can_override'] = Variable<bool>(canOverride.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('baseVersion: $baseVersion, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('insists: $insists, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('error: $error, ')
          ..write('conflictJson: $conflictJson, ')
          ..write('canOverride: $canOverride, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }
}

class $ProofsTable extends Proofs with TableInfo<$ProofsTable, ProofRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProofsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missionIdMeta = const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<Uint8List> photo = GeneratedColumn<Uint8List>(
      'photo', aliasedName, false,
      type: DriftSqlType.blob, requiredDuringInsert: true);
  static const VerificationMeta _signatureMeta = const VerificationMeta('signature');
  @override
  late final GeneratedColumn<Uint8List> signature = GeneratedColumn<Uint8List>(
      'signature', aliasedName, false,
      type: DriftSqlType.blob, requiredDuringInsert: true);
  static const VerificationMeta _signedByMeta = const VerificationMeta('signedBy');
  @override
  late final GeneratedColumn<String> signedBy = GeneratedColumn<String>(
      'signed_by', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _capturedAtMeta = const VerificationMeta('capturedAt');
  @override
  late final GeneratedColumn<DateTime> capturedAt = GeneratedColumn<DateTime>(
      'captured_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _accuracyMeta = const VerificationMeta('accuracy');
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
      'accuracy', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, missionId, photo, signature, signedBy, capturedAt, latitude, longitude, accuracy];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'proofs';
  @override
  VerificationContext validateIntegrity(Insertable<ProofRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(
          _missionIdMeta, missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('photo')) {
      context.handle(_photoMeta, photo.isAcceptableOrUnknown(data['photo']!, _photoMeta));
    } else if (isInserting) {
      context.missing(_photoMeta);
    }
    if (data.containsKey('signature')) {
      context.handle(
          _signatureMeta, signature.isAcceptableOrUnknown(data['signature']!, _signatureMeta));
    } else if (isInserting) {
      context.missing(_signatureMeta);
    }
    if (data.containsKey('signed_by')) {
      context.handle(
          _signedByMeta, signedBy.isAcceptableOrUnknown(data['signed_by']!, _signedByMeta));
    } else if (isInserting) {
      context.missing(_signedByMeta);
    }
    if (data.containsKey('captured_at')) {
      context.handle(
          _capturedAtMeta, capturedAt.isAcceptableOrUnknown(data['captured_at']!, _capturedAtMeta));
    } else if (isInserting) {
      context.missing(_capturedAtMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
          _latitudeMeta, latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(
          _longitudeMeta, longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('accuracy')) {
      context.handle(
          _accuracyMeta, accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProofRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProofRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      photo: attachedDatabase.typeMapping.read(DriftSqlType.blob, data['${effectivePrefix}photo'])!,
      signature: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}signature'])!,
      signedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}signed_by'])!,
      capturedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}captured_at'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude']),
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude']),
      accuracy: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy']),
    );
  }

  @override
  $ProofsTable createAlias(String alias) {
    return $ProofsTable(attachedDatabase, alias);
  }
}

class ProofRow extends DataClass implements Insertable<ProofRow> {
  final String id;
  final String missionId;
  final Uint8List photo;
  final Uint8List signature;
  final String signedBy;
  final DateTime capturedAt;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  const ProofRow(
      {required this.id,
      required this.missionId,
      required this.photo,
      required this.signature,
      required this.signedBy,
      required this.capturedAt,
      this.latitude,
      this.longitude,
      this.accuracy});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mission_id'] = Variable<String>(missionId);
    map['photo'] = Variable<Uint8List>(photo);
    map['signature'] = Variable<Uint8List>(signature);
    map['signed_by'] = Variable<String>(signedBy);
    map['captured_at'] = Variable<DateTime>(capturedAt);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracy != null) {
      map['accuracy'] = Variable<double>(accuracy);
    }
    return map;
  }

  ProofsCompanion toCompanion(bool nullToAbsent) {
    return ProofsCompanion(
      id: Value(id),
      missionId: Value(missionId),
      photo: Value(photo),
      signature: Value(signature),
      signedBy: Value(signedBy),
      capturedAt: Value(capturedAt),
      latitude: latitude == null && nullToAbsent ? const Value.absent() : Value(latitude),
      longitude: longitude == null && nullToAbsent ? const Value.absent() : Value(longitude),
      accuracy: accuracy == null && nullToAbsent ? const Value.absent() : Value(accuracy),
    );
  }

  factory ProofRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProofRow(
      id: serializer.fromJson<String>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      photo: serializer.fromJson<Uint8List>(json['photo']),
      signature: serializer.fromJson<Uint8List>(json['signature']),
      signedBy: serializer.fromJson<String>(json['signedBy']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracy: serializer.fromJson<double?>(json['accuracy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'missionId': serializer.toJson<String>(missionId),
      'photo': serializer.toJson<Uint8List>(photo),
      'signature': serializer.toJson<Uint8List>(signature),
      'signedBy': serializer.toJson<String>(signedBy),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracy': serializer.toJson<double?>(accuracy),
    };
  }

  ProofRow copyWith(
          {String? id,
          String? missionId,
          Uint8List? photo,
          Uint8List? signature,
          String? signedBy,
          DateTime? capturedAt,
          Value<double?> latitude = const Value.absent(),
          Value<double?> longitude = const Value.absent(),
          Value<double?> accuracy = const Value.absent()}) =>
      ProofRow(
        id: id ?? this.id,
        missionId: missionId ?? this.missionId,
        photo: photo ?? this.photo,
        signature: signature ?? this.signature,
        signedBy: signedBy ?? this.signedBy,
        capturedAt: capturedAt ?? this.capturedAt,
        latitude: latitude.present ? latitude.value : this.latitude,
        longitude: longitude.present ? longitude.value : this.longitude,
        accuracy: accuracy.present ? accuracy.value : this.accuracy,
      );
  ProofRow copyWithCompanion(ProofsCompanion data) {
    return ProofRow(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      photo: data.photo.present ? data.photo.value : this.photo,
      signature: data.signature.present ? data.signature.value : this.signature,
      signedBy: data.signedBy.present ? data.signedBy.value : this.signedBy,
      capturedAt: data.capturedAt.present ? data.capturedAt.value : this.capturedAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProofRow(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('photo: $photo, ')
          ..write('signature: $signature, ')
          ..write('signedBy: $signedBy, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, missionId, $driftBlobEquality.hash(photo),
      $driftBlobEquality.hash(signature), signedBy, capturedAt, latitude, longitude, accuracy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProofRow &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          $driftBlobEquality.equals(other.photo, this.photo) &&
          $driftBlobEquality.equals(other.signature, this.signature) &&
          other.signedBy == this.signedBy &&
          other.capturedAt == this.capturedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy);
}

class ProofsCompanion extends UpdateCompanion<ProofRow> {
  final Value<String> id;
  final Value<String> missionId;
  final Value<Uint8List> photo;
  final Value<Uint8List> signature;
  final Value<String> signedBy;
  final Value<DateTime> capturedAt;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracy;
  final Value<int> rowid;
  const ProofsCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.photo = const Value.absent(),
    this.signature = const Value.absent(),
    this.signedBy = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProofsCompanion.insert({
    required String id,
    required String missionId,
    required Uint8List photo,
    required Uint8List signature,
    required String signedBy,
    required DateTime capturedAt,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        missionId = Value(missionId),
        photo = Value(photo),
        signature = Value(signature),
        signedBy = Value(signedBy),
        capturedAt = Value(capturedAt);
  static Insertable<ProofRow> custom({
    Expression<String>? id,
    Expression<String>? missionId,
    Expression<Uint8List>? photo,
    Expression<Uint8List>? signature,
    Expression<String>? signedBy,
    Expression<DateTime>? capturedAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (photo != null) 'photo': photo,
      if (signature != null) 'signature': signature,
      if (signedBy != null) 'signed_by': signedBy,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProofsCompanion copyWith(
      {Value<String>? id,
      Value<String>? missionId,
      Value<Uint8List>? photo,
      Value<Uint8List>? signature,
      Value<String>? signedBy,
      Value<DateTime>? capturedAt,
      Value<double?>? latitude,
      Value<double?>? longitude,
      Value<double?>? accuracy,
      Value<int>? rowid}) {
    return ProofsCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      photo: photo ?? this.photo,
      signature: signature ?? this.signature,
      signedBy: signedBy ?? this.signedBy,
      capturedAt: capturedAt ?? this.capturedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (photo.present) {
      map['photo'] = Variable<Uint8List>(photo.value);
    }
    if (signature.present) {
      map['signature'] = Variable<Uint8List>(signature.value);
    }
    if (signedBy.present) {
      map['signed_by'] = Variable<String>(signedBy.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<DateTime>(capturedAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProofsCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('photo: $photo, ')
          ..write('signature: $signature, ')
          ..write('signedBy: $signedBy, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TrackPointsTable extends TrackPoints with TableInfo<$TrackPointsTable, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _missionIdMeta = const VerificationMeta('missionId');
  @override
  late final GeneratedColumn<String> missionId = GeneratedColumn<String>(
      'mission_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _latitudeMeta = const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _longitudeMeta = const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _accuracyMeta = const VerificationMeta('accuracy');
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
      'accuracy', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _recordedAtMeta = const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
      'recorded_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, missionId, latitude, longitude, accuracy, recordedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_points';
  @override
  VerificationContext validateIntegrity(Insertable<TrackRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mission_id')) {
      context.handle(
          _missionIdMeta, missionId.isAcceptableOrUnknown(data['mission_id']!, _missionIdMeta));
    } else if (isInserting) {
      context.missing(_missionIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
          _latitudeMeta, latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
          _longitudeMeta, longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
          _accuracyMeta, accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta));
    } else if (isInserting) {
      context.missing(_accuracyMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
          _recordedAtMeta, recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      missionId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mission_id'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      accuracy: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}accuracy'])!,
      recordedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}recorded_at'])!,
    );
  }

  @override
  $TrackPointsTable createAlias(String alias) {
    return $TrackPointsTable(attachedDatabase, alias);
  }
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final String id;
  final String missionId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime recordedAt;
  const TrackRow(
      {required this.id,
      required this.missionId,
      required this.latitude,
      required this.longitude,
      required this.accuracy,
      required this.recordedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mission_id'] = Variable<String>(missionId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy'] = Variable<double>(accuracy);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  TrackPointsCompanion toCompanion(bool nullToAbsent) {
    return TrackPointsCompanion(
      id: Value(id),
      missionId: Value(missionId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracy: Value(accuracy),
      recordedAt: Value(recordedAt),
    );
  }

  factory TrackRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      id: serializer.fromJson<String>(json['id']),
      missionId: serializer.fromJson<String>(json['missionId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracy: serializer.fromJson<double>(json['accuracy']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'missionId': serializer.toJson<String>(missionId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracy': serializer.toJson<double>(accuracy),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  TrackRow copyWith(
          {String? id,
          String? missionId,
          double? latitude,
          double? longitude,
          double? accuracy,
          DateTime? recordedAt}) =>
      TrackRow(
        id: id ?? this.id,
        missionId: missionId ?? this.missionId,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        accuracy: accuracy ?? this.accuracy,
        recordedAt: recordedAt ?? this.recordedAt,
      );
  TrackRow copyWithCompanion(TrackPointsCompanion data) {
    return TrackRow(
      id: data.id.present ? data.id.value : this.id,
      missionId: data.missionId.present ? data.missionId.value : this.missionId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      recordedAt: data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, missionId, latitude, longitude, accuracy, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.id == this.id &&
          other.missionId == this.missionId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracy == this.accuracy &&
          other.recordedAt == this.recordedAt);
}

class TrackPointsCompanion extends UpdateCompanion<TrackRow> {
  final Value<String> id;
  final Value<String> missionId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracy;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const TrackPointsCompanion({
    this.id = const Value.absent(),
    this.missionId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackPointsCompanion.insert({
    required String id,
    required String missionId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        missionId = Value(missionId),
        latitude = Value(latitude),
        longitude = Value(longitude),
        accuracy = Value(accuracy),
        recordedAt = Value(recordedAt);
  static Insertable<TrackRow> custom({
    Expression<String>? id,
    Expression<String>? missionId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracy,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (missionId != null) 'mission_id': missionId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracy != null) 'accuracy': accuracy,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackPointsCompanion copyWith(
      {Value<String>? id,
      Value<String>? missionId,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<double>? accuracy,
      Value<DateTime>? recordedAt,
      Value<int>? rowid}) {
    return TrackPointsCompanion(
      id: id ?? this.id,
      missionId: missionId ?? this.missionId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (missionId.present) {
      map['mission_id'] = Variable<String>(missionId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackPointsCompanion(')
          ..write('id: $id, ')
          ..write('missionId: $missionId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracy: $accuracy, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>('key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>('value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<SettingRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value:
          attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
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

  SettingRow copyWith({String? key, String? value}) => SettingRow(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SettingRow> custom({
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

  SettingsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MissionsTable missions = $MissionsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ProofsTable proofs = $ProofsTable(this);
  late final $TrackPointsTable trackPoints = $TrackPointsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [missions, outbox, proofs, trackPoints, settings];
}

typedef $$MissionsTableCreateCompanionBuilder = MissionsCompanion Function({
  required String id,
  required int version,
  required String serverJson,
  required String viewJson,
  required DateTime windowStart,
  Value<bool> seen,
  Value<int> rowid,
});
typedef $$MissionsTableUpdateCompanionBuilder = MissionsCompanion Function({
  Value<String> id,
  Value<int> version,
  Value<String> serverJson,
  Value<String> viewJson,
  Value<DateTime> windowStart,
  Value<bool> seen,
  Value<int> rowid,
});

class $$MissionsTableFilterComposer extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serverJson =>
      $composableBuilder(column: $table.serverJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get viewJson =>
      $composableBuilder(column: $table.viewJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get windowStart =>
      $composableBuilder(column: $table.windowStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => ColumnFilters(column));
}

class $$MissionsTableOrderingComposer extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serverJson =>
      $composableBuilder(column: $table.serverJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get viewJson =>
      $composableBuilder(column: $table.viewJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get windowStart =>
      $composableBuilder(column: $table.windowStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => ColumnOrderings(column));
}

class $$MissionsTableAnnotationComposer extends Composer<_$AppDatabase, $MissionsTable> {
  $$MissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get serverJson =>
      $composableBuilder(column: $table.serverJson, builder: (column) => column);

  GeneratedColumn<String> get viewJson =>
      $composableBuilder(column: $table.viewJson, builder: (column) => column);

  GeneratedColumn<DateTime> get windowStart =>
      $composableBuilder(column: $table.windowStart, builder: (column) => column);

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);
}

class $$MissionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MissionsTable,
    MissionRow,
    $$MissionsTableFilterComposer,
    $$MissionsTableOrderingComposer,
    $$MissionsTableAnnotationComposer,
    $$MissionsTableCreateCompanionBuilder,
    $$MissionsTableUpdateCompanionBuilder,
    (MissionRow, BaseReferences<_$AppDatabase, $MissionsTable, MissionRow>),
    MissionRow,
    PrefetchHooks Function()> {
  $$MissionsTableTableManager(_$AppDatabase db, $MissionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<String> serverJson = const Value.absent(),
            Value<String> viewJson = const Value.absent(),
            Value<DateTime> windowStart = const Value.absent(),
            Value<bool> seen = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionsCompanion(
            id: id,
            version: version,
            serverJson: serverJson,
            viewJson: viewJson,
            windowStart: windowStart,
            seen: seen,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int version,
            required String serverJson,
            required String viewJson,
            required DateTime windowStart,
            Value<bool> seen = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MissionsCompanion.insert(
            id: id,
            version: version,
            serverJson: serverJson,
            viewJson: viewJson,
            windowStart: windowStart,
            seen: seen,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MissionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MissionsTable,
    MissionRow,
    $$MissionsTableFilterComposer,
    $$MissionsTableOrderingComposer,
    $$MissionsTableAnnotationComposer,
    $$MissionsTableCreateCompanionBuilder,
    $$MissionsTableUpdateCompanionBuilder,
    (MissionRow, BaseReferences<_$AppDatabase, $MissionsTable, MissionRow>),
    MissionRow,
    PrefetchHooks Function()>;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String id,
  required String missionId,
  required String type,
  required String payload,
  required int baseVersion,
  required DateTime occurredAt,
  Value<bool> insists,
  required OutboxState state,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> error,
  Value<String?> conflictJson,
  Value<bool> canOverride,
  Value<DateTime?> finishedAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> id,
  Value<String> missionId,
  Value<String> type,
  Value<String> payload,
  Value<int> baseVersion,
  Value<DateTime> occurredAt,
  Value<bool> insists,
  Value<OutboxState> state,
  Value<int> attempts,
  Value<DateTime?> nextAttemptAt,
  Value<String?> error,
  Value<String?> conflictJson,
  Value<bool> canOverride,
  Value<DateTime?> finishedAt,
});

class $$OutboxTableFilterComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseVersion =>
      $composableBuilder(column: $table.baseVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get insists =>
      $composableBuilder(column: $table.insists, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<OutboxState, OutboxState, String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get conflictJson =>
      $composableBuilder(column: $table.conflictJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get canOverride =>
      $composableBuilder(column: $table.canOverride, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseVersion =>
      $composableBuilder(column: $table.baseVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get insists =>
      $composableBuilder(column: $table.insists, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
      column: $table.nextAttemptAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get conflictJson =>
      $composableBuilder(column: $table.conflictJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get canOverride =>
      $composableBuilder(column: $table.canOverride, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get baseVersion =>
      $composableBuilder(column: $table.baseVersion, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt =>
      $composableBuilder(column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<bool> get insists =>
      $composableBuilder(column: $table.insists, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt =>
      $composableBuilder(column: $table.nextAttemptAt, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<String> get conflictJson =>
      $composableBuilder(column: $table.conflictJson, builder: (column) => column);

  GeneratedColumn<bool> get canOverride =>
      $composableBuilder(column: $table.canOverride, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt =>
      $composableBuilder(column: $table.finishedAt, builder: (column) => column);
}

class $$OutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxRow,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
    OutboxRow,
    PrefetchHooks Function()> {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> baseVersion = const Value.absent(),
            Value<DateTime> occurredAt = const Value.absent(),
            Value<bool> insists = const Value.absent(),
            Value<OutboxState> state = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime?> nextAttemptAt = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<String?> conflictJson = const Value.absent(),
            Value<bool> canOverride = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
          }) =>
              OutboxCompanion(
            seq: seq,
            id: id,
            missionId: missionId,
            type: type,
            payload: payload,
            baseVersion: baseVersion,
            occurredAt: occurredAt,
            insists: insists,
            state: state,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            error: error,
            conflictJson: conflictJson,
            canOverride: canOverride,
            finishedAt: finishedAt,
          ),
          createCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            required String id,
            required String missionId,
            required String type,
            required String payload,
            required int baseVersion,
            required DateTime occurredAt,
            Value<bool> insists = const Value.absent(),
            required OutboxState state,
            Value<int> attempts = const Value.absent(),
            Value<DateTime?> nextAttemptAt = const Value.absent(),
            Value<String?> error = const Value.absent(),
            Value<String?> conflictJson = const Value.absent(),
            Value<bool> canOverride = const Value.absent(),
            Value<DateTime?> finishedAt = const Value.absent(),
          }) =>
              OutboxCompanion.insert(
            seq: seq,
            id: id,
            missionId: missionId,
            type: type,
            payload: payload,
            baseVersion: baseVersion,
            occurredAt: occurredAt,
            insists: insists,
            state: state,
            attempts: attempts,
            nextAttemptAt: nextAttemptAt,
            error: error,
            conflictJson: conflictJson,
            canOverride: canOverride,
            finishedAt: finishedAt,
          ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxRow,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
    OutboxRow,
    PrefetchHooks Function()>;
typedef $$ProofsTableCreateCompanionBuilder = ProofsCompanion Function({
  required String id,
  required String missionId,
  required Uint8List photo,
  required Uint8List signature,
  required String signedBy,
  required DateTime capturedAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracy,
  Value<int> rowid,
});
typedef $$ProofsTableUpdateCompanionBuilder = ProofsCompanion Function({
  Value<String> id,
  Value<String> missionId,
  Value<Uint8List> photo,
  Value<Uint8List> signature,
  Value<String> signedBy,
  Value<DateTime> capturedAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<double?> accuracy,
  Value<int> rowid,
});

class $$ProofsTableFilterComposer extends Composer<_$AppDatabase, $ProofsTable> {
  $$ProofsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get signedBy =>
      $composableBuilder(column: $table.signedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get capturedAt =>
      $composableBuilder(column: $table.capturedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => ColumnFilters(column));
}

class $$ProofsTableOrderingComposer extends Composer<_$AppDatabase, $ProofsTable> {
  $$ProofsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get signedBy =>
      $composableBuilder(column: $table.signedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get capturedAt =>
      $composableBuilder(column: $table.capturedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => ColumnOrderings(column));
}

class $$ProofsTableAnnotationComposer extends Composer<_$AppDatabase, $ProofsTable> {
  $$ProofsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<Uint8List> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<Uint8List> get signature =>
      $composableBuilder(column: $table.signature, builder: (column) => column);

  GeneratedColumn<String> get signedBy =>
      $composableBuilder(column: $table.signedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get capturedAt =>
      $composableBuilder(column: $table.capturedAt, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);
}

class $$ProofsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProofsTable,
    ProofRow,
    $$ProofsTableFilterComposer,
    $$ProofsTableOrderingComposer,
    $$ProofsTableAnnotationComposer,
    $$ProofsTableCreateCompanionBuilder,
    $$ProofsTableUpdateCompanionBuilder,
    (ProofRow, BaseReferences<_$AppDatabase, $ProofsTable, ProofRow>),
    ProofRow,
    PrefetchHooks Function()> {
  $$ProofsTableTableManager(_$AppDatabase db, $ProofsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ProofsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ProofsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProofsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<Uint8List> photo = const Value.absent(),
            Value<Uint8List> signature = const Value.absent(),
            Value<String> signedBy = const Value.absent(),
            Value<DateTime> capturedAt = const Value.absent(),
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> accuracy = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProofsCompanion(
            id: id,
            missionId: missionId,
            photo: photo,
            signature: signature,
            signedBy: signedBy,
            capturedAt: capturedAt,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String missionId,
            required Uint8List photo,
            required Uint8List signature,
            required String signedBy,
            required DateTime capturedAt,
            Value<double?> latitude = const Value.absent(),
            Value<double?> longitude = const Value.absent(),
            Value<double?> accuracy = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ProofsCompanion.insert(
            id: id,
            missionId: missionId,
            photo: photo,
            signature: signature,
            signedBy: signedBy,
            capturedAt: capturedAt,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProofsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProofsTable,
    ProofRow,
    $$ProofsTableFilterComposer,
    $$ProofsTableOrderingComposer,
    $$ProofsTableAnnotationComposer,
    $$ProofsTableCreateCompanionBuilder,
    $$ProofsTableUpdateCompanionBuilder,
    (ProofRow, BaseReferences<_$AppDatabase, $ProofsTable, ProofRow>),
    ProofRow,
    PrefetchHooks Function()>;
typedef $$TrackPointsTableCreateCompanionBuilder = TrackPointsCompanion Function({
  required String id,
  required String missionId,
  required double latitude,
  required double longitude,
  required double accuracy,
  required DateTime recordedAt,
  Value<int> rowid,
});
typedef $$TrackPointsTableUpdateCompanionBuilder = TrackPointsCompanion Function({
  Value<String> id,
  Value<String> missionId,
  Value<double> latitude,
  Value<double> longitude,
  Value<double> accuracy,
  Value<DateTime> recordedAt,
  Value<int> rowid,
});

class $$TrackPointsTableFilterComposer extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnFilters(column));
}

class $$TrackPointsTableOrderingComposer extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => ColumnOrderings(column));
}

class $$TrackPointsTableAnnotationComposer extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get missionId =>
      $composableBuilder(column: $table.missionId, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt =>
      $composableBuilder(column: $table.recordedAt, builder: (column) => column);
}

class $$TrackPointsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TrackPointsTable,
    TrackRow,
    $$TrackPointsTableFilterComposer,
    $$TrackPointsTableOrderingComposer,
    $$TrackPointsTableAnnotationComposer,
    $$TrackPointsTableCreateCompanionBuilder,
    $$TrackPointsTableUpdateCompanionBuilder,
    (TrackRow, BaseReferences<_$AppDatabase, $TrackPointsTable, TrackRow>),
    TrackRow,
    PrefetchHooks Function()> {
  $$TrackPointsTableTableManager(_$AppDatabase db, $TrackPointsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TrackPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TrackPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> missionId = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<double> accuracy = const Value.absent(),
            Value<DateTime> recordedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TrackPointsCompanion(
            id: id,
            missionId: missionId,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            recordedAt: recordedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String missionId,
            required double latitude,
            required double longitude,
            required double accuracy,
            required DateTime recordedAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              TrackPointsCompanion.insert(
            id: id,
            missionId: missionId,
            latitude: latitude,
            longitude: longitude,
            accuracy: accuracy,
            recordedAt: recordedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TrackPointsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TrackPointsTable,
    TrackRow,
    $$TrackPointsTableFilterComposer,
    $$TrackPointsTableOrderingComposer,
    $$TrackPointsTableAnnotationComposer,
    $$TrackPointsTableCreateCompanionBuilder,
    $$TrackPointsTableUpdateCompanionBuilder,
    (TrackRow, BaseReferences<_$AppDatabase, $TrackPointsTable, TrackRow>),
    TrackRow,
    PrefetchHooks Function()>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTable,
    SettingRow,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
    SettingRow,
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTable,
    SettingRow,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
    SettingRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MissionsTableTableManager get missions => $$MissionsTableTableManager(_db, _db.missions);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
  $$ProofsTableTableManager get proofs => $$ProofsTableTableManager(_db, _db.proofs);
  $$TrackPointsTableTableManager get trackPoints =>
      $$TrackPointsTableTableManager(_db, _db.trackPoints);
  $$SettingsTableTableManager get settings => $$SettingsTableTableManager(_db, _db.settings);
}

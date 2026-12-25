import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Missions as the server last described them, plus the view the worker sees
/// once their own unsent actions are applied on top.
@DataClassName('MissionRow')
class Missions extends Table {
  TextColumn get id => text()();
  IntColumn get version => integer()();
  TextColumn get serverJson => text()();
  TextColumn get viewJson => text()();
  DateTimeColumn get windowStart => dateTime()();

  /// False until the worker opens a mission that arrived while working.
  BoolColumn get seen => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Where an outgoing action stands.
enum OutboxState {
  pending,
  sending,

  /// The dispatcher changed the mission. Waits for the worker's decision.
  conflict,

  /// The server refused it. Waits for the worker's decision.
  rejected,
  done,

  /// The worker chose the dispatcher's version. Kept as a trace.
  discarded;

  bool get isOpen => index <= rejected.index;
}

@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get missionId => text()();
  TextColumn get type => text()();
  TextColumn get payload => text()();
  IntColumn get baseVersion => integer()();
  DateTimeColumn get occurredAt => dateTime()();
  BoolColumn get insists => boolean().withDefault(const Constant(false))();
  TextColumn get state => textEnum<OutboxState>()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get error => text().nullable()();
  TextColumn get conflictJson => text().nullable()();
  BoolColumn get canOverride => boolean().withDefault(const Constant(false))();
  DateTimeColumn get finishedAt => dateTime().nullable()();
}

/// Photos and signatures live inside the encrypted database, not in files.
@DataClassName('ProofRow')
class Proofs extends Table {
  TextColumn get id => text()();
  TextColumn get missionId => text()();
  BlobColumn get photo => blob()();
  BlobColumn get signature => blob()();
  TextColumn get signedBy => text()();
  DateTimeColumn get capturedAt => dateTime()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  RealColumn get accuracy => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TrackRow')
class TrackPoints extends Table {
  TextColumn get id => text()();
  TextColumn get missionId => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Missions, Outbox, Proofs, TrackPoints, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement('CREATE INDEX outbox_open ON outbox (state, seq)');
          await customStatement('CREATE INDEX outbox_mission ON outbox (mission_id, seq)');
        },
      );

  Future<String?> readSetting(String key) async =>
      (await (select(settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watchSetting(String key) => (select(settings)..where((s) => s.key.equals(key)))
      .watchSingleOrNull()
      .map((row) => row?.value);

  Future<void> writeSetting(String key, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}

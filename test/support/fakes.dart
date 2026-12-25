import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:missiora/core/database/app_database.dart';
import 'package:missiora/core/security/secure_store.dart';
import 'package:missiora/features/missions/data/mission_store.dart';
import 'package:missiora/features/proof/data/photo_source.dart';
import 'package:missiora/features/proof/domain/proof.dart';
import 'package:missiora/features/sync/data/sync_engine.dart';
import 'package:missiora/features/tracking/data/position_source.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_dispatcher_api.dart';
import 'package:sqlite3/open.dart';

/// Host tests use the SQLite that ships with Windows. Encryption is checked on
/// a device, in integration_test/.
void useHostSqlite() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  if (Platform.isWindows) {
    open.overrideFor(OperatingSystem.windows, () => DynamicLibrary.open('winsqlite3.dll'));
  }
}

class TestClock {
  DateTime now = DateTime(2026, 12, 25, 9, 20);
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

class MemorySecureStore implements SecureStore {
  final Map<String, String> values = {};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class FakePositionSource implements PositionSource {
  LocationAccess state = LocationAccess.granted;
  Fix? fix = Fix(36.8155, 10.1819, 8, DateTime(2026, 12, 25, 9, 20));
  StreamController<Fix>? controller;
  int streams = 0;

  @override
  Future<LocationAccess> access() async => state;
  @override
  Future<LocationAccess> request() async => state;
  @override
  Future<Fix?> current() async => state == LocationAccess.granted ? fix : null;
  @override
  Stream<Fix> track({required String title, required String text}) {
    streams++;
    controller = StreamController<Fix>(onCancel: () => controller = null);
    return controller!.stream;
  }

  @override
  Future<void> openSettings(LocationAccess problem) async {}
}

/// A valid 1 x 1 image.
final tinyPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

class FakePhotoSource implements PhotoSource {
  FakePhotoSource([Uint8List? photo]) : photo = photo ?? tinyPng;
  Uint8List? photo;
  bool broken = false;
  @override
  Future<Uint8List?> take() async => broken ? throw StateError('no camera') : photo;
  @override
  Future<Uint8List?> recover() async => null;
}

Proof buildProof(String missionId, {String id = 'proof-1'}) => Proof(
      id: id,
      missionId: missionId,
      photo: Uint8List.fromList(List.generate(300, (i) => i % 256)),
      signature: tinyPng,
      signedBy: 'R. Mansour',
      capturedAt: DateTime(2026, 12, 25, 9, 30),
      latitude: 36.8155,
      longitude: 10.1819,
      accuracy: 6,
    );

/// A phone with its own store, connected to a shared mock backend.
class Phone {
  Phone(this.backend, this.clock, {AppDatabase? db, String user = 'driver'})
      : db = db ?? AppDatabase(NativeDatabase.memory()),
        api = MockDispatcherApi(backend)..workerId = MockBackend.workers[user]!.id {
    store = MissionStore(this.db, now: clock.call);
    engine = SyncEngine(
      store: store,
      api: api,
      now: clock.call,
      random: Random(1),
      onSessionExpired: () => expired++,
    );
    engine.notices.listen(notices.add);
  }

  final MockBackend backend;
  final TestClock clock;
  final AppDatabase db;
  final MockDispatcherApi api;
  late final MissionStore store;
  late final SyncEngine engine;
  final List<MissionNotice> notices = [];
  int expired = 0;

  Future<Map<OutboxState, int>> states() async {
    final counts = <OutboxState, int>{};
    for (final row in await db.select(db.outbox).get()) {
      counts.update(row.state, (n) => n + 1, ifAbsent: () => 1);
    }
    return counts;
  }

  Future<void> close() async {
    await engine.close();
    await db.close();
  }
}

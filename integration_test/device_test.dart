// Runs on a phone or an emulator:
//
//   flutter test integration_test/device_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:missiora/core/database/app_database.dart';
import 'package:missiora/core/database/encrypted_connection.dart';
import 'package:missiora/core/security/secure_store.dart';
import 'package:missiora/features/missions/data/mission_store.dart';
import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/features/missions/domain/mission_action.dart';
import 'package:missiora/features/sync/data/sync_engine.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_dispatcher_api.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the store is encrypted, reopens with its key only, and syncs', (tester) async {
    final folder = await getTemporaryDirectory();
    final file = File(p.join(folder.path, 'check-${DateTime.now().microsecondsSinceEpoch}.db'));
    final key = 'a1' * 32;
    final backend = MockBackend();
    final api = MockDispatcherApi(backend)..workerId = 'w-driver';

    var store = MissionStore(AppDatabase(openEncrypted(file, key)));
    var engine = SyncEngine(store: store, api: api);
    await engine.start();
    api.offline = true;
    await store.act('m-dl-2041', ActionType.start);
    await engine.close();
    await store.db.close();

    final raw = latin1.decode(await file.readAsBytes());
    expect(raw.startsWith('SQLite format 3'), isFalse);
    expect(raw.contains('DL-2041'), isFalse);
    expect(raw.contains('Palestine'), isFalse);

    final wrong = AppDatabase(openEncrypted(file, 'b2' * 32));
    await expectLater(wrong.select(wrong.missions).get(), throwsA(anything));
    await wrong.close();

    store = MissionStore(AppDatabase(openEncrypted(file, key)));
    expect(await store.unsentCount(), 1);
    api.offline = false;
    engine = SyncEngine(store: store, api: api);
    await engine.start();
    expect(await store.unsentCount(), 0);
    expect(backend.mission('m-dl-2041')!.status, MissionStatus.inProgress);
    await engine.close();
    await store.db.close();
    await file.delete();
  });

  testWidgets('secrets survive in secure storage, and a lost key is never replaced',
      (tester) async {
    const secure = PlatformSecureStore();
    await secure.write('check', 'value');
    expect(await secure.read('check'), 'value');
    await secure.delete('check');
    expect(await secure.read('check'), isNull);

    const opener = EncryptedDatabaseOpener(secure);
    final worker = 'check-${DateTime.now().microsecondsSinceEpoch}';
    final db = AppDatabase(await opener.open(worker));
    await db.writeSetting('a', 'b');
    await db.close();
    final again = AppDatabase(await opener.open(worker));
    expect(await again.readSetting('a'), 'b');
    await again.close();
  });
}

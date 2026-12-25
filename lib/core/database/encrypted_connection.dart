import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

import '../security/secure_store.dart';

/// Opens one SQLCipher file per worker, so a shared phone never mixes work.
///
/// The 256-bit key is random, created on first use and kept in the Android
/// Keystore or the iOS Keychain.
class EncryptedDatabaseOpener {
  const EncryptedDatabaseOpener(this._store);

  final SecureStore _store;

  Future<QueryExecutor> open(String workerId) async {
    final directory = await getApplicationSupportDirectory();
    final name = sha256.convert(utf8.encode(workerId)).toString().substring(0, 16);
    final file = File(p.join(directory.path, 'work-$name.db'));
    final key = await _keyFor(name, fileExists: file.existsSync());
    return openEncrypted(file, key);
  }

  Future<String> _keyFor(String name, {required bool fileExists}) async {
    final slot = 'db-key-$name';
    final existing = await _store.read(slot);
    if (existing != null) return existing;
    // Creating a new key for an existing file would lock the worker's unsent
    // actions away without a word.
    if (fileExists) throw const DatabaseKeyMissingException();
    final random = Random.secure();
    final key = [
      for (var i = 0; i < 32; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    await _store.write(slot, key);
    return key;
  }
}

class DatabaseKeyMissingException implements Exception {
  const DatabaseKeyMissingException();

  @override
  String toString() => 'The key of the encrypted database is missing from secure storage.';
}

/// [hexKey] is 64 hexadecimal characters.
QueryExecutor openEncrypted(File file, String hexKey) {
  assert(RegExp(r'^[0-9a-f]{64}$').hasMatch(hexKey));
  return NativeDatabase.createInBackground(
    file,
    isolateSetup: () async {
      if (Platform.isAndroid) {
        await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
        open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
      }
    },
    setup: (db) {
      // Plain SQLite ignores "PRAGMA key" silently. Refuse to go on without
      // SQLCipher rather than write readable data.
      if (db.select('PRAGMA cipher_version').isEmpty) {
        throw StateError('SQLCipher is not available; refusing to store data unencrypted.');
      }
      db.execute("PRAGMA key = \"x'$hexKey'\"");
      db.select('SELECT count(*) FROM sqlite_master');
      db.execute('PRAGMA journal_mode = WAL');
      db.execute('PRAGMA synchronous = FULL');
    },
  );
}

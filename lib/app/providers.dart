import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show QueryExecutor;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../core/database/encrypted_connection.dart';
import '../core/security/secure_store.dart';
import '../features/auth/data/token_vault.dart';
import '../features/missions/data/mission_store.dart';
import '../features/notifications/data/push_service.dart';
import '../features/sync/domain/sync_status.dart';
import '../features/tracking/data/position_source.dart';
import 'backend.dart';
import 'workspace.dart';

final configProvider = Provider<AppConfig>((ref) => const AppConfig.fromEnvironment());

/// Replaced at start-up, once the preferences are loaded.
final preferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

/// Identifies this installation to the server. Random, tied to nothing else.
final deviceIdProvider = Provider<String>((ref) => throw UnimplementedError());

final secureStoreProvider = Provider<SecureStore>((ref) => const PlatformSecureStore());

final vaultProvider = Provider<TokenVault>((ref) => TokenVault(ref.watch(secureStoreProvider)));

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final positionSourceProvider = Provider<PositionSource>((ref) => const GeolocatorPositionSource());

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref.watch(configProvider)));

/// Opens the encrypted store of one worker.
final databaseOpenerProvider = Provider<Future<QueryExecutor> Function(String workerId)>(
    (ref) => EncryptedDatabaseOpener(ref.watch(secureStoreProvider)).open);

final backendProvider = Provider<Backend>((ref) {
  final config = ref.watch(configProvider);
  if (!config.isMock) {
    return Backend.rest(
      baseUrl: config.apiBaseUrl,
      vault: ref.watch(vaultProvider),
      deviceId: ref.watch(deviceIdProvider),
    );
  }
  final backend = Backend.mock(ref.watch(preferencesProvider), ref.watch(clockProvider));
  // The mock needs no network, but it must behave as if it did.
  ref.listen(
    networkProvider,
    (_, up) => backend.mock!.unplugged = up.valueOrNull == false,
    fireImmediately: true,
  );
  return backend;
});

/// Whether the phone reports any network. The server may still be unreachable.
final networkProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool up(List<ConnectivityResult> r) => r.any((e) => e != ConnectivityResult.none);
  yield up(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(up);
});

final missionsProvider = StreamProvider<List<MissionItem>>((ref) async* {
  final workspace = await ref.watch(workspaceProvider.future);
  yield* workspace.store.watchAll();
});

final missionProvider = Provider.family<AsyncValue<MissionItem?>, String>((ref, id) => ref
    .watch(missionsProvider)
    .whenData((items) => items.where((i) => i.mission.id == id).firstOrNull));

final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final workspace = await ref.watch(workspaceProvider.future);
  yield workspace.engine.status;
  yield* workspace.engine.statuses;
});

/// Actions on the phone that the server has not confirmed.
final unsentCountProvider = Provider<int>(
    (ref) => ref.watch(missionsProvider).valueOrNull?.fold<int>(0, (n, i) => n + i.unsent) ?? 0);

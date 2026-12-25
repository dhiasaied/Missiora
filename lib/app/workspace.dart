import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/dispatcher_api.dart';
import '../features/auth/data/session_controller.dart';
import '../features/auth/domain/session.dart';
import '../features/missions/data/mission_store.dart';
import '../features/missions/domain/mission_action.dart';
import '../features/proof/domain/proof.dart';
import '../features/sync/data/sync_engine.dart';
import '../features/tracking/data/tracking_controller.dart';
import 'providers.dart';

/// Everything that belongs to one signed-in worker: the encrypted store, the
/// sync engine, the live connection and the tracking.
final workspaceProvider = FutureProvider<Workspace>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session is! SignedIn) {
    // Nobody is signed in: consumers simply keep waiting.
    return Completer<Workspace>().future;
  }
  var disposed = false;
  Workspace? workspace;
  ref.onDispose(() {
    disposed = true;
    unawaited(workspace?.close());
  });

  final executor = await ref.read(databaseOpenerProvider)(session.worker.id);
  final backend = ref.read(backendProvider);
  final now = ref.read(clockProvider);
  final store = MissionStore(AppDatabase(executor), now: now);
  final engine = SyncEngine(
    store: store,
    api: backend.api,
    now: now,
    onSessionExpired: () => unawaited(ref.read(sessionProvider.notifier).expire()),
  );
  workspace = Workspace._(
    worker: session.worker,
    store: store,
    engine: engine,
    realtime: backend.openRealtime(),
    tracking: TrackingController(
      store: store,
      source: ref.read(positionSourceProvider),
      onBatchReady: engine.sync,
    ),
  );
  if (disposed) {
    await workspace.close();
  } else {
    workspace._start();
    ref.listen(networkProvider, (before, after) {
      if (after.valueOrNull == true && before?.valueOrNull == false) {
        unawaited(engine.networkReturned());
      } else if (after.valueOrNull == false) {
        // Fails at once, which is how the screens learn that we are offline.
        unawaited(engine.sync());
      }
    });
    unawaited(ref.read(pushServiceProvider).attach(backend.api, onMessage: engine.sync));
  }
  return workspace;
});

class Workspace {
  Workspace._({
    required this.worker,
    required this.store,
    required this.engine,
    required this.realtime,
    required this.tracking,
  });

  final Worker worker;
  final MissionStore store;
  final SyncEngine engine;
  final RealtimeChannel realtime;
  final TrackingController tracking;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  void _start() {
    _subscriptions
      ..add(realtime.events.listen((e) => unawaited(engine.receive(e))))
      // Whatever was missed while disconnected comes through the cursor.
      ..add(realtime.connected.where((up) => up).listen((_) => unawaited(engine.sync())));
    unawaited(engine.start());
    realtime.connect();
    tracking.start();
  }

  void onForeground() {
    realtime.connect();
    unawaited(engine.networkReturned());
  }

  /// In the background Firebase Cloud Messaging takes over from the WebSocket.
  void onBackground() => realtime.disconnect();

  /// Saves on the phone first, then tries to send.
  Future<bool> act(String missionId, ActionType type,
      [Map<String, dynamic> payload = const {}]) async {
    final saved = await store.act(missionId, type, payload);
    if (saved) unawaited(engine.sync());
    return saved;
  }

  Future<bool> completeWithProof(Proof proof) async {
    final saved = await store.completeWithProof(proof);
    if (saved) unawaited(engine.sync());
    return saved;
  }

  Future<void> resolve(String missionId, {required bool keepMine}) async {
    await (keepMine ? store.keepMine(missionId) : store.takeTheirs(missionId));
    unawaited(engine.sync());
  }

  Future<void> close() async {
    final stopped = engine.close();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await tracking.stop();
    await realtime.dispose();
    await stopped;
    await store.db.close();
  }
}

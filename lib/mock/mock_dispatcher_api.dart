import 'dart:async';

import '../core/network/dispatcher_api.dart';
import '../features/auth/domain/session.dart';
import '../features/missions/domain/mission.dart';
import '../features/missions/domain/mission_action.dart';
import '../features/proof/domain/proof.dart';
import '../features/tracking/domain/track_point.dart';
import 'mock_backend.dart';

/// MOCK. Answers the app from a [MockBackend] in the same process.
class MockDispatcherApi implements DispatcherApi {
  MockDispatcherApi(this.backend, {this.latency = Duration.zero});

  final MockBackend backend;
  final Duration latency;

  /// Pretends the network is gone.
  bool offline = false;

  /// The phone itself has no network. Kept apart from [offline] so that the
  /// switch in the mock panel stays where the worker left it.
  bool unplugged = false;

  /// The next answers are lost after the server has done its work, which is
  /// the case idempotency keys exist for.
  int loseResponses = 0;

  /// The next calls fail with "server busy".
  int busyResponses = 0;

  /// The next answers cannot be read, as after an incompatible server update.
  int garbledResponses = 0;

  String? workerId;

  Future<T> _call<T>(T Function(String workerId) body) async {
    await _reach();
    final id = workerId;
    if (id == null) throw const SessionExpiredException();
    final result = body(id);
    if (loseResponses > 0) {
      loseResponses--;
      throw const OfflineException();
    }
    if (garbledResponses > 0) {
      garbledResponses--;
      throw const FormatException('garbled');
    }
    return result;
  }

  Future<void> _reach() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (offline || unplugged) throw const OfflineException();
    if (busyResponses > 0) {
      busyResponses--;
      throw const ServerBusyException();
    }
  }

  @override
  Future<SignInResult> signIn(String username, String password) async {
    await _reach();
    final result = backend.signIn(username, password);
    if (result == null) throw const BadCredentialsException();
    workerId = result.worker.id;
    return result;
  }

  @override
  Future<void> signOut() async => workerId = null;

  @override
  Future<MissionChanges> changes(String? cursor) => _call((id) {
        final c = backend.changes(id, cursor);
        return MissionChanges(cursor: c.cursor, missions: c.missions, reset: c.reset);
      });

  @override
  Future<Mission> submit(MissionAction action) =>
      _call((id) => switch (backend.submit(id, action)) {
            MockApplied(:final mission) => mission,
            MockConflict(:final mission, :final canOverride) =>
              throw ConflictException(mission, canOverride: canOverride),
            MockRejected(:final code) => throw RejectedException(code),
          });

  @override
  Future<Mission> uploadProof(MissionAction action, Proof proof) => submit(action);

  @override
  Future<void> sendTrack(List<TrackPoint> points) =>
      _call((_) => backend.trackIds.addAll(points.map((p) => p.id)));

  @override
  Future<void> registerDevice({required String pushToken, required String locale}) => _call((_) {});
}

/// MOCK. Delivers [MockBackend] events without a socket.
class MockRealtimeChannel implements RealtimeChannel {
  MockRealtimeChannel(this.api);

  final MockDispatcherApi api;
  final _events = StreamController<RealtimeEvent>.broadcast();
  final _connected = StreamController<bool>.broadcast();
  StreamSubscription<MockEvent>? _subscription;

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<bool> get connected => _connected.stream;

  @override
  void connect() {
    final id = api.workerId;
    if (id == null || _subscription != null) return;
    _subscription = api.backend.eventsFor(id).listen((e) {
      if (!api.offline && !api.unplugged) _events.add(RealtimeEvent(id: e.id, mission: e.mission));
    });
    _connected.add(true);
  }

  @override
  void disconnect() {
    _subscription?.cancel();
    _subscription = null;
    if (!_connected.isClosed) _connected.add(false);
  }

  @override
  Future<void> dispose() async {
    disconnect();
    await _events.close();
    await _connected.close();
  }
}

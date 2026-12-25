import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missiora/core/database/app_database.dart';
import 'package:missiora/core/network/dispatcher_api.dart';
import 'package:missiora/core/network/rest_dispatcher_api.dart';
import 'package:missiora/features/auth/data/token_vault.dart';
import 'package:missiora/features/missions/data/mission_store.dart';
import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/features/missions/domain/mission_action.dart';
import 'package:missiora/features/realtime/data/web_socket_realtime_channel.dart';
import 'package:missiora/features/sync/data/sync_engine.dart';
import 'package:missiora/features/tracking/domain/track_point.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_http_server.dart';

import '../support/fakes.dart';

/// The real HTTP and WebSocket clients against the mock server, over real
/// sockets on this machine.
void main() {
  setUpAll(useHostSqlite);

  late TestClock clock;
  late MockBackend backend;
  late MockHttpServer server;
  late TokenVault vault;
  late RestDispatcherApi api;

  setUp(() async {
    clock = TestClock();
    backend = MockBackend(now: clock.call);
    server = await MockHttpServer.start(backend);
    vault = TokenVault(MemorySecureStore());
    api = RestDispatcherApi(
        baseUrl: '${server.baseUrl}/', vault: vault, deviceId: 'phone-1', now: clock.call);
  });
  tearDown(() => server.stop());

  Future<void> signIn() async =>
      vault.saveTokens((await api.signIn('driver', MockBackend.password)).tokens);

  MissionAction action(ActionType type, String mission, {String id = 'a1'}) =>
      MissionAction(id: id, missionId: mission, type: type, baseVersion: 1, occurredAt: clock.now);

  test('sign-in returns the worker and refuses a wrong password', () async {
    final result = await api.signIn('driver', MockBackend.password);
    expect(result.worker.role, WorkerRole.driver);
    await expectLater(api.signIn('driver', 'wrong'), throwsA(isA<BadCredentialsException>()));
  });

  test('five requests with an expired token share one renewal', () async {
    await signIn();
    clock.advance(const Duration(hours: 1));
    await Future.wait([for (var i = 0; i < 5; i++) api.changes(null)]);
    expect(server.refreshCalls, 1);
  });

  test('a token refused early by the server is renewed and the request repeated', () async {
    await signIn();
    final old = await vault.tokens();
    backend.revokeAll();
    backend.adoptSession('w-driver', (await vault.tokens())!); // the refresh token still works …
    server.backend.authenticate(old!.access);
    clock.advance(const Duration(minutes: 14, seconds: 45));
    expect((await api.changes(null)).missions, hasLength(4));
    expect((await vault.tokens())!.access, isNot(old.access));
  });

  test('a refused renewal ends the session', () async {
    await signIn();
    backend.revokeAll();
    await expectLater(api.changes(null), throwsA(isA<SessionExpiredException>()));
  });

  test('no server means offline, never signed out', () async {
    await signIn();
    clock.advance(const Duration(hours: 1));
    await server.stop();
    await expectLater(api.changes(null), throwsA(isA<OfflineException>()));
    expect(await vault.tokens(), isNotNull);
  });

  test('a captive portal page is treated as offline', () async {
    final portal = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => portal.close(force: true));
    portal.listen((r) => r.response
      ..headers.contentType = ContentType.html
      ..write('<html>Welcome to the hotel Wi-Fi</html>')
      ..close());
    final lost = RestDispatcherApi(
        baseUrl: 'http://127.0.0.1:${portal.port}', vault: vault, deviceId: 'x', now: clock.call);
    await signIn();
    await expectLater(lost.changes(null), throwsA(isA<OfflineException>()));
  });

  test('busy answers carry the delay asked by the server', () async {
    final busy = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => busy.close(force: true));
    busy.listen((r) => r.response
      ..statusCode = 503
      ..headers.set('retry-after', '30')
      ..close());
    final other = RestDispatcherApi(
        baseUrl: 'http://127.0.0.1:${busy.port}', vault: vault, deviceId: 'x', now: clock.call);
    await signIn();
    await expectLater(
        other.changes(null),
        throwsA(isA<ServerBusyException>()
            .having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 30))));
  });

  test('conflicts and refusals keep their details', () async {
    await signIn();
    backend.reassign('m-dl-2042');
    await expectLater(
        api.submit(action(ActionType.accept, 'm-dl-2042')),
        throwsA(isA<ConflictException>()
            .having((e) => e.canOverride, 'canOverride', isTrue)
            .having((e) => e.mission.status, 'status', MissionStatus.reassigned)));
    await expectLater(api.submit(action(ActionType.accept, 'unknown')),
        throwsA(isA<RejectedException>().having((e) => e.code, 'code', 'mission_not_found')));
  });

  test('a proof travels as a multipart request, applied once', () async {
    await signIn();
    await api.submit(action(ActionType.start, 'm-dl-2041', id: 's1'));
    final proofAction = MissionAction(
      id: 'p1',
      missionId: 'm-dl-2041',
      type: ActionType.proof,
      baseVersion: 2,
      occurredAt: clock.now,
      payload: const {'proofId': 'proof-1'},
    );
    final mission = await api.uploadProof(proofAction, buildProof('m-dl-2041'));
    expect(mission.proofId, 'proof-1');
    await api.uploadProof(proofAction, buildProof('m-dl-2041'));
    expect(backend.proofsReceived, 1);
    expect(server.log, contains('PUT /v1/missions/m-dl-2041/proofs/proof-1'));
  });

  test('positions and the device are accepted', () async {
    await signIn();
    await api.sendTrack([
      TrackPoint(
          id: 't1',
          missionId: 'm-dl-2041',
          latitude: 36.8,
          longitude: 10.1,
          accuracy: 5,
          recordedAt: clock.now),
    ]);
    expect(backend.trackIds, {'t1'});
    await api.registerDevice(pushToken: 'token', locale: 'ar');
    expect(server.log.last, 'PUT /v1/devices/phone-1');
  });

  group('live connection', () {
    late WebSocketRealtimeChannel channel;
    setUp(() async {
      await signIn();
      channel = WebSocketRealtimeChannel(
        url: WebSocketRealtimeChannel.forApi(
                baseUrl: '${server.baseUrl}', accessToken: api.accessToken)
            .url,
        accessToken: api.accessToken,
        firstDelay: const Duration(milliseconds: 20),
        random: Random(1),
      );
    });
    tearDown(() => channel.dispose());

    test('delivers an assignment and never puts the token in the address', () async {
      final ready = channel.connected.firstWhere((up) => up);
      channel.connect();
      await ready;
      final event = channel.events.first;
      final mission = backend.assignNew(WorkerRole.driver);
      expect((await event).mission.id, mission.id);
      expect(channel.url.toString(), isNot(contains('mock-access')));
      expect(channel.url.scheme, 'ws');
    });

    test('comes back after a cut', () async {
      final ready = channel.connected.firstWhere((up) => up);
      channel.connect();
      await ready;
      final again = channel.connected.firstWhere((up) => up);
      await server.dropSockets();
      await again;
      final event = channel.events.first;
      backend.setPriority('m-dl-2042', MissionPriority.urgent);
      expect((await event).mission.priority, MissionPriority.urgent);
    });

    test('renews a token the server refuses', () async {
      final tokens = (await vault.tokens())!;
      backend.revokeAll();
      // Only the refresh token is known to the server from here on.
      backend.adoptSession('w-driver', tokens);
      clock.advance(const Duration(minutes: 14, seconds: 59));
      final ready = channel.connected.firstWhere((up) => up);
      channel.connect();
      await ready.timeout(const Duration(seconds: 5));
      expect(server.refreshCalls, 1);
    });
  });

  test('reception, reassignment, offline work and synchronization over HTTP', () async {
    await signIn();
    final store = MissionStore(AppDatabase(NativeDatabase.memory()), now: clock.call);
    final engine = SyncEngine(store: store, api: api, now: clock.call);
    final channel =
        WebSocketRealtimeChannel.forApi(baseUrl: '${server.baseUrl}', accessToken: api.accessToken);
    final notices = <MissionNotice>[];
    engine.notices.listen(notices.add);
    channel.events.listen(engine.receive);
    await engine.start();
    final ready = channel.connected.firstWhere((up) => up);
    channel.connect();
    await ready;

    backend.assignNew(WorkerRole.driver);
    backend.reassign('m-dl-2043');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await engine.sync();
    expect(notices.map((n) => n.change), [MissionChange.assigned, MissionChange.reassignedAway]);

    final port = server.baseUrl.port;
    await server.stop();
    await store.act('m-dl-2041', ActionType.start);
    for (final t in (await store.find('m-dl-2041'))!.targets) {
      await store.act('m-dl-2041', ActionType.scan, {'targetId': t.id});
    }
    await store.completeWithProof(buildProof('m-dl-2041'));
    await engine.sync();
    expect(await store.unsentCount(), 5);

    server = await MockHttpServer.start(backend, port: port);
    await engine.networkReturned();
    expect(await store.unsentCount(), 0);
    expect(backend.mission('m-dl-2041')!.status, MissionStatus.completed);

    await channel.dispose();
    await engine.close();
    await store.db.close();
  });
}

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/dispatcher_api.dart';
import '../core/network/rest_dispatcher_api.dart';
import '../features/auth/data/token_vault.dart';
import '../features/auth/domain/session.dart';
import '../features/realtime/data/web_socket_realtime_channel.dart';
import '../mock/mock_backend.dart';
import '../mock/mock_dispatcher_api.dart';

/// The server side as the app sees it: a real one, or the labelled mock.
class Backend {
  Backend._(this.api, this.openRealtime, this.mock);

  factory Backend.rest({
    required String baseUrl,
    required TokenVault vault,
    required String deviceId,
  }) {
    final api = RestDispatcherApi(baseUrl: baseUrl, vault: vault, deviceId: deviceId);
    return Backend._(
      api,
      () => WebSocketRealtimeChannel.forApi(baseUrl: baseUrl, accessToken: api.accessToken),
      null,
    );
  }

  /// The mock keeps its state in the preferences so that a restart does not
  /// undo what the worker did. It holds invented data only.
  factory Backend.mock(SharedPreferences preferences, DateTime Function() now) {
    const key = 'mock-backend';
    Timer? save;
    late final MockBackend server;
    server = MockBackend(
      now: now,
      onChanged: () {
        save?.cancel();
        save = Timer(const Duration(milliseconds: 200),
            () => unawaited(preferences.setString(key, server.export())));
      },
    );
    final saved = preferences.getString(key);
    if (saved != null) {
      try {
        server.import(saved);
      } catch (_) {
        server.seed();
      }
    }
    final api = MockDispatcherApi(server, latency: const Duration(milliseconds: 350));
    return Backend._(api, () => MockRealtimeChannel(api), api);
  }

  /// For tests.
  factory Backend.withMock(MockDispatcherApi api) =>
      Backend._(api, () => MockRealtimeChannel(api), api);

  final DispatcherApi api;
  final RealtimeChannel Function() openRealtime;

  /// Null when a real server is configured.
  final MockDispatcherApi? mock;

  void resume(Worker worker, AuthTokens tokens) => mock?.workerId = worker.id;
}

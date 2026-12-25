import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../features/missions/domain/mission_action.dart';
import 'mock_backend.dart';

/// MOCK. Puts a [MockBackend] behind the HTTP and WebSocket contract of
/// `docs/api/contract.ts`, so the real network client can be run against it.
class MockHttpServer {
  MockHttpServer._(this._server, this.backend) {
    _server.listen((request) => unawaited(_handle(request)));
  }

  static Future<MockHttpServer> start(MockBackend backend, {int port = 0, Object? address}) async =>
      MockHttpServer._(
        await HttpServer.bind(address ?? InternetAddress.loopbackIPv4, port),
        backend,
      );

  final HttpServer _server;
  final MockBackend backend;
  final Set<WebSocket> _sockets = {};

  /// Every request line received, for tests and the console.
  final List<String> log = [];
  int refreshCalls = 0;

  Uri get baseUrl => Uri.parse('http://127.0.0.1:${_server.port}');

  Future<void> _handle(HttpRequest request) async {
    final path = request.uri.path;
    log.add('${request.method} $path');
    try {
      if (path == '/v1/realtime') return await _realtime(request);
      if (request.method == 'POST' && path == '/v1/auth/token') return await _token(request);
      if (request.method == 'POST' && path == '/v1/auth/refresh') return await _refresh(request);

      final header = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
      final workerId = backend.authenticate(header.replaceFirst('Bearer ', ''));
      if (workerId == null) return await _send(request, 401, {'code': 'unauthorized'});

      final parts = request.uri.pathSegments;
      switch ((request.method, parts)) {
        case ('POST', ['v1', 'auth', 'sign-out']):
          return await _send(request, 204);
        case ('GET', ['v1', 'missions', 'changes']):
          final c = backend.changes(workerId, request.uri.queryParameters['cursor']);
          return await _send(request, 200, {
            'cursor': c.cursor,
            'reset': c.reset,
            'missions': [for (final m in c.missions) m.toJson()],
          });
        case ('POST', ['v1', 'missions', final id, 'actions']):
          return await _submit(request, workerId, id, await _json(request));
        case ('PUT', ['v1', 'missions', final id, 'proofs', _]):
          return await _submit(request, workerId, id, await _proofAction(request));
        case ('POST', ['v1', 'tracking']):
          final body = await _json(request);
          backend.trackIds.addAll([
            for (final p in body['points'] as List) (p as Map)['id'] as String,
          ]);
          return await _send(request, 204);
        case ('PUT', ['v1', 'devices', _]):
          return await _send(request, 204);
        default:
          return await _send(request, 404, {'code': 'not_found'});
      }
    } on FormatException {
      await _send(request, 400, {'code': 'bad_request'});
    }
  }

  Future<void> _token(HttpRequest request) async {
    final body = await _json(request);
    final result = backend.signIn('${body['username']}', '${body['password']}');
    if (result == null) return _send(request, 401, {'code': 'bad_credentials'});
    return _send(request, 200, {
      ..._tokens(result.tokens),
      'worker': result.worker.toJson(),
    });
  }

  Future<void> _refresh(HttpRequest request) async {
    refreshCalls++;
    final body = await _json(request);
    final tokens = backend.refresh('${body['refreshToken']}');
    if (tokens == null) return _send(request, 401, {'code': 'refresh_refused'});
    return _send(request, 200, _tokens(tokens));
  }

  Map<String, dynamic> _tokens(dynamic tokens) => {
        'accessToken': tokens.access,
        'refreshToken': tokens.refresh,
        'expiresAt': (tokens.expiresAt as DateTime).toUtc().toIso8601String(),
      };

  Future<void> _submit(
      HttpRequest request, String workerId, String missionId, Map<String, dynamic> body) {
    final action = MissionAction.fromJson(missionId, body);
    if (request.headers.value('Idempotency-Key') != action.id) {
      return _send(request, 400, {'code': 'idempotency_key_mismatch'});
    }
    return switch (backend.submit(workerId, action)) {
      MockApplied(:final mission) => _send(request, 200, {'mission': mission.toJson()}),
      MockConflict(:final mission, :final canOverride) => _send(request, 409, {
          'code': 'mission_changed',
          'canOverride': canOverride,
          'mission': mission.toJson(),
        }),
      MockRejected(:final code) => _send(request, 422, {'code': code}),
    };
  }

  /// Reads the `action` field out of a multipart body. The files are measured
  /// by their presence only; the mock does not store them.
  Future<Map<String, dynamic>> _proofAction(HttpRequest request) async {
    final bytes = await request.fold<List<int>>([], (all, chunk) => all..addAll(chunk));
    final text = latin1.decode(bytes);
    if (!text.contains('name="photo"') || !text.contains('name="signature"')) {
      throw const FormatException('Missing files');
    }
    final at = text.indexOf('name="action"');
    final from = text.indexOf('\r\n\r\n', at) + 4;
    final json = utf8.decode(latin1.encode(text.substring(from, text.indexOf('\r\n--', from))));
    return jsonDecode(json) as Map<String, dynamic>;
  }

  Future<void> _realtime(HttpRequest request) async {
    final socket = await WebSocketTransformer.upgrade(request);
    _sockets.add(socket);
    StreamSubscription<MockEvent>? events;
    // The token travels in the first message, never in the URL.
    socket.listen(
      (message) {
        final json = jsonDecode('$message') as Map<String, dynamic>;
        if (json['type'] != 'auth') return;
        final workerId = backend.authenticate(json['token'] as String?);
        if (workerId == null) {
          socket.close(4401, 'unauthorized');
          return;
        }
        events ??= backend.eventsFor(workerId).listen((e) => socket.add(jsonEncode(e.toJson())));
        socket.add(jsonEncode({'type': 'ready'}));
      },
      onDone: () {
        events?.cancel();
        _sockets.remove(socket);
      },
      cancelOnError: true,
    );
  }

  static Future<Map<String, dynamic>> _json(HttpRequest request) async =>
      jsonDecode(await utf8.decoder.bind(request).join()) as Map<String, dynamic>;

  static Future<void> _send(HttpRequest request, int status, [Object? body]) async {
    final response = request.response..statusCode = status;
    if (body != null) {
      response.headers.contentType = ContentType.json;
      response.write(jsonEncode(body));
    }
    await response.close();
  }

  /// Cuts every open socket, as a lost connection would.
  Future<void> dropSockets() async {
    for (final s in _sockets.toList()) {
      await s.close(1001);
    }
  }

  Future<void> stop() async {
    await dropSockets();
    await _server.close(force: true);
  }
}

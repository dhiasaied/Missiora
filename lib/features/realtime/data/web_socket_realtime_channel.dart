import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/dispatcher_api.dart';

/// WebSocket connection that comes back by itself while the app is open.
class WebSocketRealtimeChannel implements RealtimeChannel {
  WebSocketRealtimeChannel({
    required this.url,
    required this.accessToken,
    this.firstDelay = const Duration(seconds: 1),
    Random? random,
  }) : _random = random ?? Random();

  factory WebSocketRealtimeChannel.forApi({
    required String baseUrl,
    required Future<String> Function({String? refused}) accessToken,
    Duration firstDelay = const Duration(seconds: 1),
  }) {
    final base = Uri.parse(baseUrl);
    return WebSocketRealtimeChannel(
      url: base.replace(
        scheme: base.scheme == 'https' ? 'wss' : 'ws',
        path:
            '${base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path}/v1/realtime',
      ),
      accessToken: accessToken,
      firstDelay: firstDelay,
    );
  }

  static const _refusedCode = 4401;
  static const _longestDelay = Duration(minutes: 1);

  final Uri url;
  final Future<String> Function({String? refused}) accessToken;
  final Duration firstDelay;
  final Random _random;

  final _events = StreamController<RealtimeEvent>.broadcast();
  final _connected = StreamController<bool>.broadcast();
  WebSocketChannel? _socket;
  Timer? _retry;
  bool _wanted = false;
  int _failures = 0;
  int _generation = 0;
  String? _refusedToken;

  @override
  Stream<RealtimeEvent> get events => _events.stream;

  @override
  Stream<bool> get connected => _connected.stream;

  @override
  void connect() {
    if (_wanted) return;
    _wanted = true;
    _failures = 0;
    unawaited(_open());
  }

  Future<void> _open() async {
    final generation = ++_generation;
    String? token;
    try {
      token = await accessToken(refused: _refusedToken);
      if (!_wanted || generation != _generation) return;
      final socket = WebSocketChannel.connect(url);
      _socket = socket;
      await socket.ready;
      if (!_wanted || generation != _generation) {
        await socket.sink.close();
        return;
      }
      socket.stream.listen(
        _receive,
        onError: (_) {},
        onDone: () {
          if (generation != _generation) return;
          _refusedToken = socket.closeCode == _refusedCode ? token : null;
          _lost();
        },
      );
      socket.sink.add(jsonEncode({'type': 'auth', 'token': token}));
    } on SessionExpiredException {
      // The sync engine reports this; there is nothing to retry.
      _wanted = false;
    } catch (_) {
      if (generation == _generation) _lost();
    }
  }

  void _receive(dynamic message) {
    try {
      final json = jsonDecode(message as String) as Map<String, dynamic>;
      switch (json['type']) {
        case 'ready':
          _failures = 0;
          _connected.add(true);
        case 'mission.changed':
          _events.add(RealtimeEvent.fromJson(json));
      }
    } catch (_) {
      // A message this version does not understand. The next pull through the
      // cursor brings whatever it announced.
    }
  }

  void _lost() {
    _socket = null;
    if (_events.isClosed) return;
    _connected.add(false);
    if (!_wanted) return;
    final wait = firstDelay * pow(2, min(_failures++, 6)).toInt();
    final capped = wait > _longestDelay ? _longestDelay : wait;
    _retry?.cancel();
    _retry = Timer(capped * (0.8 + _random.nextDouble() * 0.4), () => unawaited(_open()));
  }

  @override
  void disconnect() {
    _wanted = false;
    _generation++;
    _retry?.cancel();
    _socket?.sink.close();
    _socket = null;
    if (!_connected.isClosed) _connected.add(false);
  }

  @override
  Future<void> dispose() async {
    disconnect();
    await _events.close();
    await _connected.close();
  }
}

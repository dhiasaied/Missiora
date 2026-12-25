import 'dart:convert';

import '../../../core/security/secure_store.dart';
import '../domain/session.dart';

/// Tokens and the signed-in worker, in secure storage.
class TokenVault {
  TokenVault(this._store);

  static const _tokensKey = 'session-tokens';
  static const _workerKey = 'session-worker';

  final SecureStore _store;
  AuthTokens? _cached;

  Future<AuthTokens?> tokens() async {
    if (_cached != null) return _cached;
    final raw = await _store.read(_tokensKey);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return _cached = AuthTokens(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  Future<void> saveTokens(AuthTokens tokens) async {
    _cached = tokens;
    await _store.write(
      _tokensKey,
      jsonEncode({
        'access': tokens.access,
        'refresh': tokens.refresh,
        'expiresAt': tokens.expiresAt.toUtc().toIso8601String(),
      }),
    );
  }

  Future<Worker?> worker() async {
    final raw = await _store.read(_workerKey);
    return raw == null ? null : Worker.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveWorker(Worker worker) => _store.write(_workerKey, jsonEncode(worker.toJson()));

  /// Forgets the session. Database keys stay, so unsent work stays readable
  /// for the same worker.
  Future<void> clear() async {
    _cached = null;
    await _store.delete(_tokensKey);
    await _store.delete(_workerKey);
  }
}

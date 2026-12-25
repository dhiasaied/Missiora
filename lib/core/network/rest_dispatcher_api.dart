import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../features/auth/data/token_vault.dart';
import '../../features/auth/domain/session.dart';
import '../../features/missions/domain/mission.dart';
import '../../features/missions/domain/mission_action.dart';
import '../../features/proof/domain/proof.dart';
import '../../features/tracking/domain/track_point.dart';
import 'dispatcher_api.dart';

/// Talks to the backend described in `docs/api/contract.ts`.
class RestDispatcherApi implements DispatcherApi {
  RestDispatcherApi({
    required String baseUrl,
    required this.vault,
    required this.deviceId,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        _dio = Dio(BaseOptions(
          baseUrl: baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
          connectTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 20),
          validateStatus: (_) => true,
          headers: {'Accept': 'application/json'},
        ));

  /// Renewing slightly early avoids a request that is bound to fail.
  static const _renewBefore = Duration(seconds: 30);

  final TokenVault vault;
  final String deviceId;
  final DateTime Function() _now;
  final Dio _dio;
  Future<AuthTokens>? _renewal;

  @override
  Future<SignInResult> signIn(String username, String password) async {
    final response =
        await _send('POST', '/v1/auth/token', data: {'username': username, 'password': password});
    if (response.statusCode == 401) throw const BadCredentialsException();
    final body = _body(response);
    return SignInResult(
      Worker.fromJson((body['worker'] as Map).cast<String, dynamic>()),
      _tokens(body),
    );
  }

  @override
  Future<void> signOut() => _authorized('POST', '/v1/auth/sign-out');

  @override
  Future<MissionChanges> changes(String? cursor) async {
    final body = _body(await _authorized('GET', '/v1/missions/changes',
        query: {if (cursor != null) 'cursor': cursor}));
    return MissionChanges(
      cursor: body['cursor'] as String,
      reset: body['reset'] as bool? ?? false,
      missions: [
        for (final m in body['missions'] as List)
          Mission.fromJson((m as Map).cast<String, dynamic>()),
      ],
    );
  }

  @override
  Future<Mission> submit(MissionAction action) async => _mission(await _authorized(
        'POST',
        '/v1/missions/${Uri.encodeComponent(action.missionId)}/actions',
        data: () => action.toJson(),
        idempotencyKey: action.id,
      ));

  @override
  Future<Mission> uploadProof(MissionAction action, Proof proof) async =>
      _mission(await _authorized(
        'PUT',
        '/v1/missions/${Uri.encodeComponent(action.missionId)}/proofs/${Uri.encodeComponent(proof.id)}',
        // Built per attempt: a multipart body can be read only once.
        data: () => FormData.fromMap({
          'action': jsonEncode(action.toJson()),
          'metadata': jsonEncode(proof.metadata()),
          'photo': MultipartFile.fromBytes(proof.photo,
              filename: 'photo.jpg', contentType: DioMediaType('image', 'jpeg')),
          'signature': MultipartFile.fromBytes(proof.signature,
              filename: 'signature.png', contentType: DioMediaType('image', 'png')),
        }),
        idempotencyKey: action.id,
      ));

  @override
  Future<void> sendTrack(List<TrackPoint> points) => _authorized('POST', '/v1/tracking',
      data: () => {
            'points': [for (final p in points) p.toJson()]
          });

  @override
  Future<void> registerDevice({required String pushToken, required String locale}) => _authorized(
        'PUT',
        '/v1/devices/${Uri.encodeComponent(deviceId)}',
        data: () => {
          'pushToken': pushToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'locale': locale,
        },
      );

  /// An access token that is valid now, renewed when needed.
  Future<String> accessToken({String? refused}) async {
    final tokens = await vault.tokens();
    if (tokens == null) throw const SessionExpiredException();
    final fresh = _now().add(_renewBefore).isBefore(tokens.expiresAt);
    if (fresh && tokens.access != refused) return tokens.access;
    // Refresh tokens work once: concurrent callers must share one renewal.
    final renewal = _renewal ??= _renew(tokens).whenComplete(() => _renewal = null);
    return (await renewal).access;
  }

  Future<AuthTokens> _renew(AuthTokens old) async {
    final response = await _send('POST', '/v1/auth/refresh', data: {'refreshToken': old.refresh});
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const SessionExpiredException();
    }
    final tokens = _tokens(_body(response));
    await vault.saveTokens(tokens);
    return tokens;
  }

  Future<Response<dynamic>> _authorized(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object Function()? data,
    String? idempotencyKey,
  }) async {
    Future<Response<dynamic>> attempt(String token) => _send(
          method,
          path,
          query: query,
          data: data?.call(),
          headers: {
            'Authorization': 'Bearer $token',
            if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey,
          },
        );

    final token = await accessToken();
    var response = await attempt(token);
    if (response.statusCode == 401) {
      response = await attempt(await accessToken(refused: token));
      if (response.statusCode == 401) throw const SessionExpiredException();
    }
    _check(response);
    return response;
  }

  Future<Response<dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? data,
    Map<String, dynamic>? headers,
  }) async {
    try {
      return await _dio.request<dynamic>(path,
          data: data, queryParameters: query, options: Options(method: method, headers: headers));
    } on DioException {
      // Every status is accepted above, so an exception means no usable answer.
      throw const OfflineException();
    }
  }

  Map<String, dynamic> _body(Response<dynamic> response) {
    _check(response);
    final data = response.data;
    // A captive portal answers 200 with a web page.
    if (data is! Map) throw const OfflineException();
    return data.cast<String, dynamic>();
  }

  Mission _mission(Response<dynamic> response) =>
      Mission.fromJson((_body(response)['mission'] as Map).cast<String, dynamic>());

  void _check(Response<dynamic> response) {
    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return;
    final data = response.data;
    final body = data is Map ? data.cast<String, dynamic>() : const <String, dynamic>{};
    if (status == 409 && body['mission'] is Map) {
      throw ConflictException(
        Mission.fromJson((body['mission'] as Map).cast<String, dynamic>()),
        canOverride: body['canOverride'] as bool? ?? false,
      );
    }
    if (status == 408 || status == 425 || status == 429 || status >= 500) {
      final seconds = int.tryParse(response.headers.value('retry-after') ?? '');
      throw ServerBusyException(retryAfter: seconds == null ? null : Duration(seconds: seconds));
    }
    if (status >= 300 && status < 400) throw const OfflineException();
    throw RejectedException(body['code'] as String? ?? 'http_$status');
  }

  static AuthTokens _tokens(Map<String, dynamic> body) => AuthTokens(
        access: body['accessToken'] as String,
        refresh: body['refreshToken'] as String,
        expiresAt: DateTime.parse(body['expiresAt'] as String),
      );
}

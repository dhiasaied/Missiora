import '../../missions/domain/mission.dart';

class Worker {
  const Worker({required this.id, required this.name, required this.role, required this.site});

  final String id;
  final String name;
  final WorkerRole role;

  /// Depot, warehouse or hotel the worker belongs to.
  final String site;

  factory Worker.fromJson(Map<String, dynamic> json) => Worker(
        id: json['id'] as String,
        name: json['name'] as String,
        role: WorkerRole.parse(json['role'] as String?),
        site: json['site'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'role': role.name, 'site': site};
}

class AuthTokens {
  const AuthTokens({required this.access, required this.refresh, required this.expiresAt});

  final String access;
  final String refresh;
  final DateTime expiresAt;
}

class SignInResult {
  const SignInResult(this.worker, this.tokens);

  final Worker worker;
  final AuthTokens tokens;
}

sealed class SessionState {
  const SessionState();
}

class SessionRestoring extends SessionState {
  const SessionRestoring();
}

class SignedOut extends SessionState {
  const SignedOut({this.expired = false});

  /// True when the server refused to renew the session. Work queued on the
  /// phone is kept and is sent after the same worker signs in again.
  final bool expired;
}

class SignedIn extends SessionState {
  const SignedIn(this.worker);

  final Worker worker;
}

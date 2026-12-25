import '../../features/auth/domain/session.dart';
import '../../features/missions/domain/mission.dart';
import '../../features/missions/domain/mission_action.dart';
import '../../features/proof/domain/proof.dart';
import '../../features/tracking/domain/track_point.dart';

/// Everything the app asks of the Dispatcher AI backend over REST.
///
/// Two implementations exist: `RestDispatcherApi` for a real server and
/// `MockDispatcherApi`, which answers from memory. The wire format is described
/// in `docs/api/contract.ts`.
abstract interface class DispatcherApi {
  Future<SignInResult> signIn(String username, String password);

  /// Tells the server to forget this session. Best effort.
  Future<void> signOut();

  /// Missions changed since [cursor]; everything when [cursor] is null.
  Future<MissionChanges> changes(String? cursor);

  /// Returns the mission as the server sees it after the action.
  Future<Mission> submit(MissionAction action);

  /// Uploads evidence. [action] carries the idempotency key.
  Future<Mission> uploadProof(MissionAction action, Proof proof);

  Future<void> sendTrack(List<TrackPoint> points);

  Future<void> registerDevice({required String pushToken, required String locale});
}

class MissionChanges {
  const MissionChanges({required this.cursor, required this.missions, this.reset = false});

  final String cursor;
  final List<Mission> missions;

  /// The cursor was unknown and [missions] is a full snapshot.
  final bool reset;
}

/// Pushes from the dispatcher while the app is open.
abstract interface class RealtimeChannel {
  Stream<RealtimeEvent> get events;

  /// Emits true once the server has accepted the connection.
  Stream<bool> get connected;

  void connect();
  void disconnect();
  Future<void> dispose();
}

class RealtimeEvent {
  const RealtimeEvent({required this.id, required this.mission});

  final String id;
  final Mission mission;

  factory RealtimeEvent.fromJson(Map<String, dynamic> json) => RealtimeEvent(
        id: json['eventId'] as String,
        mission: Mission.fromJson((json['mission'] as Map).cast<String, dynamic>()),
      );
}

sealed class ApiException implements Exception {
  const ApiException();
}

/// No answer from the server. Nothing is known about what it received.
class OfflineException extends ApiException {
  const OfflineException();
}

/// The server answered that it cannot help right now (429 or 5xx).
class ServerBusyException extends ApiException {
  const ServerBusyException({this.retryAfter});

  final Duration? retryAfter;
}

/// Wrong user name or password.
class BadCredentialsException extends ApiException {
  const BadCredentialsException();
}

/// The session is over and could not be renewed.
class SessionExpiredException extends ApiException {
  const SessionExpiredException();
}

/// The dispatcher changed the mission in a way that contradicts the action.
class ConflictException extends ApiException {
  const ConflictException(this.mission, {required this.canOverride});

  final Mission mission;
  final bool canOverride;
}

/// The server understood the request and refused it.
class RejectedException extends ApiException {
  const RejectedException(this.code);

  final String code;

  @override
  String toString() => 'RejectedException($code)';
}

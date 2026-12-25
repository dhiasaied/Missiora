import 'mission.dart';

enum ActionType {
  accept,
  start,
  scan,
  reportIssue,
  proof,
  complete;

  static ActionType parse(String name) => values.byName(name);
}

/// Reasons a worker can pick when a mission cannot go on.
enum IssueReason { nobodyThere, wrongAddress, damaged, missingItem, noAccess, other }

/// One thing a worker did. Created on the phone, sent to the server later.
///
/// [id] doubles as the idempotency key: sending the same action twice has the
/// effect of sending it once.
class MissionAction {
  const MissionAction({
    required this.id,
    required this.missionId,
    required this.type,
    required this.baseVersion,
    required this.occurredAt,
    this.payload = const {},
    this.override = false,
  });

  final String id;
  final String missionId;
  final ActionType type;

  /// Version of the mission the worker was looking at.
  final int baseVersion;
  final DateTime occurredAt;
  final Map<String, dynamic> payload;

  /// Set when the worker chose "keep my work" on a conflict.
  final bool override;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'baseVersion': baseVersion,
        'occurredAt': occurredAt.toUtc().toIso8601String(),
        'payload': payload,
        'override': override,
      };

  factory MissionAction.fromJson(String missionId, Map<String, dynamic> json) => MissionAction(
        id: json['id'] as String,
        missionId: missionId,
        type: ActionType.parse(json['type'] as String),
        baseVersion: (json['baseVersion'] as num).toInt(),
        occurredAt: DateTime.parse(json['occurredAt'] as String),
        payload: (json['payload'] as Map? ?? const {}).cast<String, dynamic>(),
        override: json['override'] as bool? ?? false,
      );
}

/// The rules of a mission's life. The phone, the mock backend and the tests all
/// use this one definition.
abstract final class MissionRules {
  static bool allows(Mission mission, ActionType type) => switch (type) {
        ActionType.accept => mission.status == MissionStatus.assigned,
        ActionType.start =>
          mission.status == MissionStatus.accepted || mission.status == MissionStatus.issue,
        ActionType.scan => mission.status == MissionStatus.inProgress,
        ActionType.reportIssue =>
          mission.status == MissionStatus.accepted || mission.status == MissionStatus.inProgress,
        ActionType.proof => mission.status == MissionStatus.inProgress,
        ActionType.complete => mission.status == MissionStatus.inProgress &&
            mission.allScanned &&
            (!mission.proofRequired || mission.proofId != null),
      };

  /// The mission after [action], whether or not the rules allow it. Used to
  /// show local work on top of the last known server copy.
  static Mission apply(Mission mission, MissionAction action) => switch (action.type) {
        ActionType.accept => mission.copyWith(status: MissionStatus.accepted),
        ActionType.start => mission.copyWith(status: MissionStatus.inProgress, clearIssue: true),
        ActionType.scan => mission.copyWith(scannedIds: {
            ...mission.scannedIds,
            action.payload['targetId'] as String,
          }),
        ActionType.reportIssue => mission.copyWith(
            status: MissionStatus.issue,
            issueReason: action.payload['reason'] as String?,
            issueNote: action.payload['note'] as String?,
          ),
        ActionType.proof => mission.copyWith(proofId: action.payload['proofId'] as String),
        ActionType.complete => mission.copyWith(status: MissionStatus.completed),
      };
}

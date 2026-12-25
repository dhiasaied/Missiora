import '../../missions/domain/mission.dart';
import '../../missions/domain/mission_action.dart';
import '../domain/scan_validator.dart';

sealed class ScanFeedback {
  const ScanFeedback();
  bool get isGood => false;
}

class ScanSaved extends ScanFeedback {
  const ScanSaved(this.mission, this.target, {required this.allDone});
  final Mission mission;
  final ScanTarget target;
  final bool allDone;
  @override
  bool get isGood => true;
}

class ScanRepeated extends ScanFeedback {
  const ScanRepeated(this.target);
  final ScanTarget target;
}

class ScanElsewhere extends ScanFeedback {
  const ScanElsewhere(this.mission);
  final Mission mission;
}

class ScanTooEarly extends ScanFeedback {
  const ScanTooEarly(this.mission);
  final Mission mission;
}

class ScanRefused extends ScanFeedback {
  const ScanRefused();
}

/// Turns a code into an action. Works on what is stored on the phone.
class ScanService {
  const ScanService({required this.missions, required this.act});

  final List<Mission> missions;
  final Future<bool> Function(String missionId, ActionType type, Map<String, dynamic> payload) act;

  /// Without [missionId] the code itself says which mission it is for.
  Future<ScanFeedback> submit(String code, {String? missionId}) async {
    final open = [
      for (final m in missions)
        if (m.status.isOpen) m
    ]
      // The same bin can serve two orders: the one under way comes first.
      ..sort((a, b) => _rank(a).compareTo(_rank(b)));
    final Mission? mission;
    if (missionId != null) {
      mission = open.where((m) => m.id == missionId).firstOrNull;
    } else {
      mission = open
              .where((m) =>
                  m.status == MissionStatus.inProgress &&
                  ScanValidator.check(code, m) is ScanAccepted)
              .firstOrNull ??
          ScanValidator.find(code, open);
    }
    if (mission == null) return const ScanRefused();

    switch (ScanValidator.check(code, mission, others: open)) {
      case ScanUnknown():
        return const ScanRefused();
      case ScanOtherMission(mission: final other):
        return ScanElsewhere(other);
      case ScanAlreadyDone(:final target):
        return ScanRepeated(target);
      case ScanAccepted(:final target):
        if (mission.status != MissionStatus.inProgress) return ScanTooEarly(mission);
        final saved = await act(mission.id, ActionType.scan, {'targetId': target.id});
        if (!saved) return ScanRepeated(target);
        return ScanSaved(mission, target,
            allDone: mission.scannedCount + 1 >= mission.targets.length);
    }
  }

  static int _rank(Mission m) => m.status == MissionStatus.inProgress ? 0 : 1;
}

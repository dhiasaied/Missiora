import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../missions/domain/mission.dart';

sealed class ScanResult {
  const ScanResult();
}

class ScanAccepted extends ScanResult {
  const ScanAccepted(this.target);
  final ScanTarget target;
}

class ScanAlreadyDone extends ScanResult {
  const ScanAlreadyDone(this.target);
  final ScanTarget target;
}

/// A valid code, but for another mission on this phone.
class ScanOtherMission extends ScanResult {
  const ScanOtherMission(this.mission);
  final Mission mission;
}

class ScanUnknown extends ScanResult {
  const ScanUnknown();
}

/// Checks a code against the missions stored on the phone. Needs no network.
abstract final class ScanValidator {
  static const maxLength = 128;

  /// Salted with the mission id so equal codes never share a hash.
  static String hash(String missionId, String code) =>
      sha256.convert(utf8.encode('$missionId:${normalize(code)}')).toString();

  static String normalize(String code) => code.trim().toUpperCase();

  static ScanResult check(String code, Mission mission, {Iterable<Mission> others = const []}) {
    if (code.trim().isEmpty || code.length > maxLength) return const ScanUnknown();
    final target = _match(code, mission);
    if (target != null) {
      return mission.scannedIds.contains(target.id)
          ? ScanAlreadyDone(target)
          : ScanAccepted(target);
    }
    for (final other in others) {
      if (other.id != mission.id && _match(code, other) != null) {
        return ScanOtherMission(other);
      }
    }
    return const ScanUnknown();
  }

  /// Missions among [missions] that expect [code].
  static Mission? find(String code, Iterable<Mission> missions) {
    if (code.trim().isEmpty || code.length > maxLength) return null;
    return missions.where((m) => _match(code, m) != null).firstOrNull;
  }

  static ScanTarget? _match(String code, Mission mission) {
    final digest = hash(mission.id, code);
    return mission.targets.where((t) => t.codeHash == digest).firstOrNull;
  }
}

import 'dart:async';
import 'dart:convert';

import '../features/auth/domain/session.dart';
import '../features/missions/domain/mission.dart';
import '../features/missions/domain/mission_action.dart';
import 'mock_missions.dart';

/// MOCK. Stands in for the Dispatcher AI backend, which was not available when
/// this app was written.
///
/// It keeps real rules (versions, idempotency keys, conflicts, token expiry) so
/// the app is exercised the way a server would exercise it. It contains no
/// artificial intelligence: "dispatcher" decisions are triggered by hand from
/// the mock panel, the mock server console or a test.
///
/// Pure Dart: it runs inside the app, inside tests and behind
/// `tool/mock_server.dart`.
class MockBackend {
  MockBackend({
    DateTime Function()? now,
    this.accessLifetime = const Duration(minutes: 15),
    Iterable<Mission>? missions,
    this.onChanged,
  }) : _now = now ?? DateTime.now {
    seed(missions);
  }

  static const password = 'missiora';
  static const workers = <String, Worker>{
    'driver':
        Worker(id: 'w-driver', name: 'Sami Trabelsi', role: WorkerRole.driver, site: 'Tunis Nord'),
    'picker':
        Worker(id: 'w-picker', name: 'Ines Gharbi', role: WorkerRole.picker, site: 'Radès B2'),
    'hotel': Worker(id: 'w-hotel', name: 'Nour Ayari', role: WorkerRole.hotel, site: 'Gammarth'),
  };

  /// Someone else on the team, used as the target of reassignments.
  static const colleague = 'w-colleague';

  final DateTime Function() _now;
  final Duration accessLifetime;
  final void Function()? onChanged;

  final Map<String, _Record> _records = {};
  final Set<String> _processed = {};
  final Map<String, ({String workerId, DateTime expiresAt})> _access = {};
  final Map<String, String> _refresh = {};
  final _events = StreamController<MockEvent>.broadcast();
  final Set<String> trackIds = {};
  int _sequence = 0;
  int _counter = 0;

  /// Requests that changed something, counted once per idempotency key.
  int appliedActions = 0;
  int proofsReceived = 0;

  Stream<MockEvent> eventsFor(String workerId) =>
      _events.stream.where((e) => e.workerId == workerId);

  void seed([Iterable<Mission>? missions]) {
    _records.clear();
    for (final mission in missions ?? buildMockMissions(_now())) {
      _records[mission.id] = _Record(mission, _workerFor(mission.role), ++_sequence);
    }
  }

  static String _workerFor(WorkerRole role) => workers.values.firstWhere((w) => w.role == role).id;

  // Sessions ------------------------------------------------------------

  SignInResult? signIn(String username, String secret) {
    final worker = workers[username.trim().toLowerCase()];
    if (worker == null || secret != password) return null;
    return SignInResult(worker, _issue(worker.id));
  }

  /// Refresh tokens work once, then are replaced.
  AuthTokens? refresh(String token) {
    final workerId = _refresh.remove(token);
    return workerId == null ? null : _issue(workerId);
  }

  AuthTokens _issue(String workerId) {
    final n = ++_counter;
    final stamp = _now().microsecondsSinceEpoch;
    final tokens = AuthTokens(
      access: 'mock-access-$n-$stamp',
      refresh: 'mock-refresh-$n-$stamp',
      expiresAt: _now().add(accessLifetime),
    );
    _access[tokens.access] = (workerId: workerId, expiresAt: tokens.expiresAt);
    _refresh[tokens.refresh] = workerId;
    return tokens;
  }

  String? authenticate(String? accessToken) {
    final entry = _access[accessToken];
    if (entry == null || !_now().isBefore(entry.expiresAt)) return null;
    return entry.workerId;
  }

  void revokeAll() {
    _access.clear();
    _refresh.clear();
  }

  // Missions ------------------------------------------------------------

  ({String cursor, bool reset, List<Mission> missions}) changes(String workerId, String? cursor) {
    final from = int.tryParse(cursor ?? '');
    final reset = from == null || from > _sequence;
    return (
      cursor: '$_sequence',
      reset: reset,
      missions: [
        for (final r in _records.values)
          if (r.concerns(workerId) && (reset || r.sequence > from)) r.viewFor(workerId),
      ],
    );
  }

  Mission? mission(String id) => _records[id]?.mission;

  MockOutcome submit(String workerId, MissionAction action) {
    final record = _records[action.missionId];
    if (record == null || !record.concerns(workerId)) {
      return const MockRejected('mission_not_found');
    }
    if (_processed.contains(action.id)) return MockApplied(record.viewFor(workerId));

    final mission = record.mission;
    if (action.type == ActionType.scan &&
        !mission.targets.any((t) => t.id == action.payload['targetId'])) {
      return const MockRejected('unknown_scan_target');
    }

    final contradicted = record.workerId != workerId || !MissionRules.allows(mission, action.type);
    if (contradicted) {
      final canOverride = mission.status != MissionStatus.completed;
      if (!action.override || !canOverride) {
        return MockConflict(record.viewFor(workerId), canOverride: canOverride);
      }
      record.assignTo(workerId);
    }
    _processed.add(action.id);
    appliedActions++;
    if (action.type == ActionType.proof) proofsReceived++;
    _write(record, MissionRules.apply(mission, action));
    return MockApplied(record.viewFor(workerId));
  }

  // Dispatcher decisions, triggered by hand ------------------------------

  Mission assignNew(WorkerRole role) {
    final mission = buildIncomingMission(role, ++_counter, _now());
    final record = _Record(mission, _workerFor(role), ++_sequence);
    _records[mission.id] = record;
    _publish(record);
    return mission;
  }

  void reassign(String missionId, {String to = colleague}) {
    final record = _records[missionId]!;
    record.assignTo(to);
    _write(record, record.mission.copyWith(status: MissionStatus.assigned));
    _publish(record);
  }

  void setPriority(String missionId, MissionPriority priority) {
    final record = _records[missionId]!;
    _write(record, record.mission.copyWith(priority: priority));
    _publish(record);
  }

  void cancel(String missionId) {
    final record = _records[missionId]!;
    _write(record, record.mission.copyWith(status: MissionStatus.cancelled));
    _publish(record);
  }

  /// Missions a worker still has to do, as the server sees them.
  List<Mission> openFor(String workerId) => [
        for (final r in _records.values)
          if (r.workerId == workerId && r.mission.status.isOpen) r.mission,
      ];

  void _write(_Record record, Mission next) {
    record
      ..mission = next.copyWith(version: record.mission.version + 1)
      ..sequence = ++_sequence;
    onChanged?.call();
  }

  void _publish(_Record record) {
    onChanged?.call();
    for (final workerId in record.everyone) {
      _events.add(MockEvent('evt-${record.sequence}', workerId, record.viewFor(workerId)));
    }
  }

  /// Sends the latest event for a mission a second time.
  void republish(String missionId) => _publish(_records[missionId]!);

  // Persistence, so the in-app mock survives a restart -------------------

  String export() => jsonEncode({
        'sequence': _sequence,
        'counter': _counter,
        'processed': _processed.toList(),
        'records': [for (final r in _records.values) r.toJson()],
      });

  void import(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    _sequence = map['sequence'] as int;
    _counter = map['counter'] as int;
    _processed
      ..clear()
      ..addAll((map['processed'] as List).cast<String>());
    _records.clear();
    for (final r in map['records'] as List) {
      final record = _Record.fromJson((r as Map).cast<String, dynamic>());
      _records[record.mission.id] = record;
    }
  }

  /// Rebuilds sessions after a restart of the in-app mock.
  void adoptSession(String workerId, AuthTokens tokens) {
    _access[tokens.access] = (workerId: workerId, expiresAt: tokens.expiresAt);
    _refresh[tokens.refresh] = workerId;
  }

  Future<void> close() => _events.close();
}

class MockEvent {
  const MockEvent(this.id, this.workerId, this.mission);

  final String id;
  final String workerId;
  final Mission mission;

  Map<String, dynamic> toJson() =>
      {'type': 'mission.changed', 'eventId': id, 'mission': mission.toJson()};
}

sealed class MockOutcome {
  const MockOutcome();
}

class MockApplied extends MockOutcome {
  const MockApplied(this.mission);
  final Mission mission;
}

class MockConflict extends MockOutcome {
  const MockConflict(this.mission, {required this.canOverride});
  final Mission mission;
  final bool canOverride;
}

class MockRejected extends MockOutcome {
  const MockRejected(this.code);
  final String code;
}

class _Record {
  _Record(this.mission, this.workerId, this.sequence, [Set<String>? previous])
      : previous = previous ?? {};

  Mission mission;
  String workerId;
  int sequence;

  /// Workers who had the mission before and must learn that they lost it.
  final Set<String> previous;

  Set<String> get everyone => {workerId, ...previous};

  bool concerns(String id) => everyone.contains(id);

  void assignTo(String id) {
    if (id == workerId) return;
    previous
      ..add(workerId)
      ..remove(id);
    workerId = id;
  }

  Mission viewFor(String id) =>
      id == workerId ? mission : mission.copyWith(status: MissionStatus.reassigned);

  Map<String, dynamic> toJson() => {
        'mission': mission.toJson(),
        'workerId': workerId,
        'sequence': sequence,
        'previous': previous.toList(),
      };

  factory _Record.fromJson(Map<String, dynamic> json) => _Record(
        Mission.fromJson((json['mission'] as Map).cast<String, dynamic>()),
        json['workerId'] as String,
        json['sequence'] as int,
        (json['previous'] as List).cast<String>().toSet(),
      );
}

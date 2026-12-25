import 'dart:async';
import 'dart:math';

import '../../../core/database/app_database.dart';
import '../../../core/network/dispatcher_api.dart';
import '../../missions/data/mission_store.dart';
import '../../missions/domain/mission.dart';
import '../../missions/domain/mission_action.dart';
import '../../tracking/domain/track_point.dart';
import '../domain/sync_status.dart';

/// Sends stored actions, then asks for news.
///
/// Actions of one mission leave in the order they were made. An action that
/// waits for a decision or a later attempt holds back its own mission only.
class SyncEngine {
  SyncEngine({
    required this.store,
    required this.api,
    this.onSessionExpired,
    DateTime Function()? now,
    Random? random,
  })  : _now = now ?? DateTime.now,
        _random = random ?? Random();

  static const cursorKey = 'missions-cursor';
  static const trackBatchSize = 100;
  static const _firstDelay = Duration(seconds: 2);
  static const _longestDelay = Duration(minutes: 5);

  final MissionStore store;
  final DispatcherApi api;
  final void Function()? onSessionExpired;
  final DateTime Function() _now;
  final Random _random;

  final _status = StreamController<SyncStatus>.broadcast();
  final _notices = StreamController<MissionNotice>.broadcast();
  SyncStatus _current = const SyncStatus();
  Future<void>? _running;
  bool _again = false;
  bool _closed = false;
  Timer? _timer;
  int _pullFailures = 0;

  SyncStatus get status => _current;
  Stream<SyncStatus> get statuses => _status.stream;

  /// What the dispatcher changed, once per change whatever the channel.
  Stream<MissionNotice> get notices => _notices.stream;

  Future<void> start() async {
    await store.recoverInterrupted();
    await store.purge();
    await sync();
  }

  /// The network is back: do not wait for the retry delays.
  Future<void> networkReturned() async {
    await store.clearDelays();
    await sync();
  }

  /// Runs one full exchange. Calls made meanwhile share one extra run.
  Future<void> sync() {
    if (_closed) return Future.value();
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      await _exchange();
    } while (_again && !_closed);
  }

  Future<void> _exchange() async {
    _timer?.cancel();
    _emit(_current.copyWith(busy: true));
    try {
      await _push();
      await _pull();
      await _pushTrack();
      _pullFailures = 0;
      _emit(SyncStatus(link: ServerLink.online, lastSuccess: _now()));
    } on SessionExpiredException {
      _emit(_current.copyWith(busy: false, link: ServerLink.signInNeeded));
      onSessionExpired?.call();
      return;
    } on OfflineException {
      _pullFailures++;
      _emit(_current.copyWith(busy: false, link: ServerLink.offline));
    } on ServerBusyException catch (e) {
      _pullFailures++;
      _emit(_current.copyWith(busy: false, link: ServerLink.busy));
      await _schedule(atLeast: e.retryAfter);
      return;
    } catch (_) {
      // A refused read or an answer this version cannot understand. Stored
      // actions are not affected.
      if (_closed) return;
      _pullFailures++;
      _emit(_current.copyWith(busy: false, link: ServerLink.busy));
    }
    await _schedule();
  }

  Future<void> _push() async {
    final waiting = <String>{};
    var busy = 0;
    while (!_closed) {
      final row = _next(await store.openActions(), waiting);
      if (row == null) return;
      await store.setSending(row);
      try {
        await store.confirm(row, await _deliver(row));
      } on ConflictException catch (e) {
        await store.setConflict(row, e.mission, canOverride: e.canOverride);
        waiting.add(row.missionId);
      } on RejectedException catch (e) {
        await store.setRejected(row, e.code);
        waiting.add(row.missionId);
      } on ServerBusyException catch (e) {
        await store.retryAt(row, _now().add(_delay(row.attempts, e.retryAfter)), 'busy');
        waiting.add(row.missionId);
        if (++busy >= 3) rethrow;
      } on OfflineException {
        await store.retryAt(row, _now().add(_delay(row.attempts)), 'offline');
        rethrow;
      } on SessionExpiredException {
        await store.release(row);
        rethrow;
      } catch (_) {
        // An answer this version cannot read. Later, and without holding back
        // the other missions.
        if (_closed) return;
        await store.retryAt(row, _now().add(_delay(row.attempts)), 'unreadable');
        waiting.add(row.missionId);
      }
    }
  }

  OutboxRow? _next(List<OutboxRow> rows, Set<String> waiting) {
    final blocked = {...waiting};
    for (final row in rows) {
      if (blocked.contains(row.missionId)) continue;
      final due = row.nextAttemptAt == null || !row.nextAttemptAt!.isAfter(_now());
      if (row.state == OutboxState.pending && due) return row;
      blocked.add(row.missionId);
    }
    return null;
  }

  Future<Mission> _deliver(OutboxRow row) async {
    final action = MissionStore.actionOf(row);
    if (action.type != ActionType.proof) return api.submit(action);
    final proof = await store.proof(action.payload['proofId'] as String);
    if (proof == null) throw const RejectedException('proof_missing');
    return api.uploadProof(action, proof);
  }

  Future<void> _pull() async {
    final cursor = await store.db.readSetting(cursorKey);
    final changes = await api.changes(cursor);
    final notices = <MissionNotice>[];
    await store.db.transaction(() async {
      for (final mission in changes.missions) {
        final notice = await store.merge(mission, force: changes.reset);
        if (notice == null) continue;
        if (notice.change == MissionChange.assigned && cursor != null) {
          await store.markNew(mission.id);
        }
        notices.add(notice);
      }
      if (changes.reset) await store.forgetAllExcept({for (final m in changes.missions) m.id});
      await store.db.writeSetting(cursorKey, changes.cursor);
    });
    // The very first list is not news.
    if (cursor != null) notices.forEach(_announce);
  }

  /// A message from the WebSocket. Safe to receive more than once.
  Future<void> receive(RealtimeEvent event) async {
    final notice = await store.merge(event.mission);
    if (notice == null) return;
    if (notice.change == MissionChange.assigned) await store.markNew(event.mission.id);
    _announce(notice);
  }

  void _announce(MissionNotice notice) {
    if (!_notices.isClosed) _notices.add(notice);
  }

  Future<void> _pushTrack() async {
    while (!_closed) {
      final rows = await store.trackBatch(trackBatchSize);
      if (rows.isEmpty) return;
      await api.sendTrack([
        for (final r in rows)
          TrackPoint(
            id: r.id,
            missionId: r.missionId,
            latitude: r.latitude,
            longitude: r.longitude,
            accuracy: r.accuracy,
            recordedAt: r.recordedAt,
          ),
      ]);
      await store.deleteTrack(rows.map((r) => r.id));
      if (rows.length < trackBatchSize) return;
    }
  }

  /// Wakes up for the earliest retry. Attempts never run out.
  Future<void> _schedule({Duration? atLeast}) async {
    if (_closed) return;
    final now = _now();
    Duration? wait;
    for (final row in await store.openActions()) {
      if (row.state != OutboxState.pending) continue;
      final at = row.nextAttemptAt;
      final left = at == null || at.isBefore(now) ? Duration.zero : at.difference(now);
      if (wait == null || left < wait) wait = left;
    }
    if (_pullFailures > 0) {
      final pull = _delay(_pullFailures - 1);
      if (wait == null || pull < wait) wait = pull;
    }
    if (wait == null) return;
    if (atLeast != null && wait < atLeast) wait = atLeast;
    if (wait < const Duration(seconds: 1)) wait = const Duration(seconds: 1);
    if (_closed) return;
    _timer?.cancel();
    _timer = Timer(wait, sync);
  }

  /// 2 s, 4 s, 8 s … up to 5 minutes, spread by 20 % so that a whole team does
  /// not come back in the same second.
  Duration _delay(int attempts, [Duration? asked]) {
    final base = _firstDelay * pow(2, min(attempts, 8)).toInt();
    final capped = base > _longestDelay ? _longestDelay : base;
    final spread = capped * (0.8 + _random.nextDouble() * 0.4);
    return asked != null && asked > spread ? asked : spread;
  }

  void _emit(SyncStatus status) {
    _current = status;
    if (!_status.isClosed) _status.add(status);
  }

  Future<void> close() async {
    _closed = true;
    _timer?.cancel();
    try {
      await _running;
    } catch (_) {}
    await _status.close();
    await _notices.close();
  }
}

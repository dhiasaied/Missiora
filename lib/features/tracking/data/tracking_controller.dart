import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../missions/data/mission_store.dart';
import '../../missions/domain/mission.dart';
import 'position_source.dart';

/// Records positions only while both are true: the worker agreed, and a mission
/// is in progress. Stops by itself as soon as one is not.
class TrackingController {
  TrackingController({
    required this.store,
    required this.source,
    this.onBatchReady,
    this.batchSize = 10,
  });

  static const consentKey = 'tracking-consent';

  final MissionStore store;
  final PositionSource source;
  final void Function()? onBatchReady;
  final int batchSize;

  /// Text of the Android notification, in the worker's language.
  ({String title, String text}) notification = (title: 'Missiora', text: '');

  final _active = StreamController<bool>.broadcast();
  final List<StreamSubscription<Object?>> _inputs = [];
  StreamSubscription<Fix>? _positions;
  String? _missionId;
  bool _consent = false;
  int _sinceLastBatch = 0;
  Future<void> _last = Future.value();

  bool get isActive => _positions != null;
  Stream<bool> get active => _active.stream;

  void start() {
    _inputs
      ..add(store.db.watchSetting(consentKey).listen((value) {
        _consent = value == 'yes';
        _queueUpdate();
      }))
      ..add(store.watchAll().listen((items) {
        _missionId = items
            .map((i) => i.mission)
            .where((m) => m.status == MissionStatus.inProgress)
            .firstOrNull
            ?.id;
        _queueUpdate();
      }));
  }

  /// Null until the worker has answered.
  static Stream<bool?> consentOf(MissionStore store) =>
      store.db.watchSetting(consentKey).map((v) => v == null ? null : v == 'yes');

  static Future<void> setConsent(MissionStore store, {required bool agreed}) =>
      store.db.writeSetting(consentKey, agreed ? 'yes' : 'no');

  /// Tries again after the permission has changed in the system settings.
  void recheck() => _queueUpdate();

  // One change at a time, so a quick start and stop cannot leave a stream open.
  void _queueUpdate() => _last = _last.then((_) => _update()).catchError((Object _) {});

  Future<void> _update() async {
    final wanted = _consent && _missionId != null;
    if (wanted && _positions == null) {
      if (await source.access() != LocationAccess.granted) return;
      _positions = source
          .track(title: notification.title, text: notification.text)
          .listen(_record, onError: (Object _) => unawaited(_stopStream()));
      _announce();
    } else if (!wanted) {
      await _stopStream();
    }
  }

  Future<void> _record(Fix fix) async {
    final missionId = _missionId;
    if (missionId == null || !_consent) return;
    await store.addTrackPoint(TrackPointsCompanion.insert(
      id: const Uuid().v4(),
      missionId: missionId,
      latitude: fix.latitude,
      longitude: fix.longitude,
      accuracy: fix.accuracy,
      recordedAt: fix.at,
    ));
    if (++_sinceLastBatch >= batchSize) {
      _sinceLastBatch = 0;
      onBatchReady?.call();
    }
  }

  Future<void> _stopStream() async {
    final positions = _positions;
    if (positions == null) return;
    _positions = null;
    await positions.cancel();
    _announce();
  }

  void _announce() {
    if (!_active.isClosed) _active.add(isActive);
  }

  Future<void> stop() async {
    for (final s in _inputs) {
      await s.cancel();
    }
    await _last;
    await _stopStream();
    await _active.close();
  }
}

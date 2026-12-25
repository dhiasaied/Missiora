import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../proof/domain/proof.dart';
import '../domain/mission.dart';
import '../domain/mission_action.dart';

/// What a server copy changed for the worker.
enum MissionChange { assigned, reassignedAway, cancelled, updated }

class MissionNotice {
  const MissionNotice(this.change, this.mission);

  final MissionChange change;
  final Mission mission;
}

/// A mission together with the state of the worker's own actions on it.
class MissionItem {
  const MissionItem({
    required this.mission,
    required this.isNew,
    this.unsent = 0,
    this.needsDecision = false,
  });

  final Mission mission;
  final bool isNew;

  /// Actions stored on the phone and not yet confirmed by the server.
  final int unsent;
  final bool needsDecision;
}

/// The single place where missions and outgoing actions are written.
///
/// Rules:
///  * an action and its effect on the mission are saved in one transaction;
///  * a server copy older than the stored one is ignored, which is what makes
///    WebSocket, push and pull deliver the same news only once;
///  * nothing leaves the outbox except after a server confirmation or a choice
///    made by the worker.
class MissionStore {
  MissionStore(this.db, {DateTime Function()? now, String Function()? newId})
      : _now = now ?? DateTime.now,
        _newId = newId ?? const Uuid().v4;

  static const keepFinishedFor = Duration(days: 7);

  final AppDatabase db;
  final DateTime Function() _now;
  final String Function() _newId;

  static const _open = [
    OutboxState.pending,
    OutboxState.sending,
    OutboxState.conflict,
    OutboxState.rejected,
  ];

  // Reading -------------------------------------------------------------

  Stream<List<MissionItem>> watchAll() {
    final query = db.select(db.missions).join([
      leftOuterJoin(
        db.outbox,
        db.outbox.missionId.equalsExp(db.missions.id) & db.outbox.state.isInValues(_open),
      ),
    ])
      ..orderBy([OrderingTerm.asc(db.missions.windowStart), OrderingTerm.asc(db.missions.id)]);
    return query.watch().map((rows) {
      final grouped = <String, (MissionRow, List<OutboxRow>)>{};
      for (final row in rows) {
        final mission = row.readTable(db.missions);
        final entry = grouped.putIfAbsent(mission.id, () => (mission, []));
        final action = row.readTableOrNull(db.outbox);
        if (action != null) entry.$2.add(action);
      }
      return [
        for (final (row, actions) in grouped.values)
          MissionItem(
            mission: _decode(row.viewJson),
            isNew: !row.seen,
            unsent: actions.length,
            needsDecision: actions
                .any((a) => a.state == OutboxState.conflict || a.state == OutboxState.rejected),
          ),
      ];
    });
  }

  Future<Mission?> find(String id) async {
    final row = await _row(id);
    return row == null ? null : _decode(row.viewJson);
  }

  Stream<List<OutboxRow>> watchOutbox() => (db.select(db.outbox)
        ..orderBy([(o) => OrderingTerm.desc(o.seq)])
        ..limit(200))
      .watch();

  Future<Proof?> proof(String id) async {
    final row = await (db.select(db.proofs)..where((p) => p.id.equals(id))).getSingleOrNull();
    return row == null
        ? null
        : Proof(
            id: row.id,
            missionId: row.missionId,
            photo: row.photo,
            signature: row.signature,
            signedBy: row.signedBy,
            capturedAt: row.capturedAt,
            latitude: row.latitude,
            longitude: row.longitude,
            accuracy: row.accuracy,
          );
  }

  Future<void> markSeen(String id) =>
      (db.update(db.missions)..where((m) => m.id.equals(id) & m.seen.equals(false)))
          .write(const MissionsCompanion(seen: Value(true)));

  // The worker's actions --------------------------------------------------

  /// Saves an action and applies it to the local view. Returns false when the
  /// mission no longer allows it, for example after a double tap.
  Future<bool> act(String missionId, ActionType type, [Map<String, dynamic> payload = const {}]) =>
      db.transaction(() => _enqueue(missionId, type, payload));

  /// Saves the evidence and completes the mission, all or nothing.
  Future<bool> completeWithProof(Proof proof) => db.transaction(() async {
        final mission = await find(proof.missionId);
        if (mission == null ||
            !mission.allScanned ||
            !MissionRules.allows(mission, ActionType.proof)) {
          return false;
        }
        await db.into(db.proofs).insert(ProofsCompanion.insert(
              id: proof.id,
              missionId: proof.missionId,
              photo: proof.photo,
              signature: proof.signature,
              signedBy: proof.signedBy,
              capturedAt: proof.capturedAt,
              latitude: Value(proof.latitude),
              longitude: Value(proof.longitude),
              accuracy: Value(proof.accuracy),
            ));
        await _enqueue(proof.missionId, ActionType.proof, {'proofId': proof.id});
        return _enqueue(proof.missionId, ActionType.complete, const {});
      });

  Future<bool> _enqueue(String missionId, ActionType type, Map<String, dynamic> payload) async {
    final row = await _row(missionId);
    if (row == null) return false;
    final view = _decode(row.viewJson);
    if (!MissionRules.allows(view, type)) return false;
    if (type == ActionType.scan && view.scannedIds.contains(payload['targetId'])) return false;
    await db.into(db.outbox).insert(OutboxCompanion.insert(
          id: _newId(),
          missionId: missionId,
          type: type.name,
          payload: jsonEncode(payload),
          baseVersion: row.version,
          occurredAt: _now(),
          state: OutboxState.pending,
        ));
    await _rebuildView(missionId);
    return true;
  }

  // News from the server --------------------------------------------------

  /// Stores a server copy. Returns what it means for the worker, or null when
  /// it was already known.
  Future<MissionNotice?> merge(Mission server, {bool force = false}) => db.transaction(() async {
        final row = await _row(server.id);
        if (row != null && row.version >= server.version && !force) return null;
        final before = row == null ? null : _decode(row.serverJson);
        final json = jsonEncode(server.toJson());
        await db.into(db.missions).insertOnConflictUpdate(MissionsCompanion.insert(
              id: server.id,
              version: server.version,
              serverJson: json,
              viewJson: json,
              windowStart: server.windowStart,
              seen: Value(row?.seen ?? true),
            ));
        await _rebuildView(server.id);
        final change = _changeBetween(before, server);
        return change == null ? null : MissionNotice(change, server);
      });

  static MissionChange? _changeBetween(Mission? before, Mission after) {
    final was = before?.status;
    if (after.status == MissionStatus.reassigned) {
      return before == null || was == MissionStatus.reassigned
          ? null
          : MissionChange.reassignedAway;
    }
    if (after.status == MissionStatus.cancelled) {
      return before == null || was == MissionStatus.cancelled ? null : MissionChange.cancelled;
    }
    if (before == null || was == MissionStatus.reassigned || was == MissionStatus.cancelled) {
      return after.status == MissionStatus.assigned ? MissionChange.assigned : null;
    }
    final sameBrief = before.priority == after.priority &&
        before.windowStart == after.windowStart &&
        before.windowEnd == after.windowEnd &&
        jsonEncode(before.instructions.toJson()) == jsonEncode(after.instructions.toJson());
    return sameBrief ? null : MissionChange.updated;
  }

  Future<void> markNew(String id) => (db.update(db.missions)..where((m) => m.id.equals(id)))
      .write(const MissionsCompanion(seen: Value(false)));

  /// After a full snapshot, drops missions the server no longer knows, unless
  /// the worker still has something to send about them.
  Future<void> forgetAllExcept(Set<String> ids) => db.transaction(() async {
        final busy = {
          for (final r
              in await (db.select(db.outbox)..where((o) => o.state.isInValues(_open))).get())
            r.missionId,
        };
        await (db.delete(db.missions)..where((m) => m.id.isNotIn({...ids, ...busy}))).go();
      });

  // Outbox, used by the sync engine ----------------------------------------

  Future<List<OutboxRow>> openActions() => (db.select(db.outbox)
        ..where((o) => o.state.isInValues(_open))
        ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
      .get();

  /// An app killed in the middle of a request does not know the outcome.
  /// Sending again is safe because of the idempotency key.
  Future<void> recoverInterrupted() =>
      (db.update(db.outbox)..where((o) => o.state.equalsValue(OutboxState.sending)))
          .write(const OutboxCompanion(state: Value(OutboxState.pending)));

  Future<void> clearDelays() =>
      (db.update(db.outbox)..where((o) => o.state.equalsValue(OutboxState.pending)))
          .write(const OutboxCompanion(nextAttemptAt: Value(null)));

  Future<void> setSending(OutboxRow row) => _update(row,
      OutboxCompanion(state: const Value(OutboxState.sending), attempts: Value(row.attempts + 1)));

  Future<void> retryAt(OutboxRow row, DateTime at, String error) => _update(
      row,
      OutboxCompanion(
        state: const Value(OutboxState.pending),
        nextAttemptAt: Value(at),
        error: Value(error),
      ));

  Future<void> release(OutboxRow row) =>
      _update(row, const OutboxCompanion(state: Value(OutboxState.pending)));

  Future<void> confirm(OutboxRow row, Mission server) => db.transaction(() async {
        await _update(
            row,
            OutboxCompanion(
              state: const Value(OutboxState.done),
              finishedAt: Value(_now()),
              error: const Value(null),
              nextAttemptAt: const Value(null),
            ));
        // Later actions were made on top of this one.
        await (db.update(db.outbox)
              ..where((o) =>
                  o.missionId.equals(row.missionId) &
                  o.state.isInValues(_open) &
                  o.baseVersion.isSmallerThanValue(server.version)))
            .write(OutboxCompanion(baseVersion: Value(server.version)));
        await merge(server);
        // `merge` skips known versions, but this action no longer counts as local.
        await _rebuildView(row.missionId);
      });

  Future<void> setConflict(OutboxRow row, Mission server, {required bool canOverride}) =>
      db.transaction(() async {
        await _update(
            row,
            OutboxCompanion(
              state: const Value(OutboxState.conflict),
              conflictJson: Value(jsonEncode(server.toJson())),
              canOverride: Value(canOverride),
            ));
        await merge(server);
      });

  Future<void> setRejected(OutboxRow row, String code) =>
      _update(row, OutboxCompanion(state: const Value(OutboxState.rejected), error: Value(code)));

  // The worker's decisions -------------------------------------------------

  /// "Keep my work": sends every open action of the mission again and insists.
  Future<void> keepMine(String missionId) => db.transaction(() async {
        final row = await _row(missionId);
        await (db.update(db.outbox)
              ..where((o) => o.missionId.equals(missionId) & o.state.isInValues(_open)))
            .write(OutboxCompanion(
          state: const Value(OutboxState.pending),
          insists: const Value(true),
          nextAttemptAt: const Value(null),
          error: const Value(null),
          conflictJson: const Value(null),
          baseVersion: row == null ? const Value.absent() : Value(row.version),
        ));
      });

  /// "Use the dispatcher's version": the actions stay in the history, marked
  /// as set aside, and are not sent.
  Future<void> takeTheirs(String missionId) => db.transaction(() async {
        await (db.update(db.outbox)
              ..where((o) => o.missionId.equals(missionId) & o.state.isInValues(_open)))
            .write(OutboxCompanion(
          state: const Value(OutboxState.discarded),
          finishedAt: Value(_now()),
        ));
        await _rebuildView(missionId);
      });

  // Tracking ----------------------------------------------------------------

  Future<void> addTrackPoint(TrackPointsCompanion point) =>
      db.into(db.trackPoints).insert(point, mode: InsertMode.insertOrIgnore);

  Future<List<TrackRow>> trackBatch(int size) => (db.select(db.trackPoints)
        ..orderBy([(t) => OrderingTerm.asc(t.recordedAt)])
        ..limit(size))
      .get();

  Future<void> deleteTrack(Iterable<String> ids) =>
      (db.delete(db.trackPoints)..where((t) => t.id.isIn(ids))).go();

  Future<int> unsentCount() async => (await openActions()).length;

  /// Frees space: confirmed actions and their evidence after a week.
  Future<void> purge() => db.transaction(() async {
        final limit = _now().subtract(keepFinishedFor);
        await (db.delete(db.outbox)
              ..where((o) =>
                  o.state.equalsValue(OutboxState.done) & o.finishedAt.isSmallerThanValue(limit)))
            .go();
        final needed = db.selectOnly(db.outbox)..addColumns([db.outbox.missionId]);
        await (db.delete(db.proofs)
              ..where(
                  (p) => p.capturedAt.isSmallerThanValue(limit) & p.missionId.isNotInQuery(needed)))
            .go();
      });

  // Helpers -----------------------------------------------------------------

  Future<MissionRow?> _row(String id) =>
      (db.select(db.missions)..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<void> _update(OutboxRow row, OutboxCompanion values) =>
      (db.update(db.outbox)..where((o) => o.seq.equals(row.seq))).write(values);

  Future<void> _rebuildView(String missionId) async {
    final row = await _row(missionId);
    if (row == null) return;
    final actions = await (db.select(db.outbox)
          ..where((o) => o.missionId.equals(missionId) & o.state.isInValues(_open))
          ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
        .get();
    var view = _decode(row.serverJson);
    for (final a in actions) {
      view = MissionRules.apply(view, actionOf(a));
    }
    await (db.update(db.missions)..where((m) => m.id.equals(missionId)))
        .write(MissionsCompanion(viewJson: Value(jsonEncode(view.toJson()))));
  }

  static Mission _decode(String json) => Mission.fromJson(jsonDecode(json) as Map<String, dynamic>);

  static Mission? conflictOf(OutboxRow row) =>
      row.conflictJson == null ? null : _decode(row.conflictJson!);

  static MissionAction actionOf(OutboxRow row) => MissionAction(
        id: row.id,
        missionId: row.missionId,
        type: ActionType.parse(row.type),
        baseVersion: row.baseVersion,
        occurredAt: row.occurredAt,
        payload: jsonDecode(row.payload) as Map<String, dynamic>,
        override: row.insists,
      );
}

import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missiora/core/database/app_database.dart';
import 'package:missiora/core/network/dispatcher_api.dart';
import 'package:missiora/features/missions/data/mission_store.dart';
import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/features/missions/domain/mission_action.dart';
import 'package:missiora/features/sync/domain/sync_status.dart';
import 'package:missiora/mock/mock_backend.dart';

import '../support/fakes.dart';

const med = 'm-dl-2041'; // accepted, two codes
const printer = 'm-dl-2042'; // assigned
const flowers = 'm-dl-2043'; // assigned

void main() {
  setUpAll(useHostSqlite);

  late TestClock clock;
  late MockBackend backend;
  late Phone phone;

  setUp(() async {
    clock = TestClock();
    backend = MockBackend(now: clock.call);
    phone = Phone(backend, clock);
    await phone.engine.start();
  });
  tearDown(() => phone.close());

  Future<void> finish(String id) async {
    await phone.store.act(id, ActionType.start);
    for (final t in (await phone.store.find(id))!.targets) {
      await phone.store.act(id, ActionType.scan, {'targetId': t.id});
    }
    expect(await phone.store.completeWithProof(buildProof(id)), isTrue);
  }

  test('first synchronization stores the missions without announcing them', () async {
    expect((await phone.store.watchAll().first), hasLength(4));
    expect(phone.notices, isEmpty);
    expect(phone.engine.status.link, ServerLink.online);
  });

  test('a whole mission done offline is visible at once and sent in order later', () async {
    phone.api.offline = true;
    await finish(med);
    await phone.engine.sync();

    expect((await phone.store.find(med))!.status, MissionStatus.completed);
    expect(backend.mission(med)!.status, MissionStatus.accepted);
    expect(await phone.store.unsentCount(), 5);
    expect(phone.engine.status.link, ServerLink.offline);

    phone.api.offline = false;
    await phone.engine.networkReturned();

    expect(backend.mission(med)!.status, MissionStatus.completed);
    expect(backend.mission(med)!.proofId, 'proof-1');
    expect(backend.appliedActions, 5);
    expect(await phone.states(), {OutboxState.done: 5});
  });

  test('an answer lost on the way does not apply the action twice', () async {
    phone.api.loseResponses = 1;
    await phone.store.act(printer, ActionType.accept);
    await phone.engine.sync();
    expect(backend.appliedActions, 1);
    expect(await phone.store.unsentCount(), 1);

    await phone.engine.networkReturned();
    expect(backend.appliedActions, 1);
    expect(await phone.store.unsentCount(), 0);
  });

  test('actions survive a crash in the middle of a request', () async {
    final folder = await Directory.systemTemp.createTemp('missiora');
    final file = File('${folder.path}/work.db');
    addTearDown(() => folder.delete(recursive: true));

    final first = Phone(backend, clock, db: AppDatabase(NativeDatabase(file)));
    await first.engine.start();
    await first.store.act(printer, ActionType.accept);
    await first.store.setSending((await first.store.openActions()).single);
    await first.close();

    final second = Phone(backend, clock, db: AppDatabase(NativeDatabase(file)));
    expect((await second.store.openActions()).single.state, OutboxState.sending);
    await second.engine.start();
    expect(await second.store.unsentCount(), 0);
    expect(backend.mission(printer)!.status, MissionStatus.accepted);
    await second.close();
  });

  group('conflicts', () {
    setUp(() async {
      phone.api.offline = true;
      await finish(med);
      backend.reassign(med);
      phone.api.offline = false;
      await phone.engine.networkReturned();
    });

    test('a mission reassigned meanwhile waits for a decision and loses nothing', () async {
      final item = (await phone.store.watchAll().first).firstWhere((i) => i.mission.id == med);
      expect(item.needsDecision, isTrue);
      expect(item.unsent, 5);
      final row = (await phone.store.openActions()).first;
      expect(row.state, OutboxState.conflict);
      expect(row.canOverride, isTrue);
      expect(MissionStore.conflictOf(row)!.status, MissionStatus.reassigned);
      expect(backend.appliedActions, 0);
    });

    test('"keep my work" sends everything and wins the mission back', () async {
      await phone.store.keepMine(med);
      await phone.engine.sync();
      expect(backend.mission(med)!.status, MissionStatus.completed);
      expect(backend.proofsReceived, 1);
      expect(await phone.states(), {OutboxState.done: 5});
      expect((await phone.store.find(med))!.status, MissionStatus.completed);
    });

    test('"use the dispatcher version" keeps a trace and sends nothing', () async {
      await phone.store.takeTheirs(med);
      await phone.engine.sync();
      expect(await phone.states(), {OutboxState.discarded: 5});
      expect(backend.appliedActions, 0);
      expect((await phone.store.find(med))!.status, MissionStatus.reassigned);
      expect(await phone.store.proof('proof-1'), isNotNull);
    });

    test('other missions are not held back', () async {
      await phone.store.act(printer, ActionType.accept);
      await phone.engine.sync();
      expect(backend.mission(printer)!.status, MissionStatus.accepted);
    });
  });

  test('work cannot replace a mission somebody else has completed', () async {
    phone.api.offline = true;
    await phone.store.act(med, ActionType.start);
    backend.reassign(med);
    final done = backend.mission(med)!;
    final other = MockBackend(now: clock.call, missions: [
      Mission.fromJson(done.copyWith(status: MissionStatus.completed, version: 9).toJson()),
    ]);
    final late = Phone(other, clock, db: AppDatabase(NativeDatabase.memory()));
    await late.engine.start();
    // The worker's copy is older than what the server now says.
    await late.store.merge(done.copyWith(status: MissionStatus.accepted), force: true);
    await late.store.act(med, ActionType.start);
    await late.engine.sync();
    final row = (await late.store.openActions()).single;
    expect(row.state, OutboxState.conflict);
    expect(row.canOverride, isFalse);
    await late.close();
  });

  test('a new priority is not a conflict', () async {
    phone.api.offline = true;
    await phone.store.act(med, ActionType.start);
    backend.setPriority(med, MissionPriority.low);
    phone.api.offline = false;
    await phone.engine.networkReturned();
    expect(await phone.states(), {OutboxState.done: 1});
    final mission = (await phone.store.find(med))!;
    expect(mission.status, MissionStatus.inProgress);
    expect(mission.priority, MissionPriority.low);
  });

  group('news', () {
    RealtimeEvent event(String id, [String eventId = 'e1']) =>
        RealtimeEvent(id: eventId, mission: backend.mission(id)!);

    test('the same assignment through WebSocket twice, then pull, is announced once', () async {
      final mission = backend.assignNew(WorkerRole.driver);
      await phone.engine.receive(event(mission.id));
      await phone.engine.receive(event(mission.id, 'e2'));
      await phone.engine.sync();
      expect(phone.notices.map((n) => n.change), [MissionChange.assigned]);
      final items = await phone.store.watchAll().first;
      expect(items.where((i) => i.mission.id == mission.id), hasLength(1));
      expect(items.firstWhere((i) => i.mission.id == mission.id).isNew, isTrue);
    });

    test('a reassignment removes the mission from the open list, once', () async {
      backend.reassign(printer);
      await phone.engine.sync();
      await phone.engine.sync();
      expect(phone.notices.map((n) => n.change), [MissionChange.reassignedAway]);
      expect((await phone.store.find(printer))!.status, MissionStatus.reassigned);
    });

    test('a mission can come back after a reassignment', () async {
      backend.reassign(printer);
      await phone.engine.sync();
      backend.reassign(printer, to: 'w-driver');
      await phone.engine.sync();
      expect(phone.notices.last.change, MissionChange.assigned);
      expect((await phone.store.find(printer))!.status, MissionStatus.assigned);
    });

    test('an older message arriving late is ignored', () async {
      final old = event(printer);
      backend.setPriority(printer, MissionPriority.urgent);
      await phone.engine.sync();
      await phone.engine.receive(old);
      expect((await phone.store.find(printer))!.priority, MissionPriority.urgent);
    });

    test('the echo of the worker\'s own action is not news', () async {
      await phone.store.act(printer, ActionType.accept);
      await phone.engine.sync();
      expect(phone.notices, isEmpty);
    });
  });

  test('a refused action blocks its own mission only and stays visible', () async {
    phone.api.offline = true;
    await phone.store.act(med, ActionType.start);
    await phone.store.act(med, ActionType.scan, {'targetId': 'not-a-target'});
    await phone.store.act(printer, ActionType.accept);
    phone.api.offline = false;
    await phone.engine.networkReturned();
    expect(await phone.states(), {OutboxState.done: 2, OutboxState.rejected: 1});
    expect(backend.mission(printer)!.status, MissionStatus.accepted);
  });

  test('a busy server delays an action, and the delay is respected', () async {
    phone.api.busyResponses = 1;
    await phone.store.act(printer, ActionType.accept);
    await phone.engine.sync();
    final waiting = (await phone.store.openActions()).single;
    expect(waiting.state, OutboxState.pending);
    expect(waiting.nextAttemptAt!.isAfter(clock.now), isTrue);

    await phone.engine.sync();
    expect(await phone.store.unsentCount(), 1);
    clock.advance(const Duration(minutes: 1));
    await phone.engine.sync();
    expect(await phone.store.unsentCount(), 0);
  });

  test('an unreadable answer neither loses the action nor stops the engine', () async {
    phone.api.garbledResponses = 2;
    await phone.store.act(printer, ActionType.accept);
    await phone.engine.sync();
    expect(phone.engine.status.busy, isFalse);
    expect(await phone.store.unsentCount(), 1);
    clock.advance(const Duration(minutes: 1));
    await phone.engine.sync();
    expect(await phone.store.unsentCount(), 0);
    expect(backend.appliedActions, 1);
  });

  test('the end of the session keeps the queue', () async {
    phone.api.workerId = null;
    await phone.store.act(printer, ActionType.accept);
    await phone.engine.sync();
    expect(phone.expired, 1);
    expect((await phone.store.openActions()).single.state, OutboxState.pending);
    phone.api.workerId = 'w-driver';
    await phone.engine.sync();
    expect(await phone.store.unsentCount(), 0);
  });

  test('a full snapshot never drops a mission with unsent work', () async {
    phone.api.offline = true;
    await phone.store.act(printer, ActionType.accept);
    await phone.store.forgetAllExcept({med});
    final ids = [for (final i in await phone.store.watchAll().first) i.mission.id];
    expect(ids, unorderedEquals([med, printer]));
  });

  test('a double tap creates one action, and proof with completion is all or nothing', () async {
    phone.api.offline = true;
    expect(await phone.store.act(printer, ActionType.accept), isTrue);
    expect(await phone.store.act(printer, ActionType.accept), isFalse);
    expect(await phone.store.completeWithProof(buildProof(printer)), isFalse);
    expect(await phone.store.proof('proof-1'), isNull);

    await phone.store.act(med, ActionType.start);
    expect(await phone.store.completeWithProof(buildProof(med)), isFalse, reason: 'codes missing');
    expect(await phone.store.unsentCount(), 2);
  });

  test('confirmed work is cleaned after a week, unsent work never', () async {
    await finish(med);
    await phone.engine.sync();
    phone.api.offline = true;
    await phone.store.act(printer, ActionType.accept);
    clock.advance(const Duration(days: 8));
    await phone.store.purge();
    expect(await phone.states(), {OutboxState.pending: 1});
    expect(await phone.store.proof('proof-1'), isNull);
  });

  test('on a very bad network every action is applied exactly once', () async {
    for (var seed = 0; seed < 12; seed++) {
      final random = Random(seed);
      final server = MockBackend(now: clock.call);
      final p = Phone(server, clock);
      await p.engine.start();
      final work = <Future<bool> Function()>[
        () => p.store.act(med, ActionType.start),
        for (var i = 0; i < 2; i++)
          () => p.store.act(med, ActionType.scan, {'targetId': '$med-t$i'}),
        () => p.store.completeWithProof(buildProof(med)),
        for (final m in [printer, flowers]) ...[
          () => p.store.act(m, ActionType.accept),
          () => p.store.act(m, ActionType.reportIssue, {'reason': 'other'}),
          () => p.store.act(m, ActionType.start),
        ],
      ];
      for (final step in work) {
        p.api
          ..offline = random.nextInt(3) == 0
          ..loseResponses = random.nextInt(3)
          ..busyResponses = random.nextInt(2);
        expect(await step(), isTrue);
        clock.advance(Duration(seconds: random.nextInt(20)));
        await p.engine.sync();
      }
      p.api
        ..offline = false
        ..loseResponses = 0
        ..busyResponses = 0;
      for (var i = 0; i < 6; i++) {
        clock.advance(const Duration(minutes: 6));
        await p.engine.sync();
      }
      expect(await p.store.unsentCount(), 0, reason: 'seed $seed');
      expect(server.appliedActions, 11, reason: 'seed $seed');
      expect(server.mission(med)!.status, MissionStatus.completed);
      expect(server.mission(printer)!.status, MissionStatus.inProgress);
      await p.close();
    }
  });
}

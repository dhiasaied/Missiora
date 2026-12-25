import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missiora/app/providers.dart';
import 'package:missiora/core/config/app_config.dart';
import 'package:missiora/core/database/app_database.dart';
import 'package:missiora/core/network/dispatcher_api.dart';
import 'package:missiora/core/theme/palette.dart';
import 'package:missiora/features/map/data/tile_store.dart';
import 'package:missiora/features/missions/data/mission_store.dart';
import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/features/missions/domain/mission_action.dart';
import 'package:missiora/features/notifications/data/push_service.dart';
import 'package:missiora/features/scan/data/scan_service.dart';
import 'package:missiora/features/scan/domain/scan_validator.dart';
import 'package:missiora/features/tracking/data/position_source.dart';
import 'package:missiora/features/tracking/data/tracking_controller.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_missions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(useHostSqlite);
  final now = DateTime(2026, 12, 25, 9, 20);
  final missions = buildMockMissions(now);
  Mission byCode(String code) => missions.firstWhere((m) => m.code == code);

  group('scan', () {
    final running = byCode('DL-2041').copyWith(status: MissionStatus.inProgress);
    final all = [running, byCode('DL-2042')];
    final saved = <String>[];
    ScanService service(List<Mission> list) => ScanService(
        missions: list,
        act: (id, type, payload) async {
          saved.add('${type.name} ${payload['targetId']}');
          return true;
        });
    setUp(saved.clear);

    test('accepts the right code, with spaces or small letters', () async {
      final f = await service(all).submit(' msr-2041-a ', missionId: running.id);
      expect(f, isA<ScanSaved>().having((s) => s.allDone, 'allDone', isFalse));
      expect(saved, ['scan ${running.id}-t0']);
    });

    test('says when the last code is done', () async {
      final almost = running.copyWith(scannedIds: {'${running.id}-t0'});
      final f = await service([almost]).submit('MSR-2041-B', missionId: running.id);
      expect((f as ScanSaved).allDone, isTrue);
    });

    test('names the mission a stray parcel belongs to', () async {
      final f = await service(all).submit('MSR-2042-A', missionId: running.id);
      expect((f as ScanElsewhere).mission.code, 'DL-2042');
      expect(saved, isEmpty);
    });

    test('refuses unknown, empty and oversized codes, and repeats', () async {
      final done = running.copyWith(scannedIds: {'${running.id}-t0'});
      expect(await service(all).submit('nothing', missionId: running.id), isA<ScanRefused>());
      expect(await service(all).submit('  ', missionId: running.id), isA<ScanRefused>());
      expect(await service(all).submit('x' * 5000), isA<ScanRefused>());
      expect(await service([done]).submit('MSR-2041-A'), isA<ScanRepeated>());
      expect(saved, isEmpty);
    });

    test('from the tab, finds the mission, and asks to start it first', () async {
      expect(await service(all).submit('MSR-2041-B'), isA<ScanSaved>());
      expect(await service(all).submit('MSR-2042-A'), isA<ScanTooEarly>());
    });

    test('a bin shared by two orders counts for the one under way', () async {
      final incoming = buildIncomingMission(WorkerRole.picker, 1, now)
          .copyWith(status: MissionStatus.inProgress);
      final f = await service([byCode('PK-7310'), incoming]).submit('BIN-A03-12');
      expect((f as ScanSaved).mission.id, incoming.id);
    });

    test('the expected code cannot be read from the data on the phone', () {
      expect(jsonEncode(running.toJson()), isNot(contains('MSR-2041')));
      expect(ScanValidator.hash('a', 'X'), isNot(ScanValidator.hash('b', 'X')));
    });
  });

  group('mission', () {
    test('survives a round trip through JSON', () {
      for (final m in missions) {
        expect(jsonEncode(Mission.fromJson(m.toJson()).toJson()), jsonEncode(m.toJson()));
      }
    });

    test('cannot be completed without codes and proof', () {
      final m = byCode('DL-2041').copyWith(status: MissionStatus.inProgress);
      expect(MissionRules.allows(m, ActionType.complete), isFalse);
      final scanned = m.copyWith(scannedIds: {for (final t in m.targets) t.id});
      expect(MissionRules.allows(scanned, ActionType.complete), isFalse);
      expect(MissionRules.allows(scanned.copyWith(proofId: 'p'), ActionType.complete), isTrue);
    });

    test('text falls back to a language the dispatcher wrote', () {
      expect(const LocalizedText({'fr': 'Bonjour'}).of('ar'), 'Bonjour');
      expect(const LocalizedText({'fr': 'Bonjour', 'en': 'Hello'}).of('ar'), 'Hello');
    });
  });

  group('tracking', () {
    late Phone phone;
    late FakePositionSource source;
    late TrackingController tracking;
    const med = 'm-dl-2041';
    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 40));

    setUp(() async {
      phone = Phone(MockBackend(now: () => now), TestClock());
      await phone.engine.start();
      source = FakePositionSource();
      tracking = TrackingController(store: phone.store, source: source)..start();
    });
    tearDown(() async {
      await tracking.stop();
      await phone.close();
    });

    test('needs both the agreement and a mission in progress, and stops with it', () async {
      await settle();
      expect(source.streams, 0);
      await phone.store.act(med, ActionType.start);
      await settle();
      expect(tracking.isActive, isFalse, reason: 'no agreement yet');

      await TrackingController.setConsent(phone.store, agreed: true);
      await settle();
      expect(tracking.isActive, isTrue);
      source.controller!.add(Fix(36.8, 10.1, 5, now));
      await settle();
      expect((await phone.store.trackBatch(10)).single.missionId, med);

      await phone.engine.sync();
      expect(phone.backend.trackIds, hasLength(1));
      expect(await phone.store.trackBatch(10), isEmpty);

      await phone.store.act(med, ActionType.reportIssue, {'reason': 'other'});
      await settle();
      expect(tracking.isActive, isFalse);
      expect(source.controller, isNull);
    });

    test('stops when the agreement is withdrawn', () async {
      await TrackingController.setConsent(phone.store, agreed: true);
      await phone.store.act(med, ActionType.start);
      await settle();
      expect(tracking.isActive, isTrue);
      await TrackingController.setConsent(phone.store, agreed: false);
      await settle();
      expect(tracking.isActive, isFalse);
    });

    test('does not start without the permission', () async {
      source.state = LocationAccess.deniedForever;
      await TrackingController.setConsent(phone.store, agreed: true);
      await phone.store.act(med, ActionType.start);
      await settle();
      expect(source.streams, 0);
    });
  });

  group('colours', () {
    void check(Palette p) {
      for (final b in Brightness.values) {
        final c = MsColors.from(p, b);
        final name = '${p.id} ${p.main} ${p.accent} $b';
        for (final (what, a, on, least) in [
          ('ink on ground', c.ink, c.ground, 7.0),
          ('ink on surface', c.ink, c.surface, 7.0),
          ('soft ink on ground', c.inkSoft, c.ground, 7.0),
          ('soft ink on surface', c.inkSoft, c.surface, 7.0),
          ('text on main', c.onMain, c.main, 4.5),
          ('text on accent', c.onAccent, c.accent, 7.0),
          ('text on danger', c.onDanger, c.danger, 7.0),
          ('main text on ground', c.mainText, c.ground, 7.0),
          ('main text on surface', c.mainText, c.surface, 7.0),
          ('danger text on surface', c.dangerText, c.surface, 7.0),
          ('success on surface', c.success, c.surface, 7.0),
        ]) {
          expect(contrast(a, on), greaterThanOrEqualTo(least), reason: '$what, $name');
        }
      }
    }

    test('presets stay readable', () => Palette.presets.forEach(check));
    test('any chosen colours stay readable', () {
      final r = Random(4);
      Color any() =>
          HSLColor.fromAHSL(1, r.nextDouble() * 360, r.nextDouble(), 0.08 + r.nextDouble() * 0.84)
              .toColor();
      for (var i = 0; i < 250; i++) {
        check(Palette(Palette.customId, any(), any()));
      }
    });
  });

  group('map tiles', () {
    late Directory folder;
    late HttpServer server;
    var requests = 0;
    var up = true;
    String? agent;

    setUp(() async {
      requests = 0;
      up = true;
      folder = await Directory.systemTemp.createTemp('tiles');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((r) {
        requests++;
        agent = r.headers.value('user-agent');
        r.response.statusCode = up ? 200 : 500;
        if (up) r.response.add(tinyPng);
        r.response.close();
      });
    });
    tearDown(() async {
      await server.close(force: true);
      await folder.delete(recursive: true);
    });

    TileStore store({required bool offline, DateTime Function()? at}) => TileStore(
          config: AppConfig(
              tileUrl: 'http://127.0.0.1:${server.port}/{z}/{x}/{y}.png', tileOffline: offline),
          directory: folder,
          now: at,
        );

    test('a tile seen once is not asked again, and the app names itself', () async {
      final s = store(offline: false);
      expect(await s.tile(3, 1, 2), tinyPng);
      expect(await s.tile(3, 1, 2), tinyPng);
      expect(requests, 1);
      expect(agent, TileStore.userAgent);
    });

    test('old tiles serve offline only when the provider allows it', () async {
      await store(offline: true).tile(3, 1, 2);
      up = false;
      DateTime later() => DateTime.now().add(const Duration(days: 30));
      expect(await store(offline: true, at: later).tile(3, 1, 2), tinyPng);
      expect(await store(offline: false, at: later).tile(3, 1, 2), isNull);
    });

    test('an area is saved only with a provider that allows it', () async {
      final tiles = TileStore.cover(
          north: 36.86, south: 36.80, west: 10.15, east: 10.25, fromZoom: 12, toZoom: 14);
      expect(tiles, isNotEmpty);
      expect((await store(offline: true).saveArea(tiles).last), 1);
      expect(requests, tiles.length);
      await expectLater(store(offline: false).saveArea(tiles).last, throwsStateError);
      up = false;
      await expectLater(store(offline: true).saveArea([(9, 1, 1)]).drain<void>(),
          throwsA(isA<TilesMissingException>()));
    });

    test('the public OpenStreetMap server is never used offline', () {
      final s =
          TileStore(config: const AppConfig(tileOffline: true), directory: folder, dio: Dio());
      expect(s.offlineAllowed, isFalse);
      expect(s.urlFor(1, 2, 3), 'https://tile.openstreetmap.org/1/2/3.png');
    });
  });

  test('credentials are never sent in the clear', () {
    expect(
        () => const AppConfig(apiBaseUrl: 'http://api.example.com').validate(), throwsStateError);
    const AppConfig(apiBaseUrl: 'https://api.example.com').validate();
    const AppConfig(apiBaseUrl: 'http://10.0.2.2:8787').validate();
  });

  test('notification ids are stable and fit Android', () {
    expect(notificationId('m-dl-2041'), notificationId('m-dl-2041'));
    expect(notificationId('m' * 200), inInclusiveRange(0, 0x7fffffff));
  });

  test('the three languages have the same messages and placeholders', () {
    Map<String, dynamic> load(String l) =>
        jsonDecode(File('lib/l10n/app_$l.arb').readAsStringSync()) as Map<String, dynamic>;
    final en = load('en')..removeWhere((k, _) => k.startsWith('@'));
    Set<String> holes(Object? s) =>
        RegExp(r'\{(\w+)[},]').allMatches('$s').map((m) => m[1]!).toSet();
    for (final l in ['fr', 'ar']) {
      final other = load(l)..removeWhere((k, _) => k.startsWith('@'));
      expect(other.keys.toSet(), en.keys.toSet());
      for (final k in en.keys) {
        expect(holes(other[k]), holes(en[k]), reason: '$l $k');
        expect('${other[k]}'.trim(), isNotEmpty);
      }
    }
  });

  test('two workers on one phone do not see each other\'s store', () async {
    final a = MissionStore(AppDatabase(NativeDatabase.memory()));
    final b = MissionStore(AppDatabase(NativeDatabase.memory()));
    await a.merge(missions.first);
    expect(await b.watchAll().first, isEmpty);
    await a.db.close();
    await b.db.close();
  });

  test('the mock is unreachable while the phone has no network', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final network = StreamController<bool>();
    final container = ProviderContainer(overrides: [
      configProvider.overrideWithValue(const AppConfig()),
      preferencesProvider.overrideWithValue(preferences),
      networkProvider.overrideWith((ref) => network.stream),
    ]);
    addTearDown(network.close);
    addTearDown(container.dispose);
    final api = container.read(backendProvider).api;

    network.add(false);
    await pumpEventQueue();
    await expectLater(api.signIn('driver', 'missiora'), throwsA(isA<OfflineException>()));

    network.add(true);
    await pumpEventQueue();
    expect((await api.signIn('driver', 'missiora')).worker.name, 'Sami Trabelsi');
  });
}

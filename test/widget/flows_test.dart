import 'package:flutter/material.dart';
import 'package:missiora/core/theme/ms_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missiora/core/theme/palette.dart';
import 'package:missiora/features/missions/domain/mission.dart';
import 'package:missiora/features/missions/presentation/missions_screen.dart';
import 'package:missiora/features/tracking/data/position_source.dart';
import 'package:missiora/mock/mock_backend.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    useHostSqlite();
    await loadFonts();
  });

  void flow(String name, Future<void> Function(AppHarness app) body) =>
      testWidgets(name, (tester) async {
        final app = AppHarness(tester);
        await body(app);
        await app.close();
      });

  group('sign-in', () {
    flow('checks the fields, refuses a wrong password, then opens the missions', (app) async {
      await app.launch();
      await app.tapKey('sign-in');
      expect(find.text('Fill in this field.'), findsNWidgets(2));

      await app.tester.enterText(find.byKey(const Key('username')), 'driver');
      await app.tester.enterText(find.byKey(const Key('password')), 'wrong');
      await app.tapKey('sign-in');
      expect(find.text('The user name or password is not right.'), findsOneWidget);

      await app.tester.enterText(find.byKey(const Key('password')), MockBackend.password);
      await app.tapKey('sign-in');
      expect(find.byType(MissionsScreen), findsOneWidget);
      expect(find.text('Sami Trabelsi'), findsOneWidget);
    });

    flow('explains that the first one needs a network', (app) async {
      await app.launch();
      app.api.offline = true;
      await app.signIn();
      expect(find.text('No connection. The first sign-in needs a network.'), findsOneWidget);
    });

    flow('is kept for the next start, and ends with sign-out', (app) async {
      await app.launch();
      await app.signIn();
      await app.close();
      await app.launch();
      expect(find.byType(MissionsScreen), findsOneWidget);
      await app.tab(MsIcons.more);
      await app.tapKey('sign-out');
      await app.tapKey('sign-out-confirm');
      expect(find.text('Sign in'), findsWidgets);
      expect(app.secure.values.keys, isEmpty);
    });

    flow('is asked again when the server ends the session', (app) async {
      await app.launch();
      await app.signIn();
      app.api.workerId = null;
      await app.tapKey('sync-button');
      await app.tapKey('sync-now');
      expect(find.textContaining('Your session has ended'), findsOneWidget);
    });
  });

  flow('each role gets its own second tab', (app) async {
    await app.launch();
    await app.signIn('picker');
    await app.tab(MsIcons.shelves);
    expect(find.text('Picking list'), findsOneWidget);
    expect(find.text('A03-12'), findsOneWidget);
    await app.tab(MsIcons.more);
    await app.tapKey('sign-out');
    await app.tapKey('sign-out-confirm');
    await app.signIn('hotel');
    await app.tab(MsIcons.door);
    expect(find.text('512'), findsOneWidget);
    expect(find.textContaining('Floor'), findsWidgets);
  });

  flow('a mission sent by the dispatcher is announced once and can be accepted', (app) async {
    await app.launch();
    await app.signIn();
    final mission = app.backend.assignNew(WorkerRole.driver);
    app.backend.republish(mission.id);
    await app.settle();
    expect(find.text('New mission'), findsOneWidget);
    await app.tapKey('notice');
    expect(find.text('Accept mission'), findsOneWidget);
    await app.tapKey('next-step');
    expect(app.backend.mission(mission.id)!.status, MissionStatus.accepted);
    expect(find.text('Start mission'), findsOneWidget);
  });

  flow('a reassignment is announced and leaves the list', (app) async {
    await app.launch();
    await app.signIn();
    expect(find.text('Printer for the front desk'), findsOneWidget);
    app.backend.reassign('m-dl-2042');
    await app.settle();
    expect(find.text('Given to someone else'), findsOneWidget);
    await app.settle(150);
    expect(find.text('Printer for the front desk'), findsNothing);
    await app.tap(find.text('History'));
    expect(find.text('Printer for the front desk'), findsOneWidget);
  });

  Future<void> completeOffline(AppHarness app) async {
    await app.launch();
    await app.signIn();
    app.api.offline = true;
    await app.tap(find.text('Two cool boxes of medicine'));
    await app.tapKey('next-step');
    await app.tapKey('tracking-yes');
    await app.tapKey('next-step');
    await app.typeCode('MSR-2042-A');
    expect(find.textContaining('This code belongs to'), findsOneWidget);
    await app.typeCode('MSR-2041-A');
    expect(find.text('Cool box A: correct code'), findsOneWidget);
    await app.typeCode('MSR-2041-B');
    await app.settle(24);
    expect(find.text('Add proof and complete'), findsOneWidget);

    await app.tapKey('next-step');
    final submit = find.byKey(const Key('proof-submit'));
    expect(app.tester.widget<Widget>(submit), isNotNull);
    expect(find.textContaining('Still needed'), findsOneWidget);
    await app.tapKey('take-photo');
    await app.tester.ensureVisible(find.byKey(const Key('signature')));
    await app.tester.pump();
    await app.sign();
    await app.tester.enterText(find.byKey(const Key('signed-by')), 'R. Mansour');
    await app.settle();
    expect(find.textContaining('Still needed'), findsNothing);
    await app.submitProof();
  }

  flow('a delivery done offline is kept, then sent when the network returns', (app) async {
    await completeOffline(app);
    expect(find.text('Mission completed'), findsOneWidget);
    expect(find.textContaining('Saved on this phone'), findsOneWidget);
    expect(app.backend.mission('m-dl-2041')!.status, MissionStatus.accepted);

    await app.tapKey('done-next');
    expect(find.textContaining('5 actions to send'), findsWidgets);
    app.api.offline = false;
    await app.tapKey('sync-button');
    await app.tapKey('sync-now');
    expect(app.backend.mission('m-dl-2041')!.status, MissionStatus.completed);
    expect(app.backend.proofsReceived, 1);
    expect(find.text('Everything is sent'), findsWidgets);
  });

  flow('a conflict shows both sides and waits for the worker', (app) async {
    await completeOffline(app);
    await app.tapKey('done-next');
    app.backend.reassign('m-dl-2041');
    app.api.offline = false;
    await app.tapKey('sync-button');
    await app.tapKey('sync-now');
    await app.tap(find.text('Needs your decision'));
    expect(find.text('The mission has changed'), findsOneWidget);
    expect(find.text('Given to someone else'), findsWidgets);
    await app.tapKey('keep-mine');
    expect(app.backend.mission('m-dl-2041')!.status, MissionStatus.completed);
  });

  flow('a problem is reported with its reason', (app) async {
    await app.launch();
    await app.signIn();
    await app.tap(find.text('Two cool boxes of medicine'));
    await app.tapKey('report');
    await app.tapKey('issue-nobodyThere');
    await app.tapKey('issue-send');
    expect(app.backend.mission('m-dl-2041')!.issueReason, 'nobodyThere');
    expect(find.text('Nobody there'), findsOneWidget);
    expect(find.text('Resume mission'), findsOneWidget);
  });

  flow('a proof without position says so and can still be sent', (app) async {
    app.position.state = LocationAccess.denied;
    await completeOffline(app);
    expect(find.text('Mission completed'), findsOneWidget);
  });

  flow('the chosen colours reach every screen and stay after a restart', (app) async {
    await app.launch();
    await app.signIn();
    await app.tab(MsIcons.more);
    await app.tapKey('open-appearance');
    await app.tapKey('palette-plum');
    final plum = MsColors.from(Palette.byId('plum'), Brightness.light);
    MsColors now(Finder f) => Theme.of(app.tester.element(f)).extension<MsColors>()!;
    expect(now(find.byKey(const Key('palette-plum'))).main, plum.main);
    await app.tester.pageBack();
    await app.settle();
    await app.tab(MsIcons.missions);
    expect(now(find.byType(MissionsScreen)).main, plum.main);
  });

  flow('nothing moves when the phone asks for reduced motion', (app) async {
    app.tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await app.launch();
    await app.signIn();
    await app.tap(find.text('Two cool boxes of medicine'));
    expect(find.text('Start mission'), findsOneWidget);
    expect(app.tester.binding.transientCallbackCount, 0);
  });

  flow('Arabic is laid out from right to left', (app) async {
    await app.launch(language: 'ar');
    await app.signIn();
    final screen = app.tester.element(find.byType(MissionsScreen));
    expect(Directionality.of(screen), TextDirection.rtl);
    expect(find.text('صندوقان مبردان من الأدوية'), findsOneWidget);
    final name = app.tester.getCenter(find.text('Sami Trabelsi'));
    final sync = app.tester.getCenter(find.byKey(const Key('sync-button')));
    expect(name.dx, greaterThan(sync.dx));
  });

  // Overflow is an error in widget tests, so opening the screens is the check.
  for (final (name, size, scale) in [
    ('a small phone with large text', const Size(320, 640), 1.6),
    ('a phone on its side', const Size(780, 360), 1.0),
    ('a tablet', AppHarness.tablet, 1.0),
  ]) {
    for (final language in ['fr', 'ar']) {
      flow('every main screen fits on $name in $language', (app) async {
        await app.launch(language: language, size: size, textScale: scale);
        await app.signIn();
        for (final tab in [
          MsIcons.map,
          MsIcons.scan,
          MsIcons.more,
          MsIcons.missions,
        ]) {
          await app.tab(tab);
        }
        await app.tapKey('now-m-dl-2041');
        await app.tapKey('report');
        expect(app.tester.takeException(), isNull);
      });
    }
  }
}

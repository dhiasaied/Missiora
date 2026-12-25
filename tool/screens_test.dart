// Draws the main screens to build/screens/*.png, with the real fonts.
//
//   flutter test tool/screens_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:missiora/core/theme/ms_icons.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/app_harness.dart';
import '../test/support/fakes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    useHostSqlite();
    await loadFonts();
    Directory('build/screens').createSync(recursive: true);
  });

  Future<void> shot(AppHarness app, String name) async {
    final boundary = app.tester.renderObject(find.byType(MaterialApp));
    RenderObject node = boundary;
    while (!node.isRepaintBoundary) {
      node = node.parent!;
    }
    await app.tester.runAsync(() async {
      final layer = node.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & app.tester.view.physicalSize, pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/screens/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  void scene(String name, Future<void> Function(AppHarness app) body) =>
      testWidgets(name, (tester) async {
        final app = AppHarness(tester);
        debugDisableShadows = false;
        await body(app);
        debugDisableShadows = true;
        await app.close();
      });

  scene('driver', (app) async {
    await app.launch();
    await shot(app, '01-sign-in');
    await app.signIn();
    await shot(app, '02-missions');
    app.backend.assignNew(app.backend.mission('m-dl-2041')!.role);
    await app.settle();
    await shot(app, '03-notice');
    await app.settle(150);
    await app.tab(MsIcons.map);
    await shot(app, '04-map');
    await app.tab(MsIcons.more);
    await shot(app, '05-more');
    await app.tapKey('open-appearance');
    await shot(app, '06-colours');
    await app.tester.pageBack();
    await app.settle();
    await app.tab(MsIcons.missions);
    app.api.offline = true;
    await app.tapKey('now-m-dl-2041');
    await app.tapKey('next-step');
    await shot(app, '07-consent');
    await app.tapKey('tracking-yes');
    await shot(app, '08-mission');
    await app.tapKey('next-step');
    await app.typeCode('MSR-2041-A');
    await shot(app, '09-scan');
    await app.typeCode('MSR-2041-B');
    await app.settle(24);
    await app.tapKey('next-step');
    await app.tapKey('take-photo');
    await app.sign();
    await app.tester.enterText(find.byKey(const Key('signed-by')), 'R. Mansour');
    await app.settle();
    await shot(app, '10-proof');
    await app.submitProof();
    await shot(app, '11-done');
    await app.tapKey('done-next');
    await shot(app, '12-offline');
    app.backend.reassign('m-dl-2041');
    app.api.offline = false;
    await app.tapKey('sync-button');
    await app.tapKey('sync-now');
    await app.tap(find.byIcon(MsIcons.close));
    await shot(app, '13-sync');
    await app.tap(find.text('Needs your decision'));
    await shot(app, '14-conflict');
  });

  scene('picker, French, plum', (app) async {
    await app.launch(language: 'fr', preferences: {'palette': 'plum'});
    await app.signIn('picker');
    await shot(app, '20-picker-fr');
    await app.tab(MsIcons.shelves);
    await shot(app, '21-picking-fr');
  });

  scene('hotel, Arabic, dark', (app) async {
    await app.launch(language: 'ar', preferences: {'mode': 'dark', 'palette': 'cobalt'});
    await app.signIn('hotel');
    await shot(app, '30-hotel-ar-dark');
    await app.tab(MsIcons.door);
    await shot(app, '31-rooms-ar-dark');
    await app.tab(MsIcons.missions);
    await app.tapKey('now-m-ht-0512');
    await shot(app, '32-mission-ar-dark');
  });

  scene('states, forest', (app) async {
    await app.launch(language: 'fr', preferences: {'palette': 'forest'});
    await app.tester.enterText(find.byKey(const Key('username')), 'driver');
    await app.tester.enterText(find.byKey(const Key('password')), 'x');
    await app.tapKey('sign-in');
    await shot(app, '50-sign-in-error');
    await app.signIn();
    await app.tap(find.text('Historique'));
    await shot(app, '51-empty');
    await app.tapKey('sync-button');
    await shot(app, '52-sync-empty');
  });

  scene('small and large text', (app) async {
    await app.launch(size: const Size(320, 640), textScale: 1.6, language: 'fr');
    await app.signIn();
    await shot(app, '60-small');
    await app.tapKey('now-m-dl-2041');
    await shot(app, '61-small-mission');
  });

  scene('graphite, dark, language', (app) async {
    await app.launch(preferences: {'palette': 'graphite', 'mode': 'dark'});
    await app.signIn();
    await shot(app, '70-graphite-dark');
    await app.tab(MsIcons.more);
    await app.tapKey('open-language');
    await shot(app, '71-language');
  });

  scene('tablet', (app) async {
    await app.launch(size: AppHarness.tablet, preferences: {'palette': 'brick'});
    await app.signIn();
    await shot(app, '40-tablet');
    await app.tapKey('now-m-dl-2041');
    await shot(app, '41-tablet-mission');
  });
}

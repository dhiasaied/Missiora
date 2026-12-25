import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:missiora/app/app.dart';
import 'package:missiora/app/backend.dart';
import 'package:missiora/app/providers.dart';
import 'package:missiora/core/config/app_config.dart';
import 'package:missiora/features/map/data/tile_store.dart';
import 'package:missiora/features/map/presentation/map_screen.dart';
import 'package:missiora/features/proof/data/photo_source.dart';
import 'package:missiora/features/scan/presentation/camera_view.dart';
import 'package:missiora/mock/mock_backend.dart';
import 'package:missiora/mock/mock_dispatcher_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// The complete app with the device parts replaced: database in memory, no
/// camera, no satellite, a mock dispatcher.
class AppHarness {
  AppHarness(this.tester, {TestClock? clock}) : clock = clock ?? TestClock() {
    backend = MockBackend(now: this.clock.call);
    api = MockDispatcherApi(backend);
  }

  final WidgetTester tester;
  final TestClock clock;
  late final MockBackend backend;
  late final MockDispatcherApi api;
  final secure = MemorySecureStore();
  final position = FakePositionSource();
  final photos = FakePhotoSource();

  static const phone = Size(390, 844);
  static const tablet = Size(1100, 800);

  Future<void> launch({
    String language = 'en',
    Size size = phone,
    double textScale = 1,
    Map<String, Object> preferences = const {},
  }) async {
    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = size * 2;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({'language': language, ...preferences});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        configProvider.overrideWithValue(const AppConfig()),
        preferencesProvider.overrideWithValue(prefs),
        deviceIdProvider.overrideWithValue('test-phone'),
        secureStoreProvider.overrideWithValue(secure),
        clockProvider.overrideWithValue(clock.call),
        positionSourceProvider.overrideWithValue(position),
        photoSourceProvider.overrideWithValue(photos),
        networkProvider.overrideWith((_) => Stream.value(true)),
        backendProvider.overrideWithValue(Backend.withMock(api)),
        databaseOpenerProvider.overrideWithValue((_) async => NativeDatabase.memory()),
        cameraViewProvider.overrideWithValue((_) => const SizedBox.expand()),
        tileStoreProvider.overrideWith((_) async => _NoTiles()),
      ],
      child: const MissioraApp(),
    ));
    await settle();
    // Unmount inside the test so that every timer and stream is closed.
    addTearDown(() async {});
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Fixed steps: some indicators never stop moving, so waiting for silence
  /// could wait forever.
  Future<void> settle([int steps = 14]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> tap(Finder finder) async {
    // Long lists build only what is near the screen.
    for (var i = 0; i < 25 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -160));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle();
  }

  Future<void> tapKey(String key) => tap(find.byKey(Key(key)));

  Future<void> tab(IconData icon) => tap(find
      .descendant(
          of: find.byWidgetPredicate((w) => w is NavigationBar || w is NavigationRail),
          matching: find.byIcon(icon))
      .last);

  Future<void> signIn([String role = 'driver']) async {
    await tapKey('mock-$role');
    await tapKey('sign-in');
  }

  Future<void> typeCode(String code) async {
    await tapKey('type-code');
    await tester.enterText(find.byKey(const Key('code-field')), code);
    await tapKey('check-code');
  }

  Future<void> sign() async {
    final box = tester.getRect(find.byKey(const Key('signature')));
    final g = await tester.startGesture(box.centerLeft + const Offset(40, 0));
    for (var i = 0; i < 24; i++) {
      await g.moveBy(Offset(8, i.isEven ? 14 : -13));
    }
    await g.up();
    await tester.pump();
  }

  /// Turning the signature into an image happens outside the fake clock.
  Future<void> submitProof() async {
    await tester.tap(find.byKey(const Key('proof-submit')));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await settle();
  }
}

class _NoTiles extends TileStore {
  _NoTiles() : super(config: const AppConfig(), directory: Directory.systemTemp);

  @override
  Future<Uint8List?> tile(int z, int x, int y) async => null;
}

Future<void> loadFonts() async {
  for (final (family, files) in [
    (
      'ReadexPro',
      ['ReadexPro_400Regular', 'ReadexPro_500Medium', 'ReadexPro_600SemiBold', 'ReadexPro_700Bold']
    ),
    ('MissioraIcons', ['MissioraIcons']),
    ('B612Mono', ['B612Mono_400Regular', 'B612Mono_700Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

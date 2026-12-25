import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/config/app_config.dart';
import 'features/notifications/data/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig.fromEnvironment();
  config.validate();

  final preferences = await SharedPreferences.getInstance();
  var deviceId = preferences.getString('device-id');
  if (deviceId == null) {
    deviceId = const Uuid().v4();
    await preferences.setString('device-id', deviceId);
  }
  final push = PushService(config);
  await push.initialize();

  runApp(ProviderScope(
    overrides: [
      configProvider.overrideWithValue(config),
      preferencesProvider.overrideWithValue(preferences),
      deviceIdProvider.overrideWithValue(deviceId),
      pushServiceProvider.overrideWithValue(push),
    ],
    child: const MissioraApp(),
  ));
}

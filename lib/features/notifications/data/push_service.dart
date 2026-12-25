import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/dispatcher_api.dart';

/// Push notifications through Firebase Cloud Messaging.
///
/// Off until a Firebase configuration is given at build time. The app then
/// relies on the WebSocket and on synchronization when it is opened.
class PushService {
  PushService(this._config);

  final AppConfig _config;
  final _opened = StreamController<String>.broadcast();
  bool _ready = false;
  String? _firstMission;
  final List<StreamSubscription<Object?>> _session = [];

  bool get isConfigured => _config.hasFirebase;

  /// Mission ids of tapped notifications.
  Stream<String> get opened => _opened.stream;

  /// The mission whose notification started the app, given once.
  String? takeFirstMission() {
    final id = _firstMission;
    _firstMission = null;
    return id;
  }

  Future<void> initialize() async {
    if (!_config.hasFirebase) return;
    try {
      await Firebase.initializeApp(
        options: FirebaseOptions(
          apiKey: _config.firebaseApiKey,
          appId: _config.firebaseAppId,
          messagingSenderId: _config.firebaseSenderId,
          projectId: _config.firebaseProjectId,
        ),
      );
      FirebaseMessaging.onBackgroundMessage(showBackgroundMessage);
      final local = await _localNotifications(_opened.add);
      final launch = await local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _firstMission = launch!.notificationResponse?.payload;
      }
      _ready = true;
    } catch (_) {
      // Push is a convenience: the app must start without it.
      _ready = false;
    }
  }

  /// Links this phone to the signed-in worker.
  Future<void> attach(DispatcherApi api, {required Future<void> Function() onMessage}) async {
    if (!_ready) return;
    for (final s in _session) {
      await s.cancel();
    }
    _session.clear();
    Future<void> register(String token) async {
      try {
        await api.registerDevice(
            pushToken: token, locale: PlatformDispatcher.instance.locale.languageCode);
      } on ApiException {
        // Tried again at the next start.
      }
    }

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      // In the foreground the app shows its own banner, after the merge that
      // removes duplicates.
      _session
        ..add(FirebaseMessaging.onMessage.listen((_) => unawaited(onMessage())))
        ..add(messaging.onTokenRefresh.listen((t) => unawaited(register(t))));
      final token = await messaging.getToken();
      if (token != null) await register(token);
    } catch (_) {
      // For example no Google services on the phone.
    }
  }
}

const _channel = AndroidNotificationChannel(
  'missions',
  'Missions',
  importance: Importance.high,
);

Future<FlutterLocalNotificationsPlugin> _localNotifications(void Function(String)? onOpen) async {
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (r) {
      final id = r.payload;
      if (id != null) onOpen?.call(id);
    },
  );
  await plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(_channel);
  return plugin;
}

/// Runs in its own isolate when a message arrives and the app is not open.
@pragma('vm:entry-point')
Future<void> showBackgroundMessage(RemoteMessage message) async {
  final missionId = message.data['missionId'] as String?;
  final title = message.data['title'] as String?;
  if (missionId == null || title == null) return;
  final plugin = await _localNotifications(null);
  await plugin.show(
    // One notification per mission: news replaces older news.
    notificationId(missionId),
    title,
    message.data['body'] as String?,
    NotificationDetails(
      android: AndroidNotificationDetails(_channel.id, _channel.name,
          importance: Importance.high, priority: Priority.high),
      iOS: const DarwinNotificationDetails(),
    ),
    payload: missionId,
  );
}

/// A stable 31-bit id. `String.hashCode` may differ between two runs.
int notificationId(String missionId) =>
    missionId.codeUnits.fold(7, (h, c) => (h * 31 + c) & 0x7fffffff);

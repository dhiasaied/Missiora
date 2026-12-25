import 'dart:io';

import 'package:geolocator/geolocator.dart';

class Fix {
  const Fix(this.latitude, this.longitude, this.accuracy, this.at);

  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime at;
}

enum LocationAccess { granted, denied, deniedForever, serviceOff }

/// The phone's position, behind an interface so tests can replace it.
abstract interface class PositionSource {
  Future<LocationAccess> access();
  Future<LocationAccess> request();

  /// Null when there is no position within a few seconds.
  Future<Fix?> current();

  /// Keeps working with the screen off, behind a visible notification that
  /// shows [title] and [text].
  Stream<Fix> track({required String title, required String text});

  Future<void> openSettings(LocationAccess problem);
}

class GeolocatorPositionSource implements PositionSource {
  const GeolocatorPositionSource();

  static const metresBetweenPoints = 25;

  @override
  Future<LocationAccess> access() async => _read(await Geolocator.checkPermission());

  @override
  Future<LocationAccess> request() async => _read(await Geolocator.requestPermission());

  Future<LocationAccess> _read(LocationPermission permission) async => switch (permission) {
        LocationPermission.always ||
        LocationPermission.whileInUse =>
          await Geolocator.isLocationServiceEnabled()
              ? LocationAccess.granted
              : LocationAccess.serviceOff,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        _ => LocationAccess.denied,
      };

  @override
  Future<Fix?> current() async {
    try {
      if (await access() != LocationAccess.granted) return null;
      return _fix(await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 8)),
      ));
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<Fix> track({required String title, required String text}) => Geolocator.getPositionStream(
        locationSettings: Platform.isAndroid
            ? AndroidSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: metresBetweenPoints,
                intervalDuration: const Duration(seconds: 10),
                foregroundNotificationConfig: ForegroundNotificationConfig(
                  notificationTitle: title,
                  notificationText: text,
                  notificationChannelName: title,
                  setOngoing: true,
                ),
              )
            : AppleSettings(
                accuracy: LocationAccuracy.high,
                distanceFilter: metresBetweenPoints,
                activityType: ActivityType.otherNavigation,
                allowBackgroundLocationUpdates: true,
                showBackgroundLocationIndicator: true,
                pauseLocationUpdatesAutomatically: true,
              ),
      ).map(_fix);

  @override
  Future<void> openSettings(LocationAccess problem) async {
    if (problem == LocationAccess.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  static Fix _fix(Position p) => Fix(p.latitude, p.longitude, p.accuracy, p.timestamp);
}

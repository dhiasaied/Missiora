import 'dart:typed_data';

/// Evidence that a mission was carried out.
class Proof {
  const Proof({
    required this.id,
    required this.missionId,
    required this.photo,
    required this.signature,
    required this.signedBy,
    required this.capturedAt,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  final String id;
  final String missionId;

  /// JPEG bytes.
  final Uint8List photo;

  /// PNG bytes.
  final Uint8List signature;
  final String signedBy;
  final DateTime capturedAt;
  final double? latitude;
  final double? longitude;

  /// Radius in metres.
  final double? accuracy;

  bool get hasPosition => latitude != null && longitude != null;

  Map<String, dynamic> metadata() => {
        'id': id,
        'signedBy': signedBy,
        'capturedAt': capturedAt.toUtc().toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
      };
}

/// A position recorded while a mission was in progress.
class TrackPoint {
  const TrackPoint({
    required this.id,
    required this.missionId,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.recordedAt,
  });

  final String id;
  final String missionId;
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'missionId': missionId,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'recordedAt': recordedAt.toUtc().toIso8601String(),
      };
}

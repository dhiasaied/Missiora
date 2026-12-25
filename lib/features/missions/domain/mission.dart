/// Text written by the dispatcher in one or more languages.
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  factory LocalizedText.fromJson(Object? json) => switch (json) {
        final Map<dynamic, dynamic> map => LocalizedText({
            for (final e in map.entries) '${e.key}': '${e.value}',
          }),
        final String text => LocalizedText({'en': text}),
        _ => const LocalizedText({}),
      };

  Map<String, String> toJson() => values;

  /// The text in [language], then English, then whatever the server sent.
  String of(String language) => values[language] ?? values['en'] ?? values.values.firstOrNull ?? '';

  bool get isEmpty => values.values.every((v) => v.trim().isEmpty);
}

enum WorkerRole {
  driver,
  picker,
  hotel;

  static WorkerRole parse(String? name) =>
      values.firstWhere((r) => r.name == name, orElse: () => driver);
}

enum MissionStatus {
  assigned,
  accepted,
  inProgress,
  issue,
  completed,
  cancelled,
  reassigned;

  static MissionStatus parse(String? name) => values.firstWhere(
        (s) => s.name == name,
        orElse: () => throw FormatException('Unknown mission status: $name'),
      );

  /// Still on the worker's plate.
  bool get isOpen => index <= issue.index;
}

enum MissionPriority {
  low,
  normal,
  high,
  urgent;

  static MissionPriority parse(String? name) =>
      values.firstWhere((p) => p.name == name, orElse: () => normal);
}

/// Something that must be scanned before the mission can be completed: a
/// parcel, a picking line, a room door.
///
/// Only a salted hash of the expected code travels to the phone. It is enough
/// to validate a scan offline and does not reveal the code itself.
class ScanTarget {
  const ScanTarget({
    required this.id,
    required this.label,
    required this.codeHash,
    this.location,
    this.quantity = 1,
  });

  final String id;
  final LocalizedText label;
  final String codeHash;

  /// Aisle and bin, floor and room, or loading position.
  final String? location;
  final int quantity;

  factory ScanTarget.fromJson(Map<String, dynamic> json) => ScanTarget(
        id: json['id'] as String,
        label: LocalizedText.fromJson(json['label']),
        codeHash: json['codeHash'] as String,
        location: json['location'] as String?,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label.toJson(),
        'codeHash': codeHash,
        if (location != null) 'location': location,
        'quantity': quantity,
      };
}

class Mission {
  const Mission({
    required this.id,
    required this.code,
    required this.version,
    required this.role,
    required this.status,
    required this.priority,
    required this.title,
    required this.place,
    required this.address,
    required this.windowStart,
    required this.windowEnd,
    this.instructions = const LocalizedText({}),
    this.latitude,
    this.longitude,
    this.contactName,
    this.contactPhone,
    this.targets = const [],
    this.scannedIds = const {},
    this.proofRequired = true,
    this.proofId,
    this.issueReason,
    this.issueNote,
  });

  final String id;

  /// Short human code, for example `DL-2041`.
  final String code;

  /// Increases by one each time the server changes the mission.
  final int version;
  final WorkerRole role;
  final MissionStatus status;
  final MissionPriority priority;
  final LocalizedText title;
  final LocalizedText place;
  final LocalizedText address;
  final LocalizedText instructions;
  final DateTime windowStart;
  final DateTime windowEnd;
  final double? latitude;
  final double? longitude;
  final String? contactName;
  final String? contactPhone;
  final List<ScanTarget> targets;
  final Set<String> scannedIds;
  final bool proofRequired;
  final String? proofId;
  final String? issueReason;
  final String? issueNote;

  bool get hasPosition => latitude != null && longitude != null;
  int get scannedCount => targets.where((t) => scannedIds.contains(t.id)).length;
  bool get allScanned => scannedCount == targets.length;

  bool isLate(DateTime now) => status.isOpen && now.isAfter(windowEnd);

  factory Mission.fromJson(Map<String, dynamic> json) => Mission(
        id: json['id'] as String,
        code: json['code'] as String,
        version: (json['version'] as num).toInt(),
        role: WorkerRole.parse(json['role'] as String?),
        status: MissionStatus.parse(json['status'] as String?),
        priority: MissionPriority.parse(json['priority'] as String?),
        title: LocalizedText.fromJson(json['title']),
        place: LocalizedText.fromJson(json['place']),
        address: LocalizedText.fromJson(json['address']),
        instructions: LocalizedText.fromJson(json['instructions']),
        windowStart: DateTime.parse(json['windowStart'] as String),
        windowEnd: DateTime.parse(json['windowEnd'] as String),
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        contactName: json['contactName'] as String?,
        contactPhone: json['contactPhone'] as String?,
        targets: [
          for (final t in json['targets'] as List? ?? const [])
            ScanTarget.fromJson((t as Map).cast<String, dynamic>()),
        ],
        scannedIds: {
          for (final id in json['scannedIds'] as List? ?? const []) id as String,
        },
        proofRequired: json['proofRequired'] as bool? ?? true,
        proofId: json['proofId'] as String?,
        issueReason: json['issueReason'] as String?,
        issueNote: json['issueNote'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'version': version,
        'role': role.name,
        'status': status.name,
        'priority': priority.name,
        'title': title.toJson(),
        'place': place.toJson(),
        'address': address.toJson(),
        'instructions': instructions.toJson(),
        'windowStart': windowStart.toUtc().toIso8601String(),
        'windowEnd': windowEnd.toUtc().toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'contactName': contactName,
        'contactPhone': contactPhone,
        'targets': [for (final t in targets) t.toJson()],
        'scannedIds': scannedIds.toList(),
        'proofRequired': proofRequired,
        'proofId': proofId,
        'issueReason': issueReason,
        'issueNote': issueNote,
      };

  Mission copyWith({
    int? version,
    MissionStatus? status,
    MissionPriority? priority,
    LocalizedText? instructions,
    Set<String>? scannedIds,
    String? proofId,
    String? issueReason,
    String? issueNote,
    bool clearIssue = false,
  }) =>
      Mission(
        id: id,
        code: code,
        version: version ?? this.version,
        role: role,
        status: status ?? this.status,
        priority: priority ?? this.priority,
        title: title,
        place: place,
        address: address,
        instructions: instructions ?? this.instructions,
        windowStart: windowStart,
        windowEnd: windowEnd,
        latitude: latitude,
        longitude: longitude,
        contactName: contactName,
        contactPhone: contactPhone,
        targets: targets,
        scannedIds: scannedIds ?? this.scannedIds,
        proofRequired: proofRequired,
        proofId: proofId ?? this.proofId,
        issueReason: clearIssue ? null : issueReason ?? this.issueReason,
        issueNote: clearIssue ? null : issueNote ?? this.issueNote,
      );
}

import '../features/missions/domain/mission.dart';
import '../features/scan/domain/scan_validator.dart';

/// MOCK DATA. Invented missions for the three roles. People, phone numbers and
/// orders are fictional.
List<Mission> buildMockMissions(DateTime now) => [
      for (final (i, d) in _seeds.indexed) d.build(now, i),
    ];

/// The mission sent by "new mission" in the mock panel.
Mission buildIncomingMission(WorkerRole role, int n, DateTime now) {
  final options = _incoming.where((s) => s.role == role).toList();
  final seed = options[n % options.length];
  return seed.build(now, n, id: 'm-new-$n', code: '${seed.code.split('-').first}-${3000 + n}');
}

/// The codes printed on the parcels, bins and doors of the mock missions.
/// Useful to try the scanner; see `docs/mock/codes.md`.
Map<String, List<String>> mockCodes() => {
      for (final s in _seeds) s.code: [for (final t in s.targets) t.code],
    };

/// Codes for any mock mission, including those created from the mock panel.
List<String> mockCodesFor(Mission mission) {
  final all = [..._seeds, ..._incoming].expand((s) => s.targets).map((t) => t.code);
  final hashes = {for (final t in mission.targets) t.codeHash: t.id};
  return [
    for (final code in all.toSet())
      if (hashes.containsKey(ScanValidator.hash(mission.id, code))) code,
  ];
}

typedef _T = Map<String, String>;

class _Target {
  const _Target(this.code, this.label, {this.location, this.quantity = 1});
  final String code;
  final _T label;
  final String? location;
  final int quantity;
}

class _Seed {
  const _Seed({
    required this.code,
    required this.role,
    required this.title,
    required this.place,
    required this.address,
    required this.startsIn,
    required this.lasts,
    this.status = MissionStatus.assigned,
    this.priority = MissionPriority.normal,
    this.instructions = const {},
    this.at,
    this.contact,
    this.targets = const [],
  });

  final String code;
  final WorkerRole role;
  final _T title;
  final _T place;
  final _T address;
  final _T instructions;
  final int startsIn;
  final int lasts;
  final MissionStatus status;
  final MissionPriority priority;
  final (double, double)? at;
  final (String, String)? contact;
  final List<_Target> targets;

  Mission build(DateTime now, int index, {String? id, String? code}) {
    final missionId = id ?? 'm-${this.code.toLowerCase()}';
    // Windows start on a round quarter of an hour.
    final base = DateTime(now.year, now.month, now.day, now.hour, now.minute ~/ 15 * 15);
    final start = base.add(Duration(minutes: startsIn));
    return Mission(
      id: missionId,
      code: code ?? this.code,
      version: 1,
      role: role,
      status: status,
      priority: priority,
      title: LocalizedText(title),
      place: LocalizedText(place),
      address: LocalizedText(address),
      instructions: LocalizedText(instructions),
      windowStart: start,
      windowEnd: start.add(Duration(minutes: lasts)),
      latitude: at?.$1,
      longitude: at?.$2,
      contactName: contact?.$1,
      contactPhone: contact?.$2,
      targets: [
        for (final (i, t) in targets.indexed)
          ScanTarget(
            id: '$missionId-t$i',
            label: LocalizedText(t.label),
            codeHash: ScanValidator.hash(missionId, t.code),
            location: t.location,
            quantity: t.quantity,
          ),
      ],
    );
  }
}

const _seeds = <_Seed>[
  _Seed(
    code: 'DL-2041',
    role: WorkerRole.driver,
    status: MissionStatus.accepted,
    priority: MissionPriority.urgent,
    title: {
      'en': 'Two cool boxes of medicine',
      'fr': 'Deux caisses isothermes de médicaments',
      'ar': 'صندوقان مبردان من الأدوية'
    },
    place: {'en': 'Pharmacy, Lafayette', 'fr': 'Pharmacie, Lafayette', 'ar': 'صيدلية، لافاييت'},
    address: {
      'en': '18 Rue de Palestine, Tunis',
      'fr': '18 rue de Palestine, Tunis',
      'ar': '18 نهج فلسطين، تونس'
    },
    instructions: {
      'en': 'Hand over to the pharmacist only. Keep the boxes closed until they are inside.',
      'fr': 'Remise au pharmacien uniquement. Garder les caisses fermées jusqu\'à l\'intérieur.',
      'ar': 'التسليم للصيدلي فقط. تبقى الصناديق مغلقة حتى إدخالها.',
    },
    startsIn: -15,
    lasts: 60,
    at: (36.8155, 10.1819),
    contact: ('R. Mansour', '+216 00 000 041'),
    targets: [
      _Target('MSR-2041-A', {'en': 'Cool box A', 'fr': 'Caisse A', 'ar': 'الصندوق أ'},
          location: 'V1'),
      _Target('MSR-2041-B', {'en': 'Cool box B', 'fr': 'Caisse B', 'ar': 'الصندوق ب'},
          location: 'V2'),
    ],
  ),
  _Seed(
    code: 'DL-2042',
    role: WorkerRole.driver,
    priority: MissionPriority.high,
    title: {
      'en': 'Printer for the front desk',
      'fr': 'Imprimante pour l\'accueil',
      'ar': 'طابعة لمكتب الاستقبال'
    },
    place: {
      'en': 'Accounting office, Berges du Lac',
      'fr': 'Cabinet comptable, Berges du Lac',
      'ar': 'مكتب محاسبة، ضفاف البحيرة'
    },
    address: {
      'en': '7 Rue du Lac Biwa, Tunis',
      'fr': '7 rue du Lac Biwa, Tunis',
      'ar': '7 نهج بحيرة بيوا، تونس'
    },
    instructions: {
      'en': 'Service lift at the back of the building.',
      'fr': 'Monte-charge à l\'arrière du bâtiment.',
      'ar': 'مصعد البضائع خلف المبنى.'
    },
    startsIn: 60,
    lasts: 60,
    at: (36.8380, 10.2415),
    contact: ('L. Haddad', '+216 00 000 042'),
    targets: [
      _Target(
          'MSR-2042-A', {'en': 'Printer carton', 'fr': 'Carton imprimante', 'ar': 'كرتون الطابعة'},
          location: 'V3'),
    ],
  ),
  _Seed(
    code: 'DL-2043',
    role: WorkerRole.driver,
    title: {'en': 'Weekly flowers', 'fr': 'Fleurs de la semaine', 'ar': 'زهور الأسبوع'},
    place: {
      'en': 'Restaurant, La Goulette',
      'fr': 'Restaurant, La Goulette',
      'ar': 'مطعم، حلق الوادي'
    },
    address: {
      'en': '3 Avenue Franklin Roosevelt, La Goulette',
      'fr': '3 avenue Franklin Roosevelt, La Goulette',
      'ar': '3 شارع فرانكلين روزفلت، حلق الوادي'
    },
    startsIn: 135,
    lasts: 90,
    at: (36.8183, 10.3050),
    contact: ('Y. Karoui', '+216 00 000 043'),
    targets: [
      _Target('MSR-2043-A', {'en': 'Flower bucket', 'fr': 'Seau de fleurs', 'ar': 'دلو الزهور'},
          location: 'V4'),
    ],
  ),
  _Seed(
    code: 'DL-2044',
    role: WorkerRole.driver,
    priority: MissionPriority.low,
    title: {
      'en': 'Return of empty crates',
      'fr': 'Retour de caisses vides',
      'ar': 'إرجاع صناديق فارغة'
    },
    place: {'en': 'Depot, Ariana', 'fr': 'Dépôt, Ariana', 'ar': 'المستودع، أريانة'},
    address: {
      'en': '22 Avenue Habib Bourguiba, Ariana',
      'fr': '22 avenue Habib Bourguiba, Ariana',
      'ar': '22 شارع الحبيب بورقيبة، أريانة'
    },
    startsIn: 240,
    lasts: 120,
    at: (36.8625, 10.1956),
    targets: [
      _Target('MSR-2044-A', {'en': 'Crate stack', 'fr': 'Pile de caisses', 'ar': 'مجموعة الصناديق'},
          quantity: 12),
    ],
  ),
  _Seed(
    code: 'PK-7310',
    role: WorkerRole.picker,
    status: MissionStatus.accepted,
    priority: MissionPriority.high,
    title: {
      'en': 'Order for the Sousse shop',
      'fr': 'Commande du magasin de Sousse',
      'ar': 'طلبية متجر سوسة'
    },
    place: {'en': 'Hall B2, dock 4', 'fr': 'Hall B2, quai 4', 'ar': 'القاعة B2، الرصيف 4'},
    address: {
      'en': 'Radès logistics park',
      'fr': 'Zone logistique de Radès',
      'ar': 'المنطقة اللوجستية برادس'
    },
    instructions: {
      'en': 'Glass jars go on top.',
      'fr': 'Les bocaux en verre se posent au-dessus.',
      'ar': 'توضع البرطمانات الزجاجية في الأعلى.'
    },
    startsIn: 0,
    lasts: 45,
    targets: [
      _Target('BIN-A03-12',
          {'en': 'Olive oil, 1 L', 'fr': 'Huile d\'olive, 1 L', 'ar': 'زيت زيتون، 1 ل'},
          location: 'A03-12', quantity: 6),
      _Target('BIN-A07-04',
          {'en': 'Harissa, 380 g jar', 'fr': 'Harissa, bocal 380 g', 'ar': 'هريسة، برطمان 380 غ'},
          location: 'A07-04', quantity: 12),
      _Target('BIN-C01-09', {'en': 'Couscous, 1 kg', 'fr': 'Couscous, 1 kg', 'ar': 'كسكسي، 1 كغ'},
          location: 'C01-09', quantity: 8),
    ],
  ),
  _Seed(
    code: 'PK-7311',
    role: WorkerRole.picker,
    title: {
      'en': 'Online order, 2 lines',
      'fr': 'Commande web, 2 lignes',
      'ar': 'طلبية إلكترونية، سطران'
    },
    place: {
      'en': 'Hall B2, packing table 1',
      'fr': 'Hall B2, table d\'emballage 1',
      'ar': 'القاعة B2، طاولة التغليف 1'
    },
    address: {
      'en': 'Radès logistics park',
      'fr': 'Zone logistique de Radès',
      'ar': 'المنطقة اللوجستية برادس'
    },
    startsIn: 45,
    lasts: 30,
    targets: [
      _Target('BIN-B05-02',
          {'en': 'Date syrup, 500 ml', 'fr': 'Sirop de dattes, 500 ml', 'ar': 'رب التمر، 500 مل'},
          location: 'B05-02', quantity: 2),
      _Target('BIN-C04-11',
          {'en': 'Mint tea, 200 g', 'fr': 'Thé à la menthe, 200 g', 'ar': 'شاي بالنعناع، 200 غ'},
          location: 'C04-11', quantity: 3),
    ],
  ),
  _Seed(
    code: 'PK-7312',
    role: WorkerRole.picker,
    priority: MissionPriority.low,
    title: {
      'en': 'Restock of the tasting stand',
      'fr': 'Réassort du stand de dégustation',
      'ar': 'إعادة تزويد ركن التذوق'
    },
    place: {'en': 'Hall B1, entrance', 'fr': 'Hall B1, entrée', 'ar': 'القاعة B1، المدخل'},
    address: {
      'en': 'Radès logistics park',
      'fr': 'Zone logistique de Radès',
      'ar': 'المنطقة اللوجستية برادس'
    },
    startsIn: 150,
    lasts: 60,
    targets: [
      _Target(
          'BIN-A01-01',
          {
            'en': 'Paper cups, pack of 50',
            'fr': 'Gobelets, lot de 50',
            'ar': 'أكواب ورقية، علبة 50'
          },
          location: 'A01-01',
          quantity: 4),
    ],
  ),
  _Seed(
    code: 'HT-0512',
    role: WorkerRole.hotel,
    status: MissionStatus.accepted,
    priority: MissionPriority.urgent,
    title: {
      'en': 'Full clean before early arrival',
      'fr': 'Nettoyage complet, arrivée anticipée',
      'ar': 'تنظيف كامل قبل وصول مبكر'
    },
    place: {'en': 'Room 512', 'fr': 'Chambre 512', 'ar': 'الغرفة 512'},
    address: {'en': 'Floor 5, sea side', 'fr': 'Étage 5, côté mer', 'ar': 'الطابق 5، جهة البحر'},
    instructions: {
      'en': 'Add a baby cot and two extra towels.',
      'fr': 'Ajouter un lit bébé et deux serviettes.',
      'ar': 'إضافة سرير أطفال ومنشفتين.'
    },
    startsIn: 0,
    lasts: 45,
    targets: [
      _Target('ROOM-512',
          {'en': 'Door of room 512', 'fr': 'Porte de la chambre 512', 'ar': 'باب الغرفة 512'},
          location: '5-512'),
    ],
  ),
  _Seed(
    code: 'HT-0508',
    role: WorkerRole.hotel,
    title: {
      'en': 'Bathroom tap is dripping',
      'fr': 'Robinet de salle de bain qui goutte',
      'ar': 'صنبور الحمام يقطر'
    },
    place: {'en': 'Room 508', 'fr': 'Chambre 508', 'ar': 'الغرفة 508'},
    address: {
      'en': 'Floor 5, garden side',
      'fr': 'Étage 5, côté jardin',
      'ar': 'الطابق 5، جهة الحديقة'
    },
    instructions: {
      'en': 'Guest is out until 16:00.',
      'fr': 'Client absent jusqu\'à 16h00.',
      'ar': 'النزيل غائب حتى الساعة 16:00.'
    },
    startsIn: 60,
    lasts: 60,
    targets: [
      _Target('ROOM-508',
          {'en': 'Door of room 508', 'fr': 'Porte de la chambre 508', 'ar': 'باب الغرفة 508'},
          location: '5-508'),
    ],
  ),
  _Seed(
    code: 'HT-0214',
    role: WorkerRole.hotel,
    priority: MissionPriority.low,
    title: {
      'en': 'Minibar refill',
      'fr': 'Réassort du minibar',
      'ar': 'إعادة تعبئة الثلاجة الصغيرة'
    },
    place: {'en': 'Room 214', 'fr': 'Chambre 214', 'ar': 'الغرفة 214'},
    address: {
      'en': 'Floor 2, garden side',
      'fr': 'Étage 2, côté jardin',
      'ar': 'الطابق 2، جهة الحديقة'
    },
    startsIn: 120,
    lasts: 60,
    targets: [
      _Target('ROOM-214',
          {'en': 'Door of room 214', 'fr': 'Porte de la chambre 214', 'ar': 'باب الغرفة 214'},
          location: '2-214'),
    ],
  ),
];

const _incoming = <_Seed>[
  _Seed(
    code: 'DL-0000',
    role: WorkerRole.driver,
    priority: MissionPriority.high,
    title: {
      'en': 'Spare part for a stopped machine',
      'fr': 'Pièce pour une machine à l\'arrêt',
      'ar': 'قطعة غيار لآلة متوقفة'
    },
    place: {'en': 'Workshop, Ben Arous', 'fr': 'Atelier, Ben Arous', 'ar': 'ورشة، بن عروس'},
    address: {
      'en': '40 Rue de l\'Industrie, Ben Arous',
      'fr': '40 rue de l\'Industrie, Ben Arous',
      'ar': '40 نهج الصناعة، بن عروس'
    },
    startsIn: 30,
    lasts: 60,
    at: (36.7531, 10.2189),
    contact: ('A. Zouari', '+216 00 000 050'),
    targets: [
      _Target('MSR-3000-A', {'en': 'Parcel', 'fr': 'Colis', 'ar': 'الطرد'}, location: 'V5'),
    ],
  ),
  _Seed(
    code: 'PK-0000',
    role: WorkerRole.picker,
    priority: MissionPriority.high,
    title: {
      'en': 'Express order, 1 line',
      'fr': 'Commande express, 1 ligne',
      'ar': 'طلبية عاجلة، سطر واحد'
    },
    place: {'en': 'Hall B2, dock 1', 'fr': 'Hall B2, quai 1', 'ar': 'القاعة B2، الرصيف 1'},
    address: {
      'en': 'Radès logistics park',
      'fr': 'Zone logistique de Radès',
      'ar': 'المنطقة اللوجستية برادس'
    },
    startsIn: 15,
    lasts: 30,
    targets: [
      _Target('BIN-A03-12',
          {'en': 'Olive oil, 1 L', 'fr': 'Huile d\'olive, 1 L', 'ar': 'زيت زيتون، 1 ل'},
          location: 'A03-12', quantity: 2),
    ],
  ),
  _Seed(
    code: 'HT-0000',
    role: WorkerRole.hotel,
    priority: MissionPriority.high,
    title: {
      'en': 'Fresh towels for a guest',
      'fr': 'Serviettes propres pour un client',
      'ar': 'مناشف نظيفة لنزيل'
    },
    place: {'en': 'Room 303', 'fr': 'Chambre 303', 'ar': 'الغرفة 303'},
    address: {'en': 'Floor 3, sea side', 'fr': 'Étage 3, côté mer', 'ar': 'الطابق 3، جهة البحر'},
    startsIn: 0,
    lasts: 30,
    targets: [
      _Target('ROOM-303',
          {'en': 'Door of room 303', 'fr': 'Porte de la chambre 303', 'ar': 'باب الغرفة 303'},
          location: '3-303'),
    ],
  ),
];

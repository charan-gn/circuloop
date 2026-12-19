import 'theme.dart';

/// Mock data shaped after the CircuLoop ledger concepts.
/// Swap these for real repositories (RelayRuntime, ledger feeds) later.

String num0(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String rupees(int paise) => '₹${(paise / 100).toStringAsFixed(2)}';

const kMaterialEmoji = {
  'PET': '🧴',
  'Cardboard': '📦',
  'Metal': '🔩',
  'E-waste': '🔌',
  'Cooking oil': '🛢️',
};

enum LotStatus { registered, inTransit, delivered, flagged }

extension LotStatusX on LotStatus {
  String get label {
    switch (this) {
      case LotStatus.registered:
        return 'Registered';
      case LotStatus.inTransit:
        return 'In transit';
      case LotStatus.delivered:
        return 'Delivered';
      case LotStatus.flagged:
        return 'Tamper flag';
    }
  }

  Tone get tone {
    switch (this) {
      case LotStatus.registered:
        return Tone.info;
      case LotStatus.inTransit:
        return Tone.warn;
      case LotStatus.delivered:
        return Tone.good;
      case LotStatus.flagged:
        return Tone.bad;
    }
  }
}

class Lot {
  final String id;
  final String material;
  final int kg;
  final String grade;
  final String region;
  final LotStatus status;
  final double progress;
  final int tamper;

  const Lot({
    required this.id,
    required this.material,
    required this.kg,
    required this.grade,
    required this.region,
    required this.status,
    required this.progress,
    this.tamper = 0,
  });

  String get emoji => kMaterialEmoji[material] ?? '♻️';
  String get shortId => '${id.substring(0, 6)}…${id.substring(id.length - 4)}';
}

const kLots = <Lot>[
  Lot(
    id: '6f3a91c2d84be07a15c3f9d2',
    material: 'PET',
    kg: 420,
    grade: 'A',
    region: 'Medchal',
    status: LotStatus.inTransit,
    progress: .62,
  ),
  Lot(
    id: 'a91c07be3d5f482e60b1c7a9',
    material: 'Cardboard',
    kg: 1800,
    grade: 'A',
    region: 'Kukatpally',
    status: LotStatus.registered,
    progress: .08,
  ),
  Lot(
    id: 'e7b2d905a1c8463f9d27e3b0',
    material: 'Metal',
    kg: 650,
    grade: 'A',
    region: 'Jeedimetla',
    status: LotStatus.flagged,
    progress: .8,
    tamper: 2,
  ),
  Lot(
    id: 'c40de1b9f7a3265d8e0b94f1',
    material: 'E-waste',
    kg: 180,
    grade: 'B',
    region: 'Uppal',
    status: LotStatus.delivered,
    progress: 1,
  ),
];

class Listing {
  final String material;
  final int kg;
  final int paise;
  final String seller;
  final String region;
  final String grade;
  const Listing(this.material, this.kg, this.paise, this.seller, this.region, this.grade);
  String get emoji => kMaterialEmoji[material] ?? '♻️';
}

const kListings = <Listing>[
  Listing('PET', 1200, 1800, 'Sri Sai Recyclers', 'Medchal', 'A'),
  Listing('Cardboard', 3500, 1100, 'Venkat Scrap Co', 'Kukatpally', 'A'),
  Listing('Metal', 2200, 3400, 'Ramesh & Sons', 'Jeedimetla', 'B'),
  Listing('E-waste', 400, 9500, 'Gowri E-Cycle', 'Uppal', 'A'),
  Listing('Cooking oil', 800, 5200, 'Lakshmi Traders', 'Patancheru', 'B'),
];

class OrderItem {
  final String material;
  final int kg;
  final int paise;
  final String party;
  final int step; // 0 placed, 1 accepted, 2 delivered
  const OrderItem(this.material, this.kg, this.paise, this.party, this.step);
  String get emoji => kMaterialEmoji[material] ?? '♻️';
}

const kOrders = <OrderItem>[
  OrderItem('PET', 300, 1800, 'Sri Sai Recyclers', 1),
  OrderItem('Cardboard', 800, 1100, 'Venkat Scrap Co', 0),
  OrderItem('Metal', 500, 3400, 'Ramesh & Sons', 2),
];

class Activity {
  final String title;
  final String sub;
  final String time;
  final String icon; // key resolved in UI
  final Tone tone;
  final String tag;
  const Activity(this.title, this.sub, this.time, this.icon, this.tone, this.tag);
}

const kActivity = <Activity>[
  Activity('Order accepted', 'PET · 300 kg · Sri Sai Recyclers', '2m', 'order', Tone.good, 'Accepted'),
  Activity('GPS fix signed', 'Box 3f2a · 90 fixes on trace', '6m', 'gps', Tone.info, 'Signed'),
  Activity('Tamper alert', 'Metal lot · movement spike', '31m', 'tamper', Tone.bad, 'Flagged'),
];

class OutboxMsg {
  final String type;
  final String id;
  final int bytes;
  final bool sent;
  const OutboxMsg(this.type, this.id, this.bytes, this.sent);
}

const kOutbox = <OutboxMsg>[
  OutboxMsg('ORDER', '9c41ae07f2b3', 142, false),
  OutboxMsg('TAMPER_ALERT', '3be07d91c5a8', 118, false),
  OutboxMsg('LOT_CREATE', 'f10a62dd8e47', 176, true),
  OutboxMsg('BIND', '7a55c3e901bd', 96, true),
];

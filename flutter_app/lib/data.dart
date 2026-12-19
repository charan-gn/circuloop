import 'theme.dart';

/// Mock data shaped after the CircuLoop / AgriChain v3 ledger concepts.
/// Swap these for real repositories (RelayRuntime, /v3 feeds) later.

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

const kCropEmoji = {
  'Wheat': '🌾',
  'Rice': '🍚',
  'Maize': '🌽',
  'Chilli': '🌶️',
  'Cotton': '🌿',
};

enum BatchStatus { registered, inTransit, delivered, flagged }

extension BatchStatusX on BatchStatus {
  String get label {
    switch (this) {
      case BatchStatus.registered:
        return 'Registered';
      case BatchStatus.inTransit:
        return 'In transit';
      case BatchStatus.delivered:
        return 'Delivered';
      case BatchStatus.flagged:
        return 'Tamper flag';
    }
  }

  Tone get tone {
    switch (this) {
      case BatchStatus.registered:
        return Tone.info;
      case BatchStatus.inTransit:
        return Tone.warn;
      case BatchStatus.delivered:
        return Tone.good;
      case BatchStatus.flagged:
        return Tone.bad;
    }
  }
}

class Batch {
  final String id;
  final String crop;
  final int kg;
  final String grade;
  final String region;
  final BatchStatus status;
  final double progress;
  final int tamper;

  const Batch({
    required this.id,
    required this.crop,
    required this.kg,
    required this.grade,
    required this.region,
    required this.status,
    required this.progress,
    this.tamper = 0,
  });

  String get emoji => kCropEmoji[crop] ?? '🌱';
  String get shortId => '${id.substring(0, 6)}…${id.substring(id.length - 4)}';
}

const kBatches = <Batch>[
  Batch(
    id: '6f3a91c2d84be07a15c3f9d2',
    crop: 'Wheat',
    kg: 4200,
    grade: 'A',
    region: 'Warangal',
    status: BatchStatus.inTransit,
    progress: .62,
  ),
  Batch(
    id: 'a91c07be3d5f482e60b1c7a9',
    crop: 'Rice',
    kg: 2800,
    grade: 'A',
    region: 'Nizamabad',
    status: BatchStatus.registered,
    progress: .08,
  ),
  Batch(
    id: 'e7b2d905a1c8463f9d27e3b0',
    crop: 'Maize',
    kg: 3600,
    grade: 'A',
    region: 'Karimnagar',
    status: BatchStatus.flagged,
    progress: .8,
    tamper: 2,
  ),
  Batch(
    id: 'c40de1b9f7a3265d8e0b94f1',
    crop: 'Chilli',
    kg: 950,
    grade: 'B',
    region: 'Guntur',
    status: BatchStatus.delivered,
    progress: 1,
  ),
];

class Listing {
  final String crop;
  final int kg;
  final int paise;
  final String seller;
  final String region;
  final String grade;
  const Listing(this.crop, this.kg, this.paise, this.seller, this.region, this.grade);
  String get emoji => kCropEmoji[crop] ?? '🌱';
}

const kListings = <Listing>[
  Listing('Wheat', 5000, 2500, 'Lakshmi Farms', 'Warangal', 'A'),
  Listing('Rice', 3200, 4150, 'Sai Agro', 'Nizamabad', 'A'),
  Listing('Maize', 6400, 2080, 'Venkat Coop', 'Karimnagar', 'B'),
  Listing('Chilli', 1200, 18900, 'Gowri Spices', 'Guntur', 'A'),
  Listing('Cotton', 2400, 6820, 'Ramesh & Sons', 'Adilabad', 'B'),
];

class OrderItem {
  final String crop;
  final int kg;
  final int paise;
  final String party;
  final int step; // 0 placed, 1 accepted, 2 delivered
  const OrderItem(this.crop, this.kg, this.paise, this.party, this.step);
  String get emoji => kCropEmoji[crop] ?? '🌱';
}

const kOrders = <OrderItem>[
  OrderItem('Wheat', 1200, 2500, 'Lakshmi Farms', 1),
  OrderItem('Rice', 800, 4150, 'Sai Agro', 0),
  OrderItem('Maize', 2000, 2080, 'Venkat Coop', 2),
];

class PriceRow {
  final String crop;
  final int paise;
  final double change;
  final List<double> series;
  const PriceRow(this.crop, this.paise, this.change, this.series);
  String get emoji => kCropEmoji[crop] ?? '🌱';
}

const kPrices = <PriceRow>[
  PriceRow('Wheat', 2500, 4.2,
      [2310, 2340, 2330, 2390, 2420, 2400, 2440, 2460, 2450, 2480, 2490, 2500]),
  PriceRow('Rice', 4150, 1.1,
      [4080, 4090, 4070, 4100, 4110, 4090, 4120, 4130, 4125, 4140, 4145, 4150]),
  PriceRow('Maize', 2080, -2.3,
      [2180, 2170, 2150, 2160, 2140, 2130, 2120, 2110, 2100, 2095, 2085, 2080]),
  PriceRow('Chilli', 18900, 6.8,
      [17400, 17600, 17900, 17800, 18100, 18300, 18200, 18500, 18600, 18700, 18800, 18900]),
  PriceRow('Cotton', 6820, -0.6,
      [6900, 6880, 6890, 6860, 6870, 6850, 6840, 6845, 6830, 6835, 6825, 6820]),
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
  Activity('Order accepted', 'Wheat · 1,200 kg · Lakshmi Farms', '2m', 'order', Tone.good, 'Accepted'),
  Activity('GPS fix signed', 'Box 3f2a · 90 fixes on trace', '6m', 'gps', Tone.info, 'Signed'),
  Activity('Tamper alert', 'Maize batch · movement spike', '31m', 'tamper', Tone.bad, 'Flagged'),
  Activity('Price table v14', 'Signed by ledger · wheat ₹25.00', '1h', 'price', Tone.neutral, 'Verified'),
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
  OutboxMsg('BATCH_REGISTER', 'f10a62dd8e47', 176, true),
  OutboxMsg('BIND', '7a55c3e901bd', 96, true),
];

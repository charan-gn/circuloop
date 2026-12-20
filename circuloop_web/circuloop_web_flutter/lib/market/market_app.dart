import 'dart:async';

import 'package:circuloop_web_client/circuloop_web_client.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart';

import '../listings_repository.dart';
import '../mesh/mesh_engine.dart';
import '../mesh/mesh_transport.dart';
import '../mesh_sync.dart';
import 'nearby_api.dart';
import 'profile_store.dart';

// ───────────────────────────── palette ─────────────────────────────
const _forest = Color(0xFF0C3B2E);
const _moss = Color(0xFF2E7D5B);
const _lime = Color(0xFFC8F169);
const _limeSoft = Color(0xFFEAF4D2);
const _cream = Color(0xFFF5F3EA);
const _ink = Color(0xFF10201A);
const _muted = Color(0xFF6B7A72);
const _line = Color(0xFFE6E3D6);
const _mintSoft = Color(0xFFEAF2EC);
const _danger = Color(0xFFD9363E);
const _dangerSoft = Color(0xFFFDECEC);

// ───────────────────────────── languages ───────────────────────────
const _langNames = ['English', 'हिन्दी', 'తెలుగు'];
const _langShort = ['EN', 'हि', 'తె'];
final ValueNotifier<int> _lang = ValueNotifier<int>(0);

const _s = <String, List<String>>{
  'market': ['Market', 'बाज़ार', 'మార్కెట్'],
  'mine': ['My listings', 'मेरी लिस्टिंग', 'నా లిస్టింగ్‌లు'],
  'profile': ['Profile', 'प्रोफ़ाइल', 'ప్రొఫైల్'],
  'nearby': ['Nearby', 'आस-पास', 'సమీపంలో'],
  'search': ['Search material, note or seller', 'खोजें', 'వెతకండి'],
  'all': ['All', 'सभी', 'అన్నీ'],
  'post': ['Post listing', 'लिस्टिंग डालें', 'లిస్టింగ్ పెట్టండి'],
  'chat': ['Chat', 'चैट', 'చాట్'],
  'retry': ['Retry', 'फिर कोशिश करें', 'మళ్ళీ ప్రయత్నించండి'],
  'empty': [
    'No listings yet',
    'अभी कोई लिस्टिंग नहीं',
    'ఇంకా లిస్టింగ్‌లు లేవు',
  ],
  'empty_sub': [
    'Be the first to give something a second life.',
    'दूसरी ज़िंदगी देने वाले पहले व्यक्ति बनें।',
    'ఏదైనా వస్తువుకు రెండవ జీవితం ఇచ్చే మొదటి వ్యక్తి అవ్వండి.',
  ],
  'empty_mine': [
    'Listings you post appear here',
    'आपकी लिस्टिंग यहाँ दिखेंगी',
    'మీరు పెట్టిన లిస్టింగ్‌లు ఇక్కడ కనిపిస్తాయి',
  ],
  'name': ['Your name', 'आपका नाम', 'మీ పేరు'],
  'name_hint': [
    'How you appear on listings',
    'लिस्टिंग में आपका नाम',
    'లిస్టింగ్‌లలో మీ పేరు',
  ],
  'language': ['Language', 'भाषा', 'భాష'],
  'choose_language': ['Choose language', 'भाषा चुनें', 'భాష ఎంచుకోండి'],
  'material': ['Material', 'माल', 'సరుకు'],
  'condition': ['Condition', 'स्थिति', 'స్థితి'],
  'weight': ['Weight (kg)', 'वज़न (किलो)', 'బరువు (కిలో)'],
  'weight_hint': ['e.g. 12', 'जैसे 12', 'ఉదా. 12'],
  'note': ['Note (optional)', 'नोट (वैकल्पिक)', 'గమనిక (ఐచ్ఛికం)'],
  'note_hint': [
    'Condition, pickup spot, timings…',
    'स्थिति, उठाने की जगह, समय…',
    'స్థితి, తీసుకునే చోటు, సమయం…',
  ],
  'your_name': [
    'Your name (optional)',
    'आपका नाम (वैकल्पिक)',
    'మీ పేరు (ఐచ్ఛికం)',
  ],
  'send': ['Send', 'भेजें', 'పంపండి'],
  'type_msg': ['Type a message', 'संदेश लिखें', 'సందేశం రాయండి'],
  'no_msgs': ['Say hello 👋', 'नमस्ते कहें 👋', 'హలో చెప్పండి 👋'],
  'chat_hint': [
    'Ask about pickup time or condition',
    'उठाने का समय या स्थिति पूछें',
    'తీసుకునే సమయం లేదా స్థితి అడగండి',
  ],
  'posted': ['Listing posted', 'लिस्टिंग डाली गई', 'లిస్టింగ్ పోస్ట్ అయింది'],
  'pickup': ['Pickup weather', 'उठाने का मौसम', 'తీసుకునే వాతావరణం'],
  'good_day': [
    'Good pickup day',
    'उठाने के लिए अच्छा दिन',
    'తీసుకోవడానికి మంచి రోజు',
  ],
  'rain_day': [
    'Rain likely: cover cardboard & e-waste',
    'बारिश: गत्ता और ई-कचरा ढकें',
    'వర్షం: అట్టలు, ఈ-వ్యర్థాలు కప్పండి',
  ],
  'drop': [
    'Recycling points near you',
    'आपके पास रीसायकल केंद्र',
    'మీ సమీపంలో రీసైక్లింగ్ కేంద్రాలు',
  ],
  'none_found': [
    'No points found in 8 km',
    '8 किमी में कोई केंद्र नहीं',
    '8 కి.మీ.లో కేంద్రాలు లేవు',
  ],
  'impact': ['Your impact', 'आपका असर', 'మీ ప్రభావం'],
  'impact_sub': [
    'kg diverted from landfill',
    'किलो कचरे से बचाया गया',
    'కిలోలు చెత్త నుండి తప్పించబడ్డాయి',
  ],
  'tagline': [
    'Local circular-economy marketplace',
    'स्थानीय सर्कुलर-इकॉनमी बाज़ार',
    'స్థానిక సర్క్యులర్ ఎకానమీ మార్కెట్',
  ],
  'listings': ['listings', 'लिस्टिंग', 'లిస్టింగ్‌లు'],
  'kg_available': ['kg available', 'किलो उपलब्ध', 'కిలో అందుబాటులో'],
  'open_chats': ['open chats', 'सक्रिय चैट', 'క్రియాశీల చాట్‌లు'],
  'nearby_sub': [
    'Pickup weather & drop-off points near you',
    'उठाने का मौसम और आपके पास ड्रॉप-ऑफ केंद्र',
    'తీసుకునే వాతావరణం, మీ దగర డ్రాప్-ఆఫ్ కేంద్రాలు',
  ],
  'about': ['About', 'ऐप के बारे में', 'యాప్ గురించి'],
  'about_text': [
    'CircuLoop connects neighbours to reuse, repair and recycle.',
    'सर्कुलूप पड़ोसियों को दोबारा उपयोग, मरम्मत और रीसायकल से जोड़ता है।',
    'సర్క్యులూప్ పొరుగువారిని తిరిగి వాడకం, మరమ్మత్తు, రీసైక్లింగ్‌తో కలుపుతుంది.',
  ],
  'pet_plastic': ['PET plastic', 'प्लास्टिक', 'ప్లాస్టిక్'],
  'cardboard': ['Cardboard', 'गत्ता', 'అట్టలు'],
  'metal_scrap': ['Metal scrap', 'धातु कबाड़', 'లోహ తుక్కు'],
  'ewaste': ['E-waste', 'ई-कचरा', 'ఈ-వ్యర్థాలు'],
  'used_cooking_oil': ['Used cooking oil', 'पुराना तेल', 'వాడిన నూనె'],
  'textiles': ['Textiles', 'कपड़े', 'వస్త్రాలు'],
  'furniture': ['Furniture', 'फ़र्नीचर', 'ఫర్నిచర్'],
  'agri_residue': ['Agri residue', 'कृषि अवशेष', 'వ్యవసాయ వ్యర్థాలు'],
  'reusable': ['Reusable', 'दोबारा उपयोग', 'మళ్ళీ వాడదగినది'],
  'repairable': ['Repairable', 'मरम्मत योग्य', 'మరమ్మత్తు చేయదగినది'],
  'recycle_only': ['Recycle only', 'सिर्फ़ रीसायकल', 'రీసైకిల్ మాత్రమే'],
  'sort': ['Sort', 'क्रम', 'క్రమం'],
  'newest': ['Newest first', 'नई पहले', 'కొత్తవి ముందు'],
  'heaviest': ['Heaviest first', 'सबसे भारी पहले', 'అత్యధిక బరువు ముందు'],
  'most_chats': ['Most chats', 'सबसे ज़्यादा चैट', 'ఎక్కువ చాట్‌లు'],
  'listing_one': ['listing', 'लिस्टिंग', 'లిస్టింగ్'],
  'no_matches': ['No matches', 'कोई मेल नहीं', 'సరిపోలికలు లేవు'],
  'no_matches_sub': [
    'Try another material or clear the filters.',
    'दूसरा माल चुनें या फ़िल्टर हटाएँ।',
    'మరో సరుకు ఎంచుకోండి లేదా ఫిల్టర్లు తొలగించండి.',
  ],
  'clear': ['Clear filters', 'फ़िल्टर हटाएँ', 'ఫిల్టర్లు తొలగించండి'],
  'details': ['Details', 'विवरण', 'వివరాలు'],
  'seller': ['Seller', 'विक्रेता', 'విక్రేత'],
  'message': ['Message seller', 'विक्रेता को संदेश', 'విక్రేతకు సందేశం'],
  'posted_ago': ['Posted', 'पोस्ट किया', 'పోస్ట్ చేయబడింది'],
  'messages': ['Messages', 'संदेश', 'సందేశాలు'],
  'no_note': [
    'No note from the seller.',
    'विक्रेता का कोई नोट नहीं।',
    'విక్రేత నుండి గమనిక లేదు.',
  ],
  'saved': [
    'Saved on this device',
    'इस डिवाइस पर सहेजा गया',
    'ఈ పరికరంలో సేవ్ చేయబడింది',
  ],
  'refresh': ['Refresh', 'रीफ़्रेश', 'రిఫ్రెష్'],
};

String tr(String key) {
  final v = _s[key];
  if (v == null) return key.replaceAll('_', ' ');
  return v[_lang.value];
}

const _materials = <String, String>{
  'pet_plastic': '🧴',
  'cardboard': '📦',
  'metal_scrap': '🔩',
  'ewaste': '🔌',
  'used_cooking_oil': '🛢️',
  'textiles': '👕',
  'furniture': '🪑',
  'agri_residue': '🌾',
};
const _conditions = ['reusable', 'repairable', 'recycle_only'];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _materialTints = <String, Color>{
  'pet_plastic': Color(0xFFE2F3F1),
  'cardboard': Color(0xFFF7EBDC),
  'metal_scrap': Color(0xFFE8ECF1),
  'ewaste': Color(0xFFECE8F8),
  'used_cooking_oil': Color(0xFFFBF0D8),
  'textiles': Color(0xFFE7EEF9),
  'furniture': Color(0xFFF4E8DF),
  'agri_residue': Color(0xFFEEF2DF),
};

(Color, Color) _conditionColors(String condition) {
  switch (condition) {
    case 'reusable':
      return (const Color(0xFFE2F4E9), const Color(0xFF1D7A4F));
    case 'repairable':
      return (const Color(0xFFFDF1D7), const Color(0xFF94660F));
    case 'recycle_only':
      return (const Color(0xFFE3EDFA), const Color(0xFF2B5C9A));
    default:
      return (const Color(0xFFEFEDE4), _ink);
  }
}

String _ago(int epochMs) {
  final d = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(epochMs),
  );
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}

String _clock(int epochMs) {
  final d = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

enum _Sort { newest, heaviest, chats }

String _sortLabel(_Sort sort) {
  switch (sort) {
    case _Sort.newest:
      return tr('newest');
    case _Sort.heaviest:
      return tr('heaviest');
    case _Sort.chats:
      return tr('most_chats');
  }
}

IconData _sortIcon(_Sort sort) {
  switch (sort) {
    case _Sort.newest:
      return Icons.schedule_rounded;
    case _Sort.heaviest:
      return Icons.scale_rounded;
    case _Sort.chats:
      return Icons.chat_bubble_outline_rounded;
  }
}

// ─────────────────────────────── app ───────────────────────────────

/// CircuLoop marketplace UI on top of the generated Serverpod client.
/// Everything it shows comes from [ListingsRepository] (list / create /
/// messages / sendMessage), so it works against the real server or a fake.
/// When [meshSync] is supplied, polled loads also pull the incremental mesh
/// feed so mesh-relayed listings appear alongside direct listings.
class CircuLoopMarketApp extends StatelessWidget {
  const CircuLoopMarketApp({
    super.key,
    required this.repository,
    this.pollInterval = const Duration(seconds: 3),
    this.nearbyApi,
    this.profileStore,
    this.meshSync,
  });

  final ListingsRepository repository;
  final Duration? pollInterval;
  final NearbyApi? nearbyApi;
  final ProfileStore? profileStore;
  final MeshSync? meshSync;

  ThemeData _theme() {
    final scheme = ColorScheme.fromSeed(seedColor: _forest).copyWith(
      primary: _forest,
      onPrimary: Colors.white,
      secondary: _lime,
      onSecondary: _forest,
      surface: _cream,
    );
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: _cream,
      textTheme: base.textTheme.apply(
        fontFamily: 'PlusJakartaSans',
        bodyColor: _ink,
        displayColor: _ink,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _cream,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _forest,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: _lang,
      builder: (context, _, _) => MaterialApp(
        title: 'CircuLoop',
        debugShowCheckedModeBanner: false,
        theme: _theme(),
        home: _Shell(
          repository: repository,
          pollInterval: pollInterval,
          nearbyApi: nearbyApi ?? PublicNearbyApi(),
          profileStore: profileStore,
          meshSync: meshSync,
        ),
      ),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({
    required this.repository,
    required this.pollInterval,
    required this.nearbyApi,
    this.profileStore,
    this.meshSync,
  });
  final ListingsRepository repository;
  final Duration? pollInterval;
  final NearbyApi nearbyApi;
  final ProfileStore? profileStore;
  final MeshSync? meshSync;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  late final ProfileStore _store = widget.profileStore ?? PrefsProfileStore();
  String _senderId = 'web-${Uuid().v4()}';
  String _name = '';
  final Set<String> _mine = <String>{};
  Timer? _saveTimer;

  int _tab = 0;
  List<ListingView> _listings = const [];
  bool _loading = true;
  String? _error;
  Timer? _timer;
  final _search = TextEditingController();
  final _nameCtrl = TextEditingController();
  String _filter = 'all';
  _Sort _sort = _Sort.newest;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _load();
    final i = widget.pollInterval;
    if (i != null) _timer = Timer.periodic(i, (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveTimer?.cancel();
    _saveProfile();
    _search.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await _store.load();
    if (!mounted) return;
    setState(() {
      _name = profile.name;
      _mine.addAll(profile.listingIds);
      final senderId = profile.senderId;
      if (senderId != null && senderId.isNotEmpty) _senderId = senderId;
      if (profile.language >= 0 && profile.language < _langNames.length) {
        _lang.value = profile.language;
      }
    });
    if (_nameCtrl.text.isEmpty) _nameCtrl.text = _name;
    if (profile.senderId == null || profile.senderId!.isEmpty) {
      _saveProfile();
    }
  }

  void _saveProfile() {
    unawaited(
      _store.save(
        MarketProfile(
          name: _name,
          language: _lang.value,
          senderId: _senderId,
          listingIds: {..._mine},
        ),
      ),
    );
  }

  void _setLanguage(int index) {
    _lang.value = index;
    _saveProfile();
  }

  void _onNameChanged(String value) {
    setState(() => _name = value.trim());
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _saveProfile);
  }

  Future<List<ListingView>> _listListings() async {
    final meshSync = widget.meshSync;
    if (meshSync == null) return widget.repository.listListings();
    final listingsFuture = widget.repository.listListings();
    try {
      await meshSync.pull();
    } catch (_) {
      // The direct listings endpoint remains authoritative if mesh is down.
    }
    final items = await listingsFuture;
    final meshListings = meshSync.listings;
    if (meshListings.isEmpty) return items;
    final byId = <String, ListingView>{
      for (final item in items) item.listingId: item,
    };
    for (final item in meshListings) {
      byId.putIfAbsent(item.listingId, () => item);
    }
    return byId.values.toList(growable: false);
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) setState(() => _loading = true);
    try {
      final items = await _listListings();
      if (!mounted) return;
      final sorted = [...items]
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      setState(() {
        _listings = sorted;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      if (quiet && _listings.isNotEmpty) return;
      setState(() {
        _loading = false;
        _error = describeAppError(e);
      });
    }
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _post() async {
    final draft = await showModalBottomSheet<ListingDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _PostSheet(actorName: _name),
    );
    if (draft == null || !mounted) return;
    final postedName = (draft.actorName ?? '').trim();
    if (postedName.isNotEmpty && postedName != _name) {
      _name = postedName;
      _nameCtrl.text = postedName;
      _saveProfile();
    }
    try {
      final created = await widget.repository.createListing(draft);
      _mine.add(created.listingId);
      _saveProfile();
      if (!mounted) return;
      setState(
        () => _listings = [
          created,
          ..._listings.where((l) => l.listingId != created.listingId),
        ],
      );
      _snack(tr('posted'));
    } catch (e) {
      if (mounted) _snack(describeAppError(e));
    }
  }

  Future<void> _openDetail(ListingView l) async {
    final openChat = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => _ListingDetailSheet(
        listing: l,
        onChat: () => Navigator.of(sheetContext).pop(true),
      ),
    );
    if (openChat == true && mounted) _openChat(l);
  }

  void _openChat(ListingView l) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ChatSheet(
        listing: l,
        repository: widget.repository,
        senderId: _senderId,
        senderName: _name.isEmpty ? 'Guest' : _name,
        pollInterval: widget.pollInterval,
        meshSync: widget.meshSync,
      ),
    ).then((_) => _load(quiet: true));
  }

  void _pickLanguage() {
    showModalBottomSheet<void>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('choose_language'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < _langNames.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LanguageTile(
                    name: _langNames[i],
                    selected: _lang.value == i,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _setLanguage(i);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<ListingView> get _visible {
    final q = _search.text.trim().toLowerCase();
    final items = _listings.where((l) {
      if (_tab == 1 && !_mine.contains(l.listingId)) return false;
      if (_filter != 'all' && l.material != _filter) return false;
      if (q.isEmpty) return true;
      final hay =
          '${tr(l.material)} ${l.material} ${l.note ?? ''} ${l.actorName ?? ''}'
              .toLowerCase();
      return hay.contains(q);
    }).toList();
    final compare = switch (_sort) {
      _Sort.newest => (ListingView a, ListingView b) => b.createdAt.compareTo(
        a.createdAt,
      ),
      _Sort.heaviest => (ListingView a, ListingView b) => b.weightKg.compareTo(
        a.weightKg,
      ),
      _Sort.chats => (ListingView a, ListingView b) => b.messageCount.compareTo(
        a.messageCount,
      ),
    };
    items.sort(compare);
    return items;
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = 'all');
  }

  Widget _feed() {
    final items = _visible;
    final isMine = _tab == 1;
    final filtering = _filter != 'all' || _search.text.trim().isNotEmpty;
    final showResults = !_loading && _error == null;
    return RefreshIndicator(
      onRefresh: _load,
      color: _forest,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
        children: [
          _PageHeader(
            langCode: _langShort[_lang.value],
            onLang: _pickLanguage,
          ),
          const SizedBox(height: 20),
          Text(
            tr(isMine ? 'mine' : 'market'),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tr('tagline'),
            style: const TextStyle(color: _muted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          if (isMine)
            _ImpactCard(listings: _listings, mine: _mine)
          else
            _StatsStrip(listings: _listings),
          const SizedBox(height: 16),
          TextField(
            key: const Key('search-field'),
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: tr('search'),
              hintStyle: const TextStyle(
                color: _muted,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              prefixIcon: const Icon(Icons.search_rounded, color: _muted),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: _line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: _line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: _forest, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (final m in ['all', ..._materials.keys])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterPill(
                      label: m == 'all'
                          ? tr('all')
                          : '${_materials[m]} ${tr(m)}',
                      selected: _filter == m,
                      onTap: () => setState(() => _filter = m),
                    ),
                  ),
              ],
            ),
          ),
          if (showResults) ...[
            const SizedBox(height: 14),
            _ResultsBar(
              count: items.length,
              sort: _sort,
              onSort: (s) => setState(() => _sort = s),
            ),
          ],
          const SizedBox(height: 12),
          if (_loading)
            const Column(
              children: [_SkeletonCard(), _SkeletonCard(), _SkeletonCard()],
            )
          else if (_error != null)
            _ErrorState(message: _error!, onRetry: _load)
          else if (items.isEmpty)
            filtering
                ? _EmptyState(
                    icon: Icons.search_off_rounded,
                    title: tr('no_matches'),
                    subtitle: tr('no_matches_sub'),
                    action: TextButton.icon(
                      key: const Key('clear-filters-button'),
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                      label: Text(
                        tr('clear'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: TextButton.styleFrom(foregroundColor: _forest),
                    ),
                  )
                : _EmptyState(
                    icon: isMine
                        ? Icons.sell_outlined
                        : Icons.storefront_outlined,
                    title: tr(isMine ? 'empty_mine' : 'empty'),
                    subtitle: isMine ? null : tr('empty_sub'),
                    action: FilledButton.icon(
                      key: const Key('empty-post-button'),
                      onPressed: _post,
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: Text(
                        tr('post'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  )
          else
            LayoutBuilder(
              builder: (context, c) {
                final twoUp = c.maxWidth >= 620;
                final width = twoUp ? (c.maxWidth - 16) / 2 : c.maxWidth;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final l in items)
                      SizedBox(
                        width: width,
                        child: _ListingCard(
                          l,
                          onOpen: () => _openDetail(l),
                          onChat: () => _openChat(l),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _profile() {
    final name = _name.trim();
    final mineListings = _listings
        .where((l) => _mine.contains(l.listingId))
        .toList();
    final mineKg = mineListings.fold<int>(0, (a, l) => a + l.weightKg);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      children: [
        _PageHeader(
          langCode: _langShort[_lang.value],
          onLang: _pickLanguage,
        ),
        const SizedBox(height: 20),
        Text(
          tr('profile'),
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _line),
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _forest,
                  shape: BoxShape.circle,
                ),
                child: name.isEmpty
                    ? const Icon(Icons.person_rounded, color: _lime, size: 28)
                    : Text(
                        name[0].toUpperCase(),
                        style: const TextStyle(
                          color: _lime,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? tr('profile') : name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tr('name_hint'),
                      style: const TextStyle(color: _muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.sell_rounded,
                value: '${mineListings.length}',
                label: tr('mine'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatTile(
                icon: Icons.scale_rounded,
                value: '$mineKg kg',
                label: tr('kg_available'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextFormField(
          key: const Key('profile-name-field'),
          controller: _nameCtrl,
          maxLength: 80,
          onChanged: _onNameChanged,
          decoration: InputDecoration(
            labelText: tr('name'),
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _forest, width: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 14, color: _muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                tr('saved'),
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          tr('language'),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < _langNames.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _LanguageTile(
              name: _langNames[i],
              selected: _lang.value == i,
              onTap: () => _setLanguage(i),
            ),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: _forest,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('about'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tr('about_text'),
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'CircuLoop · v0.1',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = _tab == 3
        ? _NearbyTab(
            api: widget.nearbyApi,
            langCode: _langShort[_lang.value],
            onLang: _pickLanguage,
          )
        : _tab == 2
        ? _profile()
        : _feed();
    final fab = _tab >= 2
        ? null
        : FloatingActionButton.extended(
            onPressed: _post,
            backgroundColor: _lime,
            foregroundColor: _forest,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(
              tr('post'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          );
    final dests = [
      (Icons.storefront_rounded, tr('market')),
      (Icons.sell_rounded, tr('mine')),
      (Icons.person_rounded, tr('profile')),
      (Icons.place_rounded, tr('nearby')),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 900;
        if (wide) {
          return Scaffold(
            floatingActionButton: fab,
            body: Row(
              children: [
                NavigationRail(
                  extended: true,
                  backgroundColor: _forest,
                  minExtendedWidth: 220,
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  leading: const Padding(
                    padding: EdgeInsets.fromLTRB(8, 24, 8, 20),
                    child: Row(
                      children: [
                        Icon(Icons.recycling_rounded, color: _lime),
                        SizedBox(width: 8),
                        Text(
                          'CircuLoop',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  selectedIconTheme: const IconThemeData(color: _lime),
                  unselectedIconTheme: const IconThemeData(
                    color: Colors.white60,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: _lime,
                    fontWeight: FontWeight.w800,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: Colors.white60,
                    fontWeight: FontWeight.w700,
                  ),
                  indicatorColor: Colors.white12,
                  destinations: [
                    for (final d in dests)
                      NavigationRailDestination(
                        icon: Icon(d.$1),
                        label: Text(d.$2),
                      ),
                  ],
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: body,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          floatingActionButton: fab,
          body: SafeArea(bottom: false, child: body),
          bottomNavigationBar: NavigationBar(
            backgroundColor: _forest,
            surfaceTintColor: Colors.transparent,
            height: 68,
            indicatorColor: Colors.white12,
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (s) => TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: s.contains(WidgetState.selected)
                    ? _lime
                    : Colors.white60,
              ),
            ),
            destinations: [
              for (final d in dests)
                NavigationDestination(
                  icon: Icon(d.$1, color: Colors.white60),
                  selectedIcon: Icon(d.$1, color: _lime),
                  label: d.$2,
                ),
            ],
          ),
        );
      },
    );
  }
}

// ───────────────────────────── small pieces ────────────────────────

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.langCode,
    required this.onLang,
    this.trailing,
  });

  final String langCode;
  final VoidCallback onLang;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _forest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.recycling_rounded, color: _lime, size: 20),
        ),
        const SizedBox(width: 10),
        const Text(
          'CircuLoop',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -.3,
          ),
        ),
        const Spacer(),
        if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
        _LangPill(code: langCode, onTap: onLang),
      ],
    );
  }
}

class _ResultsBar extends StatelessWidget {
  const _ResultsBar({
    required this.count,
    required this.sort,
    required this.onSort,
  });

  final int count;
  final _Sort sort;
  final ValueChanged<_Sort> onSort;

  @override
  Widget build(BuildContext context) {
    final label = count == 1
        ? '1 ${tr('listing_one')}'
        : '$count ${tr('listings')}';
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: _muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        PopupMenuButton<_Sort>(
          key: const Key('sort-button'),
          initialValue: sort,
          onSelected: onSort,
          position: PopupMenuPosition.under,
          color: Colors.white,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          itemBuilder: (_) => [
            for (final s in _Sort.values)
              PopupMenuItem<_Sort>(
                value: s,
                child: Row(
                  children: [
                    Icon(
                      _sortIcon(s),
                      size: 17,
                      color: s == sort ? _forest : _muted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _sortLabel(s),
                      style: TextStyle(
                        fontWeight: s == sort
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: s == sort ? _forest : _ink,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.swap_vert_rounded, size: 16, color: _moss),
                const SizedBox(width: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    _sortLabel(sort),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: _forest,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.expand_more_rounded, size: 16, color: _muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({required this.code, required this.onTap});
  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: _line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.language_rounded, size: 17, color: _muted),
              const SizedBox(width: 5),
              Text(
                code,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _forest : Colors.white,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? _forest : _line),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : _ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip({required this.listings});
  final List<ListingView> listings;

  @override
  Widget build(BuildContext context) {
    final kg = listings.fold<int>(0, (a, l) => a + l.weightKg);
    final chats = listings.where((l) => l.messageCount > 0).length;
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.inventory_2_rounded,
            value: '${listings.length}',
            label: tr('listings'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            icon: Icons.scale_rounded,
            value: '$kg kg',
            label: tr('kg_available'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatTile(
            icon: Icons.chat_bubble_rounded,
            value: '$chats',
            label: tr('open_chats'),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: _moss),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: _muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── listing card ────────────────────────

class _ListingDetailSheet extends StatelessWidget {
  const _ListingDetailSheet({required this.listing, required this.onChat});

  final ListingView listing;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    final seller = (l.actorName ?? '').trim();
    final note = (l.note ?? '').trim();
    final (condBg, condFg) = _conditionColors(l.condition);
    final tint = _materialTints[l.material] ?? _cream;
    final shortId = l.listingId.length >= 8
        ? l.listingId.substring(0, 8)
        : l.listingId;
    return Padding(
      key: const Key('listing-detail-sheet'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _materials[l.material] ?? '♻️',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(l.material),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '#$shortId · ${_ago(l.createdAt)}',
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(backgroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.scale_rounded,
                  label: '${l.weightKg} kg',
                  bg: _mintSoft,
                  fg: _forest,
                ),
                _InfoChip(label: tr(l.condition), bg: condBg, fg: condFg),
                if (seller.isNotEmpty)
                  _InfoChip(
                    icon: Icons.person_rounded,
                    label: seller,
                    bg: const Color(0xFFF3F1E8),
                    fg: _muted,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              tr('details'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: note.isEmpty ? _cream : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _line),
              ),
              child: Text(
                note.isEmpty ? tr('no_note') : note,
                style: TextStyle(
                  color: note.isEmpty ? _muted : _ink,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: note.isEmpty ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.chat_bubble_outline_rounded,
                    value: '${l.messageCount}',
                    label: tr('messages'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    icon: Icons.schedule_rounded,
                    value: _ago(l.createdAt),
                    label: tr('posted_ago'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                key: const Key('detail-chat-button'),
                onPressed: onChat,
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                label: Text(
                  l.messageCount > 0
                      ? '${tr('message')} · ${l.messageCount}'
                      : tr('message'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _forest,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard(this.l, {required this.onOpen, required this.onChat});
  final ListingView l;
  final VoidCallback onOpen;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final seller = (l.actorName ?? '').trim();
    final note = (l.note ?? '').trim();
    final (condBg, condFg) = _conditionColors(l.condition);
    final tint = _materialTints[l.material] ?? _cream;
    final shortId = l.listingId.length >= 8
        ? l.listingId.substring(0, 8)
        : l.listingId;
    return Container(
      key: Key('listing-card-${l.listingId}'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0C3B2E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          hoverColor: _limeSoft.withValues(alpha: .45),
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        _materials[l.material] ?? '♻️',
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tr(l.material),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 17,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _ago(l.createdAt),
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _InfoChip(
                                icon: Icons.scale_rounded,
                                label: '${l.weightKg} kg',
                                bg: _mintSoft,
                                fg: _forest,
                              ),
                              _InfoChip(
                                label: tr(l.condition),
                                bg: condBg,
                                fg: condFg,
                              ),
                              if (seller.isNotEmpty)
                                _InfoChip(
                                  icon: Icons.person_rounded,
                                  label: seller,
                                  bg: const Color(0xFFF3F1E8),
                                  fg: _muted,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (note.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: _ink,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '#$shortId',
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: .4,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 12,
                              color: _muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: onChat,
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 17,
                      ),
                      label: Text(
                        l.messageCount > 0
                            ? '${tr('chat')} · ${l.messageCount}'
                            : tr('chat'),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: _mintSoft,
                        foregroundColor: _forest,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });
  final IconData? icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatefulWidget {
  const _SkeletonCard();

  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: .45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _bar(double w, double h) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: const Color(0xFFEDEBE0),
      borderRadius: BorderRadius.circular(999),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFFEDEBE0),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(120, 15),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _bar(62, 22),
                      const SizedBox(width: 6),
                      _bar(78, 22),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _bar(double.infinity, 11),
                  const SizedBox(height: 7),
                  _bar(180, 11),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: Color(0xFFECEAE0),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34, color: _muted),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 13, height: 1.35),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: _dangerSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: _danger,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _ink, height: 1.35),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(
              tr('retry'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.name,
    required this.selected,
    required this.onTap,
  });
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _forest : Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? _forest : _line),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? Colors.white12 : _mintSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.translate_rounded,
                  size: 19,
                  color: selected ? _lime : _forest,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : _ink,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded, color: _lime),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── impact card ─────────────────────────

/// Kg diverted is real (sum of your listings). CO2 is a rough estimate.
class _ImpactCard extends StatelessWidget {
  const _ImpactCard({required this.listings, required this.mine});
  final List<ListingView> listings;
  final Set<String> mine;

  @override
  Widget build(BuildContext context) {
    final kg = listings
        .where((l) => mine.contains(l.listingId))
        .fold<int>(0, (a, l) => a + l.weightKg);
    final co2 = (kg * 1.5)
        .round(); // ≈1.5 kg CO2e per kg recycled; replace with sourced factors
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _forest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260C3B2E),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.eco_rounded, color: _lime, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('impact'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '$kg kg',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '≈ $co2 kg CO₂e',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _lime,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tr('impact_sub'),
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── post sheet ──────────────────────────

class _PostSheet extends StatefulWidget {
  const _PostSheet({required this.actorName});
  final String actorName;

  @override
  State<_PostSheet> createState() => _PostSheetState();
}

class _PostSheetState extends State<_PostSheet> {
  String _material = _materials.keys.first;
  String _condition = _conditions.first;
  final _weight = TextEditingController();
  final _note = TextEditingController();
  late final TextEditingController _name = TextEditingController(
    text: widget.actorName,
  );
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _weight.dispose();
    _note.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final w = int.parse(_weight.text.trim());
    final note = _note.text.trim();
    final name = _name.text.trim();
    Navigator.of(context).pop(
      ListingDraft(
        listingId: Uuid().v4(),
        lotId: Uuid().v4(),
        material: _material,
        condition: _condition,
        weightKg: w,
        note: note.isEmpty ? null : note,
        actorName: name.isEmpty ? null : name,
      ),
    );
  }

  InputDecoration _fieldDecoration({String? hint, String? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _muted,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      suffixText: suffix,
      suffixStyle: const TextStyle(color: _muted, fontWeight: FontWeight.w800),
      errorStyle: const TextStyle(
        color: _danger,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _forest, width: 1.6),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(
      t,
      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('post'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.4,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                  ),
                ],
              ),
              _label(tr('material')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in _materials.keys)
                    _PickPill(
                      label: '${_materials[m]} ${tr(m)}',
                      selected: _material == m,
                      onTap: () => setState(() => _material = m),
                    ),
                ],
              ),
              _label(tr('condition')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in _conditions)
                    _PickPill(
                      label: tr(c),
                      selected: _condition == c,
                      onTap: () => setState(() => _condition = c),
                    ),
                ],
              ),
              _label(tr('weight')),
              TextFormField(
                key: const Key('weight-field'),
                controller: _weight,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final w = int.tryParse((value ?? '').trim());
                  if (w == null || w <= 0) {
                    return 'Enter a whole weight above 0 kg.';
                  }
                  if (w > 1000000) return 'Keep the weight under 1,000,000 kg.';
                  return null;
                },
                decoration: _fieldDecoration(
                  hint: tr('weight_hint'),
                  suffix: 'kg',
                ),
              ),
              _label(tr('note')),
              TextFormField(
                key: const Key('note-field'),
                controller: _note,
                maxLines: 3,
                maxLength: 500,
                decoration: _fieldDecoration(hint: tr('note_hint')),
              ),
              _label(tr('your_name')),
              TextFormField(
                key: const Key('actor-field'),
                controller: _name,
                maxLength: 80,
                decoration: _fieldDecoration(hint: tr('name_hint')),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  key: const Key('post-listing-button'),
                  onPressed: _submit,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(
                    tr('post'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: _forest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickPill extends StatelessWidget {
  const _PickPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _forest : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? _forest : _line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: selected ? Colors.white : _ink,
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── chat sheet ──────────────────────────

class _ChatSheet extends StatefulWidget {
  const _ChatSheet({
    required this.listing,
    required this.repository,
    required this.senderId,
    required this.senderName,
    required this.pollInterval,
    this.meshSync,
  });
  final ListingView listing;
  final ListingsRepository repository;
  final String senderId;
  final String senderName;
  final Duration? pollInterval;
  final MeshSync? meshSync;

  @override
  State<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<_ChatSheet> {
  List<ChatMessageView> _messages = const [];
  final Set<String> _pending = <String>{};
  final Set<String> _failed = <String>{};
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;
  String? _error;
  bool _showJump = false;

  /// Picked exactly once when this chat sheet opens, then reused for every
  /// send in the session. Never reranked while the sheet stays open.
  MeshRouteSelection? _route;
  late final Future<MeshRouteSelection?> _routeFuture;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _routeFuture = _selectRoute();
    unawaited(
      _routeFuture.then((route) {
        if (!mounted || route == null) return;
        setState(() => _route = route);
      }),
    );
    _load();
    final i = widget.pollInterval;
    if (i != null) _timer = Timer.periodic(i, (_) => _load());
  }

  Future<MeshRouteSelection?> _selectRoute() async {
    final meshSync = widget.meshSync;
    if (meshSync == null) return null;
    try {
      return await meshSync.selectChatRoute();
    } catch (_) {
      // No mesh route is available; chat keeps using the repository path.
      return null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.removeListener(_onScroll);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final show = _scroll.hasClients && _scroll.position.extentAfter > 200;
    if (show != _showJump) setState(() => _showJump = show);
  }

  Future<void> _load() async {
    try {
      final fetched = await widget.repository.listMessages(
        widget.listing.listingId,
      );
      if (!mounted) return;
      final byId = <String, ChatMessageView>{
        for (final message
            in widget.meshSync?.chats ?? const <ChatMessageView>[])
          if (message.listingId == widget.listing.listingId)
            message.messageId: message,
        for (final message in fetched) message.messageId: message,
      };
      final serverIds = byId.keys.toSet();
      final local = _messages.where(
        (m) =>
            !serverIds.contains(m.messageId) &&
            (_pending.contains(m.messageId) || _failed.contains(m.messageId)),
      );
      final merged = <ChatMessageView>[...byId.values, ...local]
        ..sort((a, b) => a.ts.compareTo(b.ts));
      final grew = merged.length > _messages.length;
      setState(() {
        _messages = merged;
        _error = null;
      });
      if (grew) _toBottom();
    } catch (e) {
      if (mounted && _messages.isEmpty) {
        setState(() => _error = describeAppError(e));
      }
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty) return;
    if (body.length > 2000) {
      setState(() => _error = 'Message must be 2,000 characters or fewer.');
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final local = ChatMessageView(
      messageId: Uuid().v4(),
      listingId: widget.listing.listingId,
      senderId: widget.senderId,
      senderName: widget.senderName,
      body: body,
      ts: now,
      createdAt: now,
    );
    _input.clear();
    setState(() {
      _messages = [..._messages, local];
      _pending.add(local.messageId);
      _error = null;
    });
    _toBottom();
    await _deliver(local);
  }

  Future<void> _deliver(ChatMessageView local) async {
    setState(() {
      _pending.add(local.messageId);
      _failed.remove(local.messageId);
      _error = null;
    });
    try {
      final route = await _routeFuture;
      final meshSync = widget.meshSync;
      if (meshSync != null && route != null) {
        // Reuse the route picked when this chat opened. No reranking and no
        // silent fallback: a failed send stays retryable on the same route.
        final report = await meshSync.publishChat(
          MeshChatDraft(
            messageId: local.messageId,
            listingId: local.listingId,
            senderId: local.senderId,
            senderName: local.senderName,
            body: local.body,
            ts: local.ts,
          ),
          route: route,
        );
        if ((report.sentCounts[route.transportId] ?? 0) <= 0) {
          throw MeshTransportException(
            'The selected mesh route did not accept the message',
          );
        }
        if (!mounted) return;
        setState(() {
          _pending.remove(local.messageId);
          _error = null;
        });
      } else {
        final sent = await widget.repository.sendMessage(
          widget.listing.listingId,
          MessageDraft(
            messageId: local.messageId,
            senderId: local.senderId,
            senderName: local.senderName,
            body: local.body,
          ),
        );
        if (!mounted) return;
        setState(() {
          _pending.remove(local.messageId);
          _error = null;
          _messages = [
            for (final m in _messages)
              if (m.messageId == local.messageId) sent else m,
          ];
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pending.remove(local.messageId);
        _failed.add(local.messageId);
        _error = e is MeshTransportException
            ? 'The selected mesh route could not deliver the message. Retry or reopen the chat.'
            : describeAppError(e);
      });
    }
  }

  Widget _bubble(ChatMessageView m) {
    final mine = m.senderId == widget.senderId;
    final pending = _pending.contains(m.messageId);
    final failed = _failed.contains(m.messageId);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .74,
        ),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 8),
        decoration: BoxDecoration(
          color: mine ? _forest : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 6),
            bottomRight: Radius.circular(mine ? 6 : 18),
          ),
          border: mine ? null : Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  m.senderName,
                  style: const TextStyle(
                    color: _moss,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ),
            Opacity(
              opacity: pending ? .65 : 1,
              child: Text(
                m.body,
                style: TextStyle(
                  color: mine ? Colors.white : _ink,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Align(
              alignment: Alignment.bottomRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (failed) ...[
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 12,
                      color: _danger,
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      key: Key('retry-message-${m.messageId}'),
                      onTap: () => _deliver(m),
                      child: Text(
                        tr('retry'),
                        style: const TextStyle(
                          color: _danger,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (pending) ...[
                    Icon(
                      Icons.schedule_rounded,
                      size: 11,
                      color: mine ? Colors.white70 : _muted,
                    ),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    _clock(m.ts),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: mine ? Colors.white60 : _muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    final seller = (l.actorName ?? '').trim();
    final canSend = _input.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _materialTints[l.material] ?? _cream,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      _materials[l.material] ?? '♻️',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(l.material),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${l.weightKg} kg · ${tr(l.condition)}${seller.isEmpty ? '' : ' · $seller'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_route != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            'via ${_route!.label}',
                            key: const Key('chat-route-label'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _line),
            Expanded(
              child: Stack(
                children: [
                  if (_messages.isEmpty)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Color(0xFFECEAE0),
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              '👋',
                              style: TextStyle(fontSize: 30),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tr('no_msgs'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr('chat_hint'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _muted,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) => _bubble(_messages[i]),
                    ),
                  if (_showJump)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: FloatingActionButton.small(
                        heroTag: 'chat-jump-to-latest',
                        tooltip: 'Latest',
                        onPressed: _toBottom,
                        backgroundColor: _forest,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        child: const Icon(
                          Icons.arrow_downward_rounded,
                          size: 18,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: _danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('message-input'),
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: tr('type_msg'),
                        hintStyle: const TextStyle(
                          color: _muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(color: _line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(color: _line),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: const BorderSide(
                            color: _forest,
                            width: 1.6,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: tr('send'),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: FilledButton(
                        key: const Key('send-message-button'),
                        onPressed: canSend ? _send : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: _forest,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _line,
                          disabledForegroundColor: _muted,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Icon(Icons.send_rounded, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── nearby tab ──────────────────────────

class _NearbyTab extends StatefulWidget {
  const _NearbyTab({
    required this.api,
    required this.langCode,
    required this.onLang,
  });
  final NearbyApi api;
  final String langCode;
  final VoidCallback onLang;

  @override
  State<_NearbyTab> createState() => _NearbyTabState();
}

class _NearbyTabState extends State<_NearbyTab> {
  City _city = kCities.first;
  List<WeatherDay>? _weather;
  List<RecyclingPoint>? _points;
  String? _wErr;
  String? _pErr;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _weather = null;
      _points = null;
      _wErr = null;
      _pErr = null;
    });
    final c = _city;
    widget.api
        .weather(c.lat, c.lon)
        .then((w) {
          if (mounted && c == _city) setState(() => _weather = w);
        })
        .catchError((Object _) {
          if (mounted) setState(() => _wErr = 'Weather unavailable');
        });
    widget.api
        .recyclers(c.lat, c.lon)
        .then((p) {
          if (mounted && c == _city) setState(() => _points = p);
        })
        .catchError((Object _) {
          if (mounted) {
            setState(() => _pErr = 'Map data unavailable. Try again.');
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final w = _weather;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      children: [
        _PageHeader(
          langCode: widget.langCode,
          onLang: widget.onLang,
          trailing: IconButton(
            key: const Key('nearby-refresh-button'),
            tooltip: tr('refresh'),
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: _forest,
              side: const BorderSide(color: _line),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          tr('nearby'),
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          tr('nearby_sub'),
          style: const TextStyle(color: _muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final c in kCities)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: c.name,
                    selected: _city == c,
                    onTap: () {
                      setState(() => _city = c);
                      _load();
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionTitle(icon: Icons.wb_cloudy_rounded, title: tr('pickup')),
        const SizedBox(height: 10),
        if (_wErr != null)
          Text(_wErr!, style: const TextStyle(color: _muted))
        else if (w == null)
          const LinearProgressIndicator(color: _moss, backgroundColor: _line)
        else ...[
          Row(
            children: [
              for (var i = 0; i < w.length; i++)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(right: i == w.length - 1 ? 0 : 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: w[i].rainPct >= 50
                          ? const Color(0xFFE3EEFA)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _line),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekdays[w[i].date.weekday - 1],
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          w[i].rainPct >= 50 ? '🌧️' : '☀️',
                          style: const TextStyle(fontSize: 26),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${w[i].rainPct}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          '${w[i].tempMaxC.round()}°',
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: w.any((d) => d.rainPct >= 50)
                  ? const Color(0xFFFDF1D7)
                  : _limeSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  w.any((d) => d.rainPct >= 50)
                      ? Icons.umbrella_rounded
                      : Icons.wb_sunny_rounded,
                  size: 18,
                  color: _forest,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    w.any((d) => d.rainPct >= 50)
                        ? tr('rain_day')
                        : tr('good_day'),
                    style: const TextStyle(
                      color: _forest,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        _SectionTitle(icon: Icons.recycling_rounded, title: tr('drop')),
        const SizedBox(height: 10),
        if (_pErr != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_pErr!, style: const TextStyle(color: _muted)),
              const SizedBox(height: 6),
              FilledButton.tonalIcon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  tr('retry'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _mintSoft,
                  foregroundColor: _forest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          )
        else if (_points == null)
          const LinearProgressIndicator(color: _moss, backgroundColor: _line)
        else if (_points!.isEmpty)
          Text(tr('none_found'), style: const TextStyle(color: _muted))
        else
          for (final p in _points!.take(15))
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _mintSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('♻️', style: TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        if (p.accepts.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children: [
                              for (final a in p.accepts.take(4))
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F1E8),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    a,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: _muted,
                                    ),
                                  ),
                                ),
                              if (p.accepts.length > 4)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _limeSoft,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '+${p.accepts.length - 4}',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: _forest,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _limeSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${p.distanceKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _forest,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Data: OpenStreetMap contributors (Overpass) · Open-Meteo',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _moss),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
      ],
    );
  }
}

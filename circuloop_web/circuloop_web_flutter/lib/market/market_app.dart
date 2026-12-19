import 'dart:async';

import 'package:circuloop_web_client/circuloop_web_client.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../listings_repository.dart';
import 'nearby_api.dart';

// ───────────────────────────── palette ─────────────────────────────
const _forest = Color(0xFF0C3B2E);
const _moss = Color(0xFF2E7D5B);
const _lime = Color(0xFFC8F169);
const _cream = Color(0xFFF5F3EA);
const _ink = Color(0xFF10201A);
const _muted = Color(0xFF6B7A72);
const _line = Color(0xFFE6E3D6);

// ───────────────────────────── languages ───────────────────────────
const _langNames = ['English', 'हिन्दी', 'తెలుగు'];
final ValueNotifier<int> _lang = ValueNotifier<int>(0);

const _s = <String, List<String>>{
  'market': ['Market', 'बाज़ार', 'మార్కెట్'],
  'mine': ['My listings', 'मेरी लिस्टिंग', 'నా లిస్టింగ్‌లు'],
  'profile': ['Profile', 'प्रोफ़ाइल', 'ప్రొఫైల్'],
  'search': ['Search material, note or seller', 'खोजें', 'వెతకండి'],
  'all': ['All', 'सभी', 'అన్నీ'],
  'post': ['Post listing', 'लिस्टिंग डालें', 'లిస్టింగ్ పెట్టండి'],
  'chat': ['Chat', 'चैट', 'చాట్'],
  'retry': ['Retry', 'फिर कोशिश करें', 'మళ్ళీ ప్రయత్నించండి'],
  'empty': ['No listings yet', 'अभी कोई लिस्टिंग नहीं', 'ఇంకా లిస్టింగ్‌లు లేవు'],
  'empty_mine': [
    'Listings you post appear here',
    'आपकी लिस्टिंग यहाँ दिखेंगी',
    'మీరు పెట్టిన లిస్టింగ్‌లు ఇక్కడ కనిపిస్తాయి'
  ],
  'name': ['Your name', 'आपका नाम', 'మీ పేరు'],
  'language': ['Language', 'भाषा', 'భాష'],
  'material': ['Material', 'माल', 'సరుకు'],
  'condition': ['Condition', 'स्थिति', 'స్థితి'],
  'weight': ['Weight (kg)', 'वज़न (किलो)', 'బరువు (కిలో)'],
  'note': ['Note (optional)', 'नोट (वैकल्पिक)', 'గమనిక (ఐచ్ఛికం)'],
  'send': ['Send', 'भेजें', 'పంపండి'],
  'type_msg': ['Type a message', 'संदेश लिखें', 'సందేశం రాయండి'],
  'no_msgs': ['Say hello 👋', 'नमस्ते कहें 👋', 'హలో చెప్పండి 👋'],
  'posted': ['Listing posted', 'लिस्टिंग डाली गई', 'లిస్టింగ్ పోస్ట్ అయింది'],
  'nearby': ['Nearby', 'आस-पास', 'సమీపంలో'],
  'pickup': ['Pickup weather', 'उठाने का मौसम', 'తీసుకునే వాతావరణం'],
  'good_day': ['Good pickup day', 'उठाने के लिए अच्छा दिन', 'తీసుకోవడానికి మంచి రోజు'],
  'rain_day': ['Rain likely: cover cardboard & e-waste', 'बारिश: गत्ता और ई-कचरा ढकें', 'వర్షం: అట్టలు, ఈ-వ్యర్థాలు కప్పండి'],
  'drop': ['Recycling points near you', 'आपके पास रीसायकल केंद्र', 'మీ సమీపంలో రీసైక్లింగ్ కేంద్రాలు'],
  'none_found': ['No points found in 8 km', '8 किमी में कोई केंद्र नहीं', '8 కి.మీ.లో కేంద్రాలు లేవు'],
  'impact': ['Your impact', 'आपका असर', 'మీ ప్రభావం'],
  'tagline': [
    'Local circular-economy marketplace',
    'स्थानीय सर्कुलर-इकॉनमी बाज़ार',
    'స్థానిక సర్క్యులర్ ఎకానమీ మార్కెట్'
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

String _ago(int epochMs) {
  final d = DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(epochMs));
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}

// ─────────────────────────────── app ───────────────────────────────

/// CircuLoop marketplace UI on top of the generated Serverpod client.
/// Everything it shows comes from [ListingsRepository] (list / create /
/// messages / sendMessage), so it works against the real server or a fake.
class CircuLoopMarketApp extends StatelessWidget {
  const CircuLoopMarketApp({
    super.key,
    required this.repository,
    this.pollInterval = const Duration(seconds: 3),
    this.nearbyApi,
  });

  final ListingsRepository repository;
  final Duration? pollInterval;
  final NearbyApi? nearbyApi;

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
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
          .apply(bodyColor: _ink, displayColor: _ink),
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
  });
  final ListingsRepository repository;
  final Duration? pollInterval;
  final NearbyApi nearbyApi;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  static final String _senderId = 'web-${Uuid().v4()}';
  static String _name = '';
  static final Set<String> _mine = <String>{};

  int _tab = 0;
  List<ListingView> _listings = const [];
  bool _loading = true;
  String? _error;
  Timer? _timer;
  final _search = TextEditingController();
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
    final i = widget.pollInterval;
    if (i != null) _timer = Timer.periodic(i, (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) setState(() => _loading = true);
    try {
      final items = await widget.repository.listListings();
      if (!mounted) return;
      final sorted = [...items]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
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
      ..showSnackBar(SnackBar(
        content: Text(m),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _forest,
      ));
  }

  Future<void> _post() async {
    final draft = await showModalBottomSheet<ListingDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _cream,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _PostSheet(actorName: _name),
    );
    if (draft == null || !mounted) return;
    try {
      final created = await widget.repository.createListing(draft);
      _mine.add(created.listingId);
      if (!mounted) return;
      setState(() => _listings = [created, ..._listings.where((l) => l.listingId != created.listingId)]);
      _snack(tr('posted'));
    } catch (e) {
      if (mounted) _snack(describeAppError(e));
    }
  }

  void _openChat(ListingView l) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _cream,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _ChatSheet(
        listing: l,
        repository: widget.repository,
        senderId: _senderId,
        senderName: _name.isEmpty ? 'Guest' : _name,
        pollInterval: widget.pollInterval,
      ),
    ).then((_) => _load(quiet: true));
  }

  List<ListingView> get _visible {
    final q = _search.text.trim().toLowerCase();
    return _listings.where((l) {
      if (_tab == 1 && !_mine.contains(l.listingId)) return false;
      if (_filter != 'all' && l.material != _filter) return false;
      if (q.isEmpty) return true;
      final hay = '${tr(l.material)} ${l.material} ${l.note ?? ''} ${l.actorName ?? ''}'.toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  Widget _feed() {
    final items = _visible;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        children: [
          Text(tr(_tab == 0 ? 'market' : 'mine'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.6)),
          Text(tr('tagline'), style: const TextStyle(color: _muted, fontWeight: FontWeight.w600)),
          if (_tab == 1) _impactCard(),
          const SizedBox(height: 14),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: tr('search'),
              prefixIcon: const Icon(Icons.search_rounded),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: _line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: _line),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final m in ['all', ..._materials.keys])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(m == 'all' ? tr('all') : '${_materials[m]} ${tr(m)}'),
                      selected: _filter == m,
                      onSelected: (_) => setState(() => _filter = m),
                      selectedColor: _forest,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _filter == m ? Colors.white : _ink,
                      ),
                      showCheckmark: false,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: _line),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Column(children: [
              const SizedBox(height: 30),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: Text(tr('retry'))),
            ])
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(
                child: Text(tr(_tab == 0 ? 'empty' : 'empty_mine'),
                    style: const TextStyle(color: _muted, fontWeight: FontWeight.w700)),
              ),
            )
          else
            for (final l in items) _ListingCard(l, onChat: () => _openChat(l)),
        ],
      ),
    );
  }

  /// Kg diverted is real (sum of your listings). CO2 is a rough estimate.
  Widget _impactCard() {
    final kg = _listings
        .where((l) => _mine.contains(l.listingId))
        .fold<int>(0, (a, l) => a + l.weightKg);
    final co2 = (kg * 1.5).round(); // ≈1.5 kg CO2e per kg recycled; replace with sourced factors
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: _forest, borderRadius: BorderRadius.circular(24)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('impact'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
            Text('$kg kg', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
          ]),
        ),
        Text('≈ $co2 kg CO₂e',
            style: const TextStyle(color: _lime, fontSize: 16, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _profile() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text(tr('profile'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.6)),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: _name,
          maxLength: 80,
          onChanged: (v) => _name = v.trim(),
          decoration: InputDecoration(
            labelText: tr('name'),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
        const SizedBox(height: 14),
        Text(tr('language'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 8),
        for (var i = 0; i < _langNames.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => _lang.value = i,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _lang.value == i ? _forest : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _lang.value == i ? _forest : _line),
                ),
                child: Row(children: [
                  Expanded(
                    child: Text(_langNames[i],
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: _lang.value == i ? Colors.white : _ink,
                        )),
                  ),
                  if (_lang.value == i) const Icon(Icons.check_circle_rounded, color: _lime),
                ]),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = _tab == 3
        ? _NearbyTab(api: widget.nearbyApi)
        : _tab == 2
            ? _profile()
            : _feed();
    final fab = _tab >= 2
        ? null
        : FloatingActionButton.extended(
            onPressed: _post,
            backgroundColor: _lime,
            foregroundColor: _forest,
            icon: const Icon(Icons.add_rounded),
            label: Text(tr('post'), style: const TextStyle(fontWeight: FontWeight.w800)),
          );
    final dests = [
      (Icons.storefront_rounded, tr('market')),
      (Icons.sell_rounded, tr('mine')),
      (Icons.person_rounded, tr('profile')),
      (Icons.place_rounded, tr('nearby')),
    ];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 900;
      if (wide) {
        return Scaffold(
          floatingActionButton: fab,
          body: Row(children: [
            NavigationRail(
              extended: true,
              backgroundColor: _forest,
              minExtendedWidth: 220,
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              leading: const Padding(
                padding: EdgeInsets.fromLTRB(8, 24, 8, 20),
                child: Text('♻️ CircuLoop',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              selectedIconTheme: const IconThemeData(color: _lime),
              unselectedIconTheme: const IconThemeData(color: Colors.white60),
              selectedLabelTextStyle: const TextStyle(color: _lime, fontWeight: FontWeight.w800),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white60, fontWeight: FontWeight.w700),
              indicatorColor: Colors.white12,
              destinations: [
                for (final d in dests)
                  NavigationRailDestination(icon: Icon(d.$1), label: Text(d.$2)),
              ],
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: body),
              ),
            ),
          ]),
        );
      }
      return Scaffold(
        floatingActionButton: fab,
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: NavigationBar(
          backgroundColor: _forest,
          indicatorColor: Colors.white12,
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: s.contains(WidgetState.selected) ? _lime : Colors.white60,
              )),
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
    });
  }
}

// ───────────────────────────── listing card ────────────────────────

class _ListingCard extends StatelessWidget {
  const _ListingCard(this.l, {required this.onChat});
  final ListingView l;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final seller = (l.actorName ?? '').trim();
    final note = (l.note ?? '').trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _line),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: _cream, borderRadius: BorderRadius.circular(18)),
          child: Text(_materials[l.material] ?? '♻️', style: const TextStyle(fontSize: 32)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(tr(l.material),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5)),
              ),
              Text(_ago(l.createdAt), style: const TextStyle(color: _muted, fontSize: 12)),
            ]),
            const SizedBox(height: 2),
            Text('${l.weightKg} kg · ${tr(l.condition)}${seller.isEmpty ? '' : ' · $seller'}',
                style: const TextStyle(color: _muted, fontWeight: FontWeight.w600, fontSize: 13)),
            if (note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(note, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onChat,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: Text(l.messageCount > 0 ? '${tr('chat')} · ${l.messageCount}' : tr('chat')),
              style: OutlinedButton.styleFrom(
                foregroundColor: _forest,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ]),
        ),
      ]),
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
  String? _err;

  @override
  void dispose() {
    _weight.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final w = int.tryParse(_weight.text.trim());
    if (w == null || w <= 0 || w > 1000000) {
      setState(() => _err = 'Enter a whole weight between 1 and 1,000,000 kg.');
      return;
    }
    final note = _note.text.trim();
    if (note.length > 500) {
      setState(() => _err = 'Note must be 500 characters or fewer.');
      return;
    }
    Navigator.of(context).pop(ListingDraft(
      listingId: Uuid().v4(),
      lotId: Uuid().v4(),
      material: _material,
      condition: _condition,
      weightKg: w,
      note: note.isEmpty ? null : note,
      actorName: widget.actorName.isEmpty ? null : widget.actorName,
    ));
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('post'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          _label(tr('material')),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in _materials.keys)
              ChoiceChip(
                label: Text('${_materials[m]} ${tr(m)}'),
                selected: _material == m,
                showCheckmark: false,
                selectedColor: _forest,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                    fontWeight: FontWeight.w700, color: _material == m ? Colors.white : _ink),
                onSelected: (_) => setState(() => _material = m),
              ),
          ]),
          _label(tr('condition')),
          Wrap(spacing: 8, children: [
            for (final c in _conditions)
              ChoiceChip(
                label: Text(tr(c)),
                selected: _condition == c,
                showCheckmark: false,
                selectedColor: _forest,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                    fontWeight: FontWeight.w700, color: _condition == c ? Colors.white : _ink),
                onSelected: (_) => setState(() => _condition = c),
              ),
          ]),
          _label(tr('weight')),
          TextField(
            controller: _weight,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          _label(tr('note')),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
          if (_err != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_err!, style: const TextStyle(color: Color(0xFFD9363E), fontWeight: FontWeight.w700)),
            ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: Text(tr('post')),
            ),
          ),
        ]),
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
  });
  final ListingView listing;
  final ListingsRepository repository;
  final String senderId;
  final String senderName;
  final Duration? pollInterval;

  @override
  State<_ChatSheet> createState() => _ChatSheetState();
}

class _ChatSheetState extends State<_ChatSheet> {
  List<ChatMessageView> _messages = const [];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    final i = widget.pollInterval;
    if (i != null) _timer = Timer.periodic(i, (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final m = await widget.repository.listMessages(widget.listing.listingId);
      if (!mounted) return;
      final grew = m.length != _messages.length;
      setState(() {
        _messages = m;
        _error = null;
      });
      if (grew) _toBottom();
    } catch (e) {
      if (mounted && _messages.isEmpty) setState(() => _error = describeAppError(e));
    }
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final body = _input.text.trim();
    if (body.isEmpty || _sending) return;
    if (body.length > 2000) {
      setState(() => _error = 'Message must be 2,000 characters or fewer.');
      return;
    }
    setState(() => _sending = true);
    try {
      final sent = await widget.repository.sendMessage(
        widget.listing.listingId,
        MessageDraft(
          messageId: Uuid().v4(),
          senderId: widget.senderId,
          senderName: widget.senderName,
          body: body,
        ),
      );
      if (!mounted) return;
      _input.clear();
      setState(() {
        _sending = false;
        _error = null;
        if (!_messages.any((m) => m.messageId == sent.messageId)) {
          _messages = [..._messages, sent];
        }
      });
      _toBottom();
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = describeAppError(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listing;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .7,
        child: Column(children: [
          ListTile(
            leading: Text(_materials[l.material] ?? '♻️', style: const TextStyle(fontSize: 30)),
            title: Text(tr(l.material), style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text('${l.weightKg} kg · ${l.actorName ?? ''}'),
            trailing: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const Divider(height: 1, color: _line),
          Expanded(
            child: _messages.isEmpty
                ? Center(child: Text(tr('no_msgs'), style: const TextStyle(color: _muted)))
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final m = _messages[i];
                      final mine = m.senderId == widget.senderId;
                      return Align(
                        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 320),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: mine ? _forest : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: mine ? _forest : _line),
                          ),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            if (!mine)
                              Text(m.senderName,
                                  style: const TextStyle(
                                      color: _moss, fontWeight: FontWeight.w800, fontSize: 11.5)),
                            Text(m.body, style: TextStyle(color: mine ? Colors.white : _ink)),
                          ]),
                        ),
                      );
                    },
                  ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(_error!, style: const TextStyle(color: Color(0xFFD9363E), fontSize: 12.5)),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: tr('type_msg'),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _sending ? null : _send,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                child: Text(tr('send')),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────────── nearby tab ──────────────────────────

class _NearbyTab extends StatefulWidget {
  const _NearbyTab({required this.api});
  final NearbyApi api;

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
    widget.api.weather(c.lat, c.lon).then((w) {
      if (mounted && c == _city) setState(() => _weather = w);
    }).catchError((Object _) {
      if (mounted) setState(() => _wErr = 'Weather unavailable');
    });
    widget.api.recyclers(c.lat, c.lon).then((p) {
      if (mounted && c == _city) setState(() => _points = p);
    }).catchError((Object _) {
      if (mounted) setState(() => _pErr = 'Map data unavailable. Try again.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = _weather;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text(tr('nearby'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -.6)),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final c in kCities)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(c.name),
                  selected: _city == c,
                  showCheckmark: false,
                  selectedColor: _forest,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                      fontWeight: FontWeight.w800, color: _city == c ? Colors.white : _ink),
                  onSelected: (_) {
                    setState(() => _city = c);
                    _load();
                  },
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(tr('pickup'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 8),
        if (_wErr != null)
          Text(_wErr!, style: const TextStyle(color: _muted))
        else if (w == null)
          const LinearProgressIndicator()
        else
          Row(children: [
            for (final d in w)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: d.rainPct >= 50 ? const Color(0xFFE3EEFA) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _line),
                  ),
                  child: Column(children: [
                    Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.date.weekday - 1],
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(d.rainPct >= 50 ? '🌧️' : '☀️', style: const TextStyle(fontSize: 28)),
                    Text('${d.rainPct}%', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text('${d.tempMaxC.round()}°', style: const TextStyle(color: _muted)),
                  ]),
                ),
              ),
          ]),
        if (w != null && w.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(w.any((d) => d.rainPct >= 50) ? tr('rain_day') : tr('good_day'),
              style: const TextStyle(color: _moss, fontWeight: FontWeight.w800)),
        ],
        const SizedBox(height: 22),
        Text(tr('drop'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 8),
        if (_pErr != null)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_pErr!, style: const TextStyle(color: _muted)),
            TextButton(onPressed: _load, child: Text(tr('retry'))),
          ])
        else if (_points == null)
          const LinearProgressIndicator()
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
              child: Row(children: [
                const Text('♻️', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (p.accepts.isNotEmpty)
                      Text(p.accepts.take(5).join(' · '),
                          style: const TextStyle(color: _muted, fontSize: 12.5)),
                  ]),
                ),
                Text('${p.distanceKm.toStringAsFixed(1)} km',
                    style: const TextStyle(fontWeight: FontWeight.w800, color: _moss)),
              ]),
            ),
        const SizedBox(height: 6),
        const Text('Data: OpenStreetMap contributors (Overpass) · Open-Meteo',
            style: TextStyle(color: _muted, fontSize: 11.5)),
      ],
    );
  }
}

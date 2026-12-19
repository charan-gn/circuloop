import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Barter: swap kg of one material for another. Offer/accept are signed messages.
class BarterScreen extends StatefulWidget {
  const BarterScreen({super.key});

  @override
  State<BarterScreen> createState() => _BarterScreenState();
}

class _BarterScreenState extends State<BarterScreen> {
  static const _materials = ['PET', 'Cardboard', 'Metal', 'E-waste', 'Cooking oil'];
  int _give = 0;
  int _want = 1;
  double _giveKg = 1000;
  double _wantKg = 650;
  int _turns = 0;

  void _swap() {
    setState(() {
      final c = _give;
      _give = _want;
      _want = c;
      final k = _giveKg;
      _giveKg = _wantKg;
      _wantKg = k;
      _turns++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          children: [
            const TopBar('Barter'),
            const SizedBox(height: 18),
            Reveal(
              index: 0,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Column(
                    children: [
                      _side(
                        title: 'You give',
                        material: _give,
                        kg: _giveKg,
                        dark: true,
                        onMaterial: (i) => setState(() => _give = i),
                        onKg: (v) => setState(() => _giveKg = v),
                      ),
                      const SizedBox(height: 14),
                      _side(
                        title: 'You want',
                        material: _want,
                        kg: _wantKg,
                        dark: false,
                        onMaterial: (i) => setState(() => _want = i),
                        onKg: (v) => setState(() => _wantKg = v),
                      ),
                    ],
                  ),
                  Tap(
                    onTap: _swap,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: C.lime,
                        shape: BoxShape.circle,
                        border: Border.all(color: C.cream, width: 5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 6)),
                        ],
                      ),
                      child: AnimatedRotation(
                        turns: _turns / 2,
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutBack,
                        child: const Icon(Icons.swap_vert_rounded, color: C.forest, size: 26),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              index: 1,
              child: Panel(
                child: Row(
                  children: [
                    const Icon(Icons.balance_rounded, color: C.moss),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          '1 ${_materials[_give]} ≈ ${(_wantKg / _giveKg).toStringAsFixed(2)} ${_materials[_want]}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    const Pill('Offer', tone: Tone.info),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Reveal(
              index: 2,
              child: PrimaryButton(
                'Sign & send offer',
                icon: Icons.draw_rounded,
                onTap: () => toast(context, 'BARTER_OFFER signed · queued for relay'),
              ),
            ),
            const SizedBox(height: 28),
            const Reveal(index: 3, child: SectionTitle('Open offers')),
            const SizedBox(height: 12),
            Reveal(
              index: 3,
              child: Panel(
                child: Row(
                  children: [
                    const EmojiBox('🌽', size: 46),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cardboard 1,500 kg → PET 420 kg',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                          SizedBox(height: 2),
                          Text('Venkat Scrap Co · Kukatpally',
                              style: TextStyle(color: C.muted, fontSize: 12.5)),
                        ],
                      ),
                    ),
                    Tap(
                      onTap: () => toast(context, 'BARTER_ACCEPT signed · queued'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: C.forest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text('Accept',
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _side({
    required String title,
    required int material,
    required double kg,
    required bool dark,
    required ValueChanged<int> onMaterial,
    required ValueChanged<double> onKg,
  }) {
    final fg = dark ? Colors.white : C.ink;
    final soft = dark ? Colors.white.withValues(alpha: .6) : C.muted;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? C.forest : Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: dark ? null : Border.all(color: C.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(color: soft, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(num0(kg.round()),
                  style: TextStyle(
                      color: fg, fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.2)),
              const SizedBox(width: 6),
              Text('kg', style: TextStyle(color: dark ? C.lime : C.moss, fontWeight: FontWeight.w800)),
            ],
          ),
          Slider(value: kg, min: 100, max: 5000, onChanged: onKg),
          const SizedBox(height: 4),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _materials.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final sel = i == material;
                return Tap(
                  onTap: () => onMaterial(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: sel
                          ? (dark ? C.lime : C.forest)
                          : (dark ? Colors.white.withValues(alpha: .1) : C.cream),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('${kMaterialEmoji[_materials[i]]}  ${_materials[i]}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: sel
                                ? (dark ? C.forest : Colors.white)
                                : (dark ? Colors.white : C.ink))),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

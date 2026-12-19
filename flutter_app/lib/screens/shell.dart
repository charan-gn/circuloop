import 'package:flutter/material.dart';

import '../l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'market.dart';
import 'relay.dart';
import 'scan.dart';
import 'settings.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;

  static const _pages = <Widget>[
    HomeScreen(),
    MarketScreen(),
    RelayScreen(),
    SettingsScreen(),
  ];

  static const _icons = [
    Icons.home_rounded,
    Icons.storefront_rounded,
    Icons.hub_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final page = AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOut,
      child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
    );
    if (wide) {
      final labels = [tr('nav_home'), tr('nav_market'), tr('nav_relay'), tr('nav_profile')];
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 232,
              color: C.forest,
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 12, bottom: 28),
                    child: Text('♻️ CircuLoop',
                        style: TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  ),
                  for (var i = 0; i < 4; i++)
                    Tap(
                      onTap: () => setState(() => _i = i),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: _i == i ? Colors.white.withValues(alpha: .1) : null,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(_icons[i], size: 22, color: _i == i ? C.lime : Colors.white60),
                            const SizedBox(width: 12),
                            Text(labels[i],
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _i == i ? C.lime : Colors.white60)),
                          ],
                        ),
                      ),
                    ),
                  const Spacer(),
                  PrimaryButton('Scan & verify',
                      lime: true,
                      icon: Icons.qr_code_scanner_rounded,
                      onTap: () => pushScreen(context, const ScanScreen())),
                ],
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: page,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: page),
          Positioned(
            left: 16,
            right: 16,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _NavBar(
                  index: _i,
                  onChanged: (i) => setState(() => _i = i),
                  onScan: () => pushScreen(context, const ScanScreen()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onScan;
  const _NavBar({required this.index, required this.onChanged, required this.onScan});

  Widget _item(int i, IconData icon, String label) {
    final sel = index == i;
    final color = sel ? C.lime : Colors.white.withValues(alpha: .5);
    return Expanded(
      child: Tap(
        onTap: () => onChanged(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: sel ? 1.12 : 1,
              duration: const Duration(milliseconds: 220),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: C.forest,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(color: Color(0x660C3B2E), blurRadius: 30, offset: Offset(0, 14)),
        ],
      ),
      child: Row(
        children: [
          _item(0, Icons.home_rounded, tr('nav_home')),
          _item(1, Icons.storefront_rounded, tr('nav_market')),
          Expanded(
            child: Center(
              child: Tap(
                onTap: onScan,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.lime,
                    boxShadow: [
                      BoxShadow(color: Color(0x55C8F169), blurRadius: 20, spreadRadius: 1),
                    ],
                  ),
                  child: const Icon(Icons.qr_code_scanner_rounded,
                      color: C.forest, size: 26),
                ),
              ),
            ),
          ),
          _item(2, Icons.hub_rounded, tr('nav_relay')),
          _item(3, Icons.person_rounded, tr('nav_profile')),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
            ),
          ),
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
          _item(0, Icons.home_rounded, 'Home'),
          _item(1, Icons.storefront_rounded, 'Market'),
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
          _item(2, Icons.hub_rounded, 'Relay'),
          _item(3, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }
}

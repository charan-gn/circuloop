import 'package:flutter/material.dart';

import '../l10n.dart';
import '../language.dart';
import '../theme.dart';
import '../widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoDetect = true;
  bool _bg = true;
  bool _coarse = true;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          Reveal(
            index: 0,
            child: Text(tr('profile'),
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.8)),
          ),
          const SizedBox(height: 16),
          Reveal(
            index: 1,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [C.forest2, Color(0xFF0A2F24)],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: C.lime, shape: BoxShape.circle),
                    child: const Text('C',
                        style: TextStyle(
                            color: C.forest, fontWeight: FontWeight.w800, fontSize: 26)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Charan',
                            style: TextStyle(
                                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('actor 8a41c7e2d9b05f13',
                            style: mono(11.5, color: Colors.white.withValues(alpha: .6))),
                        const SizedBox(height: 8),
                        const Pill('Collector · P-256 key in Keystore',
                            tone: Tone.good, icon: Icons.key_rounded, solid: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            index: 2,
            child: _Group('Network', [
              _Row(Icons.dns_rounded, 'Ledger host', 'http://192.168.31.71:8000'),
              _Row(Icons.radar_rounded, 'Auto-detect ledger', 'USB, emulator, then LAN',
                  trailing: Switch(
                      value: _autoDetect, onChanged: (v) => setState(() => _autoDetect = v))),
              _Row(Icons.sms_rounded, 'SMS gateway', 'Not set'),
              _Row(Icons.settings_input_antenna_rounded, 'LoRa region', 'IN · 865–867 MHz'),
            ]),
          ),
          const SizedBox(height: 16),
          Reveal(
            index: 3,
            child: _Group('Device', [
              _Row(Icons.battery_charging_full_rounded, 'Keep relay alive', 'Foreground service',
                  trailing:
                      Switch(value: _bg, onChanged: (v) => setState(() => _bg = v))),
              _Row(Icons.privacy_tip_rounded, 'Coarse routes for buyers', 'DPDP-friendly',
                  trailing: Switch(
                      value: _coarse, onChanged: (v) => setState(() => _coarse = v))),
              _Row(Icons.language_rounded, tr('language'), (appLang.value ?? Lang.en).native,
                  onTap: () => pushScreen(context, const LanguageScreen())),
            ]),
          ),
          const SizedBox(height: 16),
          const Reveal(
            index: 4,
            child: _Group('About', [
              _Row(Icons.info_outline_rounded, 'CircuLoop', 'v0.1 · wire contract v3'),
              _Row(Icons.verified_rounded, 'Ledger key', 'Pinned · 04c2…9fe1'),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<_Row> rows;
  const _Group(this.title, this.rows);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 10),
          child: Text(title.toUpperCase(),
              style: const TextStyle(
                  color: C.muted, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 66, endIndent: 16, color: C.line),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Row(this.icon, this.title, this.sub, {this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: C.cream,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 20, color: C.forest2),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                const SizedBox(height: 1),
                Text(sub, style: const TextStyle(color: C.muted, fontSize: 12.5)),
              ],
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right_rounded, color: C.muted),
        ],
      ),
    );
    return onTap == null ? row : Tap(onTap: onTap!, child: row);
  }
}

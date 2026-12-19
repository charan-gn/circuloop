import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Transport box mode: GPS logging + tamper sensors.
class BoxScreen extends StatefulWidget {
  const BoxScreen({super.key});

  @override
  State<BoxScreen> createState() => _BoxScreenState();
}

class _BoxScreenState extends State<BoxScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
        ..repeat();

  bool _on = true;
  int _alerts = 0;
  final Map<String, bool> _sensors = {
    'Movement': true,
    'Light': true,
    'Proximity': false,
    'Geofence 200 m': true,
  };

  static const _sensorIcons = <String, IconData>{
    'Movement': Icons.vibration_rounded,
    'Light': Icons.light_mode_rounded,
    'Proximity': Icons.sensors_rounded,
    'Geofence 200 m': Icons.location_searching_rounded,
  };

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = kBatches.first;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          children: [
            const TopBar('Transport box'),
            const SizedBox(height: 18),
            Reveal(
              index: 0,
              child: Panel(
                child: Row(
                  children: [
                    EmojiBox(b.emoji, size: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Bound batch',
                              style: TextStyle(
                                  color: C.muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
                          Text('${b.crop} · ${num0(b.kg)} kg',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                        ],
                      ),
                    ),
                    const Pill('Bound', tone: Tone.good, icon: Icons.link_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Reveal(index: 1, child: _logger()),
            const SizedBox(height: 18),
            Reveal(
              index: 2,
              child: Panel(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) => CustomPaint(
                        painter: RoutePainter(
                          t: _on ? _c.value : 1,
                          progress: .62,
                          line: _alerts > 0 ? C.danger : C.moss,
                          grid: C.line.withValues(alpha: .7),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Reveal(
              index: 3,
              child: Row(
                children: [
                  Expanded(child: _stat('90', 'Fixes signed')),
                  const SizedBox(width: 10),
                  Expanded(child: _stat('12.4 km', 'Distance')),
                  const SizedBox(width: 10),
                  Expanded(child: _stat(_alerts == 0 ? 'Clear' : '$_alerts', 'Tamper',
                      tone: _alerts == 0 ? Tone.good : Tone.bad)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Reveal(index: 4, child: SectionTitle('Tamper sensors')),
            const SizedBox(height: 12),
            Reveal(
              index: 4,
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final e in _sensors.entries)
                    Tap(
                      onTap: () => setState(() => _sensors[e.key] = !e.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: e.value ? C.forest : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: e.value ? C.forest : C.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_sensorIcons[e.key],
                                size: 18, color: e.value ? C.lime : C.muted),
                            const SizedBox(width: 8),
                            Text(e.key,
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                    color: e.value ? Colors.white : C.ink)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Reveal(
              index: 5,
              child: PrimaryButton(
                'Simulate tamper (demo)',
                icon: Icons.warning_amber_rounded,
                outline: true,
                onTap: () {
                  HapticFeedback.heavyImpact();
                  setState(() => _alerts++);
                  toast(context, 'TAMPER_ALERT signed · queued',
                      icon: Icons.warning_amber_rounded);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _logger() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [C.forest2, Color(0xFF0A2F24)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x550C3B2E), blurRadius: 30, offset: Offset(0, 16)),
        ],
      ),
      child: Row(
        children: [
          Tap(
            onTap: () {
              HapticFeedback.mediumImpact();
              setState(() => _on = !_on);
            },
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final glow = _on ? _c.value : 0.0;
                return Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _on ? C.lime : Colors.white.withValues(alpha: .12),
                    boxShadow: [
                      BoxShadow(
                        color: C.lime.withValues(alpha: .45 * (1 - glow)),
                        blurRadius: 10 + 30 * glow,
                        spreadRadius: 2 + 10 * glow,
                      ),
                    ],
                  ),
                  child: Icon(
                    _on ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
                    size: 40,
                    color: _on ? C.forest : Colors.white70,
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_on ? 'Logging GPS' : 'Paused',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.4)),
                const SizedBox(height: 4),
                Text(
                    _on
                        ? 'Fix every 20 m or 60 s.\nRuns with the screen off.'
                        : 'Tap the button to start a signed trace.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: .62),
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label, {Tone tone = Tone.neutral}) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: tone == Tone.neutral ? C.ink : tone.color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

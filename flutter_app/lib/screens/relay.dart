import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class RelayScreen extends StatefulWidget {
  const RelayScreen({super.key});

  @override
  State<RelayScreen> createState() => _RelayScreenState();
}

class _RelayScreenState extends State<RelayScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  bool _wifi = true;
  bool _ble = true;
  bool _sms = false;
  bool _lora = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          const Reveal(
            index: 0,
            child: Row(
              children: [
                Expanded(
                  child: Text('Relay',
                      style: TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -.8)),
                ),
                Pill('Gateway online', tone: Tone.good, icon: Icons.cloud_done_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Reveal(
            index: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Container(
                height: 310,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: .9,
                    colors: [C.forest2, Color(0xFF082A20)],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _c,
                        builder: (context, _) =>
                            CustomPaint(painter: _RadarPainter(_c.value, _wifi, _ble, _lora)),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      top: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Mesh',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: .6),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5)),
                          const Text('3 peers in range',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18)),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text('ttl 5 · dedupe 24 h',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 11.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Reveal(index: 2, child: SectionTitle('Radios')),
          const SizedBox(height: 12),
          Reveal(
            index: 2,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _RadioTile(
                        icon: Icons.wifi_rounded,
                        name: 'Wi-Fi',
                        detail: _wifi ? '2 peers · NSD' : 'Off',
                        on: _wifi,
                        onChanged: (v) => setState(() => _wifi = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RadioTile(
                        icon: Icons.bluetooth_rounded,
                        name: 'Bluetooth',
                        detail: _ble ? '1 peer · GATT' : 'Off',
                        on: _ble,
                        onChanged: (v) => setState(() => _ble = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _RadioTile(
                        icon: Icons.sms_rounded,
                        name: 'SMS',
                        detail: _sms ? 'Gateway set' : 'Standby',
                        on: _sms,
                        onChanged: (v) => setState(() => _sms = v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RadioTile(
                        icon: Icons.settings_input_antenna_rounded,
                        name: 'LoRa',
                        detail: _lora ? '865 MHz · IN' : 'No board',
                        on: _lora,
                        onChanged: (v) => setState(() => _lora = v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            index: 3,
            child: SectionTitle('Outbox', action: '2 waiting', onAction: () {}),
          ),
          const SizedBox(height: 12),
          Reveal(
            index: 3,
            child: Panel(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < kOutbox.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16, color: C.line),
                    _OutboxRow(kOutbox[i]),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Reveal(
            index: 4,
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dns_rounded, color: C.moss, size: 20),
                      SizedBox(width: 10),
                      Text('Ledger gateway',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      Spacer(),
                      Pill('v3 · key pinned', tone: Tone.good, icon: Icons.lock_rounded),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('http://192.168.31.71:8000', style: mono(13, color: C.ink)),
                  const SizedBox(height: 14),
                  PrimaryButton('Auto-detect ledger',
                      icon: Icons.radar_rounded,
                      outline: true,
                      onTap: () => toast(context, 'Ledger found · /health v3 OK')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final IconData icon;
  final String name;
  final String detail;
  final bool on;
  final ValueChanged<bool> onChanged;
  const _RadioTile({
    required this.icon,
    required this.name,
    required this.detail,
    required this.on,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: on ? C.forest : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: on ? C.forest : C.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: on ? Colors.white.withValues(alpha: .12) : C.cream,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 20, color: on ? C.lime : C.muted),
              ),
              const Spacer(),
              Transform.scale(
                scale: .82,
                child: Switch(value: on, onChanged: onChanged),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(name,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.5,
                  color: on ? Colors.white : C.ink)),
          const SizedBox(height: 1),
          Text(detail,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: on ? Colors.white.withValues(alpha: .62) : C.muted)),
        ],
      ),
    );
  }
}

class _OutboxRow extends StatelessWidget {
  final OutboxMsg m;
  const _OutboxRow(this.m);

  @override
  Widget build(BuildContext context) {
    final tone = m.sent ? Tone.good : Tone.warn;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tone.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(m.sent ? Icons.done_all_rounded : Icons.hourglass_top_rounded,
                size: 19, color: tone.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.type,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 2),
                Text('${m.id} · ${m.bytes} B', style: mono(11.5)),
              ],
            ),
          ),
          Pill(m.sent ? 'Receipt' : 'Queued', tone: tone),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double t;
  final bool wifi;
  final bool ble;
  final bool lora;
  _RadarPainter(this.t, this.wifi, this.ble, this.lora);

  @override
  void paint(Canvas canvas, Size s) {
    final center = Offset(s.width / 2, s.height / 2 + 14);
    final maxR = math.min(s.width, s.height) / 2 - 6;

    for (final f in [.34, .67, 1.0]) {
      canvas.drawCircle(
        center,
        maxR * f,
        Paint()
          ..color = Colors.white.withValues(alpha: .07)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    for (var i = 0; i < 3; i++) {
      final ph = (t + i / 3) % 1.0;
      canvas.drawCircle(
        center,
        maxR * ph,
        Paint()
          ..color = C.lime.withValues(alpha: .38 * (1 - ph))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    final nodes = <_Node>[
      _Node('Gateway', -.95, .82, C.lime, true, 0.0, true),
      _Node('phone-1a37', .55, .56, Colors.white, wifi, .33, false),
      _Node('phone-b2c4', 2.15, .70, Colors.white, ble, .66, false),
      _Node('LoRa-865', 3.75, .88, C.amber, lora, .15, false),
    ];

    for (final n in nodes) {
      final pos = center + Offset(math.cos(n.angle), math.sin(n.angle)) * (maxR * n.dist);
      final col = n.online ? n.color : Colors.white.withValues(alpha: .25);
      canvas.drawLine(
        center,
        pos,
        Paint()
          ..color = col.withValues(alpha: n.online ? .32 : .12)
          ..strokeWidth = 1.5,
      );
      if (n.online) {
        final p = ((t * 2) + n.phase) % 1.0;
        final dot = Offset.lerp(pos, center, p)!;
        canvas.drawCircle(dot, 3.2, Paint()..color = C.lime);
      }
      canvas.drawCircle(pos, n.gateway ? 11 : 8, Paint()..color = col.withValues(alpha: .2));
      canvas.drawCircle(pos, n.gateway ? 6.5 : 4.5, Paint()..color = col);
      _label(canvas, n.label, pos, col);
    }

    canvas.drawCircle(center, 30, Paint()..color = C.lime.withValues(alpha: .16));
    canvas.drawCircle(center, 19, Paint()..color = C.lime);
    final tp = TextPainter(
      text: const TextSpan(
          text: 'You',
          style: TextStyle(color: C.forest, fontWeight: FontWeight.w800, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _label(Canvas canvas, String text, Offset pos, Color col) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(color: col, fontSize: 10.5, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos + Offset(-tp.width / 2, 12));
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.t != t || old.wifi != wifi || old.ble != ble || old.lora != lora;
}

class _Node {
  final String label;
  final double angle;
  final double dist;
  final Color color;
  final bool online;
  final double phase;
  final bool gateway;
  _Node(this.label, this.angle, this.dist, this.color, this.online, this.phase, this.gateway);
}

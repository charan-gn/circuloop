import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'batch_detail.dart';

/// Buyer flow: scan a batch QR, then see local verification results.
/// The camera feed is a stand-in; wire a scanner package (e.g. mobile_scanner) later.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
        ..repeat(reverse: true);
  Timer? _timer;
  bool _found = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() => _found = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const frame = 250.0;
    final b = kBatches.first;
    return Scaffold(
      backgroundColor: const Color(0xFF06130E),
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -.25),
                  radius: 1.1,
                  colors: [Color(0xFF16382C), Color(0xFF06130E)],
                ),
              ),
              child: CustomPaint(painter: _GridPainter()),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: TopBar('Scan batch',
                      dark: true,
                      trailing: RoundIconButton(Icons.flash_on_rounded,
                          dark: true, onTap: () => toast(context, 'Torch toggled'))),
                ),
                Expanded(
                  child: Center(
                    child: AnimatedScale(
                      scale: _found ? .86 : 1,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      child: SizedBox(
                        width: frame,
                        height: frame,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(34),
                                child: QrImageView(
                                  data: 'circuloop://lot/${b.id}',
                                  backgroundColor: Colors.transparent,
                                  eyeStyle: QrEyeStyle(
                                    eyeShape: QrEyeShape.square,
                                    color: Colors.white.withValues(alpha: .28),
                                  ),
                                  dataModuleStyle: QrDataModuleStyle(
                                    dataModuleShape: QrDataModuleShape.square,
                                    color: Colors.white.withValues(alpha: .28),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: AnimatedOpacity(
                                opacity: _found ? 0 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: AnimatedBuilder(
                                  animation: _c,
                                  builder: (context, _) => Align(
                                    alignment: Alignment(0, -1 + 2 * _c.value),
                                    child: Container(
                                      height: 3,
                                      margin: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        gradient: const LinearGradient(colors: [
                                          Color(0x00C8F169),
                                          C.lime,
                                          Color(0x00C8F169),
                                        ]),
                                        boxShadow: const [
                                          BoxShadow(color: Color(0x88C8F169), blurRadius: 14),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _CornerPainter(_found ? C.lime : Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  switchInCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, .25), end: Offset.zero)
                        .animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: _found
                      ? _Result(key: const ValueKey('res'), batch: b)
                      : const _Hint(key: ValueKey('hint')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Align the batch QR in the frame',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Works offline — verified on this phone',
              style: TextStyle(color: Colors.white.withValues(alpha: .55), fontSize: 13.5)),
          const SizedBox(height: 22),
          PrimaryButton('Enter batch ID',
              icon: Icons.keyboard_rounded,
              lime: true,
              onTap: () => toast(context, 'Paste a 24-hex batch id')),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  final Batch batch;
  const _Result({super.key, required this.batch});

  @override
  Widget build(BuildContext context) {
    const checks = <(String, String)>[
      ('Signatures valid', 'ECDSA P-256 · 6 messages'),
      ('Ledger receipt', 'seq #10432 · checkpoint matches'),
      ('Route intact', '14 fixes · no heartbeat gaps'),
      ('No tamper alerts', 'Sensors clear for the whole trip'),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              EmojiBox(batch.emoji, size: 50),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${batch.crop} · ${num0(batch.kg)} kg',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                    const SizedBox(height: 2),
                    Text(batch.shortId, style: mono(12)),
                  ],
                ),
              ),
              const Pill('Verified', tone: Tone.good, solid: true, icon: Icons.verified_rounded),
            ],
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < checks.length; i++)
            Reveal(
              index: i,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(color: C.lime, shape: BoxShape.circle),
                      child: const Icon(Icons.check_rounded, size: 16, color: C.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(checks[i].$1,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                    ),
                    Flexible(
                      child: Text(checks[i].$2,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          style: const TextStyle(color: C.muted, fontSize: 11.5)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          PrimaryButton('View full history',
              icon: Icons.arrow_forward_rounded,
              onTap: () => pushScreen(context, BatchDetailScreen(batch: batch))),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: .035)
      ..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (double y = 0; y < s.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _CornerPainter extends CustomPainter {
  final Color color;
  _CornerPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    const len = 38.0;
    const r = 24.0;
    final w = s.width;
    final h = s.height;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, h - len);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _CornerPainter old) => old.color != color;
}

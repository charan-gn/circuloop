import 'package:flutter/material.dart';

import '../data.dart';
import '../sheets.dart';
import '../theme.dart';
import '../widgets.dart';
import 'barter.dart';
import 'batch_detail.dart';
import 'box.dart';
import 'scan.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 140),
        children: [
          const Reveal(index: 0, child: _Header()),
          const SizedBox(height: 20),
          const Reveal(index: 1, child: _Hero()),
          const SizedBox(height: 24),
          Reveal(index: 2, child: _Actions()),
          const SizedBox(height: 30),
          const Reveal(index: 3, child: SectionTitle('My batches', action: 'See all')),
          const SizedBox(height: 14),
          Reveal(
            index: 3,
            child: SizedBox(
              height: 178,
              child: ListView.separated(
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: kBatches.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) => _BatchCard(kBatches[i]),
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Reveal(index: 4, child: SectionTitle('Live activity', action: 'Ledger')),
          const SizedBox(height: 14),
          Reveal(
            index: 4,
            child: Panel(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (var i = 0; i < kActivity.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 72, endIndent: 16, color: C.line),
                    _ActivityRow(kActivity[i]),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _greet() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [C.moss, C.forest]),
          ),
          child: const Text('C',
              style: TextStyle(color: C.lime, fontWeight: FontWeight.w800, fontSize: 19)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greet(),
                  style: const TextStyle(color: C.muted, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 1),
              const Row(
                children: [
                  Text('Charan',
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.4)),
                  SizedBox(width: 10),
                  _MeshPill(),
                ],
              ),
            ],
          ),
        ),
        const RoundIconButton(Icons.notifications_none_rounded, badge: true),
      ],
    );
  }
}

class _MeshPill extends StatelessWidget {
  const _MeshPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
      decoration: BoxDecoration(
        color: C.moss.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PulseDot(color: C.moss, size: 7),
          SizedBox(width: 2),
          Text('3 peers',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: C.moss)),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  const _Ring(this.size);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: .06), width: 26),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final soft = Colors.white.withValues(alpha: .62);
    return Container(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            const Positioned(right: -50, top: -50, child: _Ring(180)),
            const Positioned(left: -40, bottom: -70, child: _Ring(150)),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Token balance',
                          style: TextStyle(color: soft, fontWeight: FontWeight.w600, fontSize: 13.5)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: C.lime,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.trending_up_rounded, size: 14, color: C.forest),
                            SizedBox(width: 4),
                            Text('4.2% · 7d',
                                style: TextStyle(
                                    fontSize: 11.5, fontWeight: FontWeight.w800, color: C.forest)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('12,480',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 46,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.5,
                              height: 1.1)),
                      SizedBox(width: 8),
                      Text('kg',
                          style: TextStyle(
                              color: C.lime, fontSize: 18, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text('Wheat median ₹25.00/kg · signed v14',
                      style: TextStyle(color: soft, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 74,
                    width: double.infinity,
                    child: CustomPaint(painter: SparklinePainter(kPrices[0].series, C.lime)),
                  ),
                  const SizedBox(height: 16),
                  Container(height: 1, color: Colors.white.withValues(alpha: .1)),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Expanded(child: _Stat('7', 'Batches')),
                      Expanded(child: _Stat('3', 'Open orders')),
                      Expanded(child: _Stat('2', 'In outbox')),
                    ],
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

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: .6),
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, String label, Color tint, VoidCallback onTap) {
      return Expanded(
        child: Tap(
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: C.line),
                ),
                child: Center(
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, size: 21, color: tint),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(Icons.add_box_rounded, 'Register\nbatch', C.moss, () => showRegisterSheet(context)),
        tile(Icons.qr_code_scanner_rounded, 'Scan &\nverify', C.sky,
            () => pushScreen(context, const ScanScreen())),
        tile(Icons.local_shipping_rounded, 'Transport\nbox', C.amber,
            () => pushScreen(context, const BoxScreen())),
        tile(Icons.swap_horiz_rounded, 'Barter', C.forest2,
            () => pushScreen(context, const BarterScreen())),
      ],
    );
  }
}

class _BatchCard extends StatelessWidget {
  final Batch b;
  const _BatchCard(this.b);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236,
      child: Panel(
        onTap: () => pushScreen(context, BatchDetailScreen(batch: b)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'emoji-${b.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: EmojiBox(b.emoji, size: 46),
                  ),
                ),
                const Spacer(),
                Pill(b.status.label, tone: b.status.tone),
              ],
            ),
            const Spacer(),
            Text('${b.crop} · Grade ${b.grade}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text('${num0(b.kg)} kg · ${b.shortId}', style: mono(11.5)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: b.progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 7,
                  backgroundColor: C.cream,
                  valueColor: AlwaysStoppedAnimation(
                      b.status == BatchStatus.flagged ? C.danger : C.moss),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final Activity a;
  const _ActivityRow(this.a);

  IconData get _icon {
    switch (a.icon) {
      case 'order':
        return Icons.receipt_long_rounded;
      case 'gps':
        return Icons.gps_fixed_rounded;
      case 'tamper':
        return Icons.warning_amber_rounded;
      default:
        return Icons.paid_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: a.tone.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(_icon, size: 21, color: a.tone.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(a.sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: C.muted, fontSize: 12.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(a.time,
                  style: const TextStyle(
                      color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Pill(a.tag, tone: a.tone),
            ],
          ),
        ],
      ),
    );
  }
}

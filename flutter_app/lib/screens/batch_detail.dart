import 'package:flutter/material.dart';

import '../data.dart';
import '../sheets.dart';
import '../theme.dart';
import '../widgets.dart';

class BatchDetailScreen extends StatefulWidget {
  final Batch batch;
  const BatchDetailScreen({super.key, required this.batch});

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
        ..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.batch;
    final flagged = b.tamper > 0;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
          children: [
            TopBar('Batch',
                trailing: const RoundIconButton(Icons.more_horiz_rounded)),
            const SizedBox(height: 18),
            Reveal(index: 0, child: _header(b)),
            const SizedBox(height: 18),
            Reveal(
              index: 1,
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton('Show QR',
                        icon: Icons.qr_code_2_rounded, onTap: () => showQrSheet(context, b)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton('Bind box',
                        icon: Icons.link_rounded,
                        outline: true,
                        onTap: () => toast(context, 'BIND signed · queued for relay')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Reveal(index: 2, child: SectionTitle('Route')),
            const SizedBox(height: 12),
            Reveal(
              index: 2,
              child: Panel(
                padding: EdgeInsets.zero,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AnimatedBuilder(
                            animation: _pulse,
                            builder: (context, _) => CustomPaint(
                              painter: RoutePainter(
                                t: _pulse.value,
                                progress: b.progress.clamp(.05, 1.0),
                                line: flagged ? C.danger : C.moss,
                                grid: C.line.withValues(alpha: .7),
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 14,
                          top: 14,
                          child: Pill('90 signed fixes · on-phone only',
                              tone: Tone.neutral, icon: Icons.gps_fixed_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Reveal(index: 3, child: _tamper(b)),
            const SizedBox(height: 24),
            const Reveal(index: 4, child: SectionTitle('Chain of custody')),
            const SizedBox(height: 12),
            Reveal(index: 4, child: _timeline(b)),
          ],
        ),
      ),
    );
  }

  Widget _header(Batch b) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Hero(
                tag: 'emoji-${b.id}',
                child: Material(
                  type: MaterialType.transparency,
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(b.emoji, style: const TextStyle(fontSize: 32)),
                  ),
                ),
              ),
              const Spacer(),
              Pill(b.status.label, tone: b.status.tone, solid: true),
            ],
          ),
          const SizedBox(height: 18),
          Text('${b.crop} · Grade ${b.grade}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6)),
          const SizedBox(height: 4),
          Text(b.id, style: mono(11.5, color: Colors.white.withValues(alpha: .55))),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _kv('Quantity', '${num0(b.kg)} kg')),
              Expanded(child: _kv('Origin', b.region)),
              Expanded(child: _kv('Progress', '${(b.progress * 100).round()}%')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: .55),
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(v,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
        ],
      );

  Widget _tamper(Batch b) {
    final flagged = b.tamper > 0;
    final tone = flagged ? Tone.bad : Tone.good;
    return Panel(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tone.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(flagged ? Icons.gpp_maybe_rounded : Icons.verified_user_rounded,
                color: tone.color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(flagged ? '${b.tamper} tamper alerts' : 'Sealed · no tamper alerts',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                    flagged
                        ? 'Movement spike detected · review the route'
                        : 'Movement, light, proximity and 200 m geofence clear',
                    style: const TextStyle(color: C.muted, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timeline(Batch b) {
    final steps = <_Step>[
      _Step('Registered', 'BATCH_REGISTER · farmer key', '09:12', true),
      _Step('Box bound', 'BIND · transport box 3f2a', '09:48', b.progress > .1),
      _Step('In transit', 'GPS trace · 20 m or 60 s fixes', '10:05', b.progress > .3),
      _Step('Delivered', 'Buyer signs DELIVERED', '—', b.status == BatchStatus.delivered),
    ];
    return Panel(
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _TimelineRow(step: steps[i], last: i == steps.length - 1),
        ],
      ),
    );
  }
}

class _Step {
  final String title;
  final String sub;
  final String time;
  final bool done;
  const _Step(this.title, this.sub, this.time, this.done);
}

class _TimelineRow extends StatelessWidget {
  final _Step step;
  final bool last;
  const _TimelineRow({required this.step, required this.last});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: step.done ? C.lime : C.cream,
                    border: Border.all(color: step.done ? C.moss : C.line, width: 2),
                  ),
                  child: step.done
                      ? const Icon(Icons.check_rounded, size: 14, color: C.forest)
                      : null,
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: step.done ? C.moss : C.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(step.title,
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: step.done ? C.ink : C.muted)),
                        const SizedBox(height: 2),
                        Text(step.sub,
                            style: const TextStyle(color: C.muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  Text(step.time,
                      style: const TextStyle(
                          color: C.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

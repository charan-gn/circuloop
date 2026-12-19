import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme.dart';

TextStyle mono(double size, {Color? color, FontWeight weight = FontWeight.w500}) =>
    GoogleFonts.jetBrainsMono(
        fontSize: size, color: color ?? C.muted, fontWeight: weight);

// ───────────────────────── interaction primitives ─────────────────────────

/// Press-to-shrink wrapper with a light haptic tick.
class Tap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Tap({super.key, required this.child, this.onTap});

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap?.call();
      },
      child: AnimatedScale(
        scale: _down ? .965 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fade + rise entrance. Higher [index] lands slightly later.
class Reveal extends StatelessWidget {
  final int index;
  final Widget child;
  const Reveal({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 420 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, v, ch) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, (1 - v) * 22), child: ch),
      ),
      child: child,
    );
  }
}

class PulseDot extends StatefulWidget {
  final Color color;
  final double size;
  const PulseDot({super.key, required this.color, this.size = 9});

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 2.4,
      height: s * 2.4,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final v = _c.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: s * (1 + 1.3 * v),
                height: s * (1 + 1.3 * v),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: .35 * (1 - v)),
                ),
              ),
              Container(
                width: s,
                height: s,
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────────── surfaces & text ─────────────────────────────

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final double radius;
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.gradient,
    this.onTap,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Colors.white) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null ? Border.all(color: C.line) : null,
        boxShadow: const [
          BoxShadow(color: Color(0x0F0C3B2E), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: child,
    );
    return onTap == null ? box : Tap(onTap: onTap, child: box);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Tone tone;
  final IconData? icon;
  final bool solid;
  const Pill(this.text,
      {super.key, this.tone = Tone.neutral, this.icon, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final c = tone.color;
    final fg = solid ? Colors.white : c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: solid ? c : c.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg)),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.3)),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!,
                style: const TextStyle(
                    color: C.moss, fontWeight: FontWeight.w700, fontSize: 13.5)),
          ),
      ],
    );
  }
}

class EmojiBox extends StatelessWidget {
  final String emoji;
  final double size;
  const EmojiBox(this.emoji, {super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: C.cream,
        borderRadius: BorderRadius.circular(size * .34),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * .5)),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool badge;
  final bool dark;
  const RoundIconButton(this.icon,
      {super.key, this.onTap, this.badge = false, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dark ? Colors.white.withValues(alpha: .12) : Colors.white,
              border: dark ? null : Border.all(color: C.line),
            ),
            child: Icon(icon, size: 22, color: dark ? Colors.white : C.ink),
          ),
          if (badge)
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: C.danger,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: dark ? C.forest : Colors.white, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  final String title;
  final bool dark;
  final Widget? trailing;
  const TopBar(this.title, {super.key, this.dark = false, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(Icons.arrow_back_rounded,
            dark: dark, onTap: () => Navigator.of(context).maybePop()),
        Expanded(
          child: Center(
            child: Text(title,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: dark ? Colors.white : C.ink)),
          ),
        ),
        trailing ?? const SizedBox(width: 46, height: 46),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool lime;
  final bool outline;
  const PrimaryButton(this.label,
      {super.key, this.icon, required this.onTap, this.lime = false, this.outline = false});

  @override
  Widget build(BuildContext context) {
    final Color fg = outline ? C.forest : (lime ? C.forest : Colors.white);
    return Tap(
      onTap: onTap,
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outline ? Colors.transparent : (lime ? C.lime : C.forest),
          borderRadius: BorderRadius.circular(20),
          border: outline
              ? Border.all(color: C.forest.withValues(alpha: .2), width: 1.5)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 8),
            ],
            Text(label,
                style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 15.5)),
          ],
        ),
      ),
    );
  }
}

class Choice extends StatelessWidget {
  final String label;
  final String? emoji;
  final bool selected;
  final VoidCallback onTap;
  const Choice(this.label,
      {super.key, this.emoji, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? C.forest : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? C.forest : C.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[
              Text(emoji!),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: TextStyle(
                    color: selected ? Colors.white : C.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5)),
          ],
        ),
      ),
    );
  }
}

class Segmented extends StatelessWidget {
  final List<String> items;
  final int index;
  final ValueChanged<int> onChanged;
  const Segmented(
      {super.key, required this.items, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE7DA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / items.length;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              left: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  color: C.forest,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: i == index ? Colors.white : C.muted,
                            ),
                            child: Text(items[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

/// Placed → Accepted → Delivered style progress.
class Steps extends StatelessWidget {
  final List<String> labels;
  final int step;
  const Steps({super.key, required this.labels, required this.step});

  Widget _dot(int i) {
    final done = i < step;
    final current = i == step;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? C.lime : (current ? Colors.white : C.cream),
        border: Border.all(
            color: done ? C.moss : (current ? C.forest : C.line), width: 2),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 14, color: C.forest)
          : (current
              ? Center(
                  child: Container(
                      width: 8,
                      height: 8,
                      decoration:
                          const BoxDecoration(color: C.forest, shape: BoxShape.circle)))
              : null),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i <= step ? C.moss : C.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              _dot(i),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < labels.length; i++)
              Text(labels[i],
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: i <= step ? C.ink : C.muted)),
          ],
        ),
      ],
    );
  }
}

// ──────────────────────────────── painters ────────────────────────────────

class SparklinePainter extends CustomPainter {
  final List<double> v;
  final Color color;
  final bool fill;
  final bool dot;
  SparklinePainter(this.v, this.color, {this.fill = true, this.dot = true});

  @override
  void paint(Canvas canvas, Size s) {
    if (v.length < 2) return;
    final mn = v.reduce(math.min);
    final mx = v.reduce(math.max);
    final range = (mx - mn) == 0 ? 1.0 : (mx - mn);
    final pts = <Offset>[
      for (var i = 0; i < v.length; i++)
        Offset(
          s.width * i / (v.length - 1),
          s.height - ((v[i] - mn) / range) * (s.height * .78) - s.height * .11,
        ),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final cx = (a.dx + b.dx) / 2;
      path.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }
    if (fill) {
      final area = Path.from(path)
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: .34), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & s),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    if (dot) {
      canvas.drawCircle(pts.last, 8, Paint()..color = color.withValues(alpha: .25));
      canvas.drawCircle(pts.last, 4.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant SparklinePainter old) =>
      old.v != v || old.color != color || old.fill != fill;
}

/// Stylised route map: faint grid, travelled path in [line], pulsing position.
class RoutePainter extends CustomPainter {
  final double t; // 0..1 pulse phase
  final double progress; // 0..1 along route
  final Color line;
  final Color grid;
  RoutePainter({
    required this.t,
    required this.progress,
    required this.line,
    required this.grid,
  });

  static const _pts = <Offset>[
    Offset(.06, .78),
    Offset(.18, .62),
    Offset(.30, .70),
    Offset(.42, .44),
    Offset(.55, .52),
    Offset(.66, .28),
    Offset(.79, .36),
    Offset(.93, .14),
  ];

  @override
  void paint(Canvas canvas, Size s) {
    final g = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(Offset(s.width * i / 6, 0), Offset(s.width * i / 6, s.height), g);
    }
    for (var i = 1; i < 4; i++) {
      canvas.drawLine(Offset(0, s.height * i / 4), Offset(s.width, s.height * i / 4), g);
    }

    final p = [for (final o in _pts) Offset(o.dx * s.width, o.dy * s.height)];
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 1; i < p.length; i++) {
      final a = p[i - 1];
      final b = p[i];
      final cx = (a.dx + b.dx) / 2;
      path.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = line.withValues(alpha: .22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );

    final metric = path.computeMetrics().first;
    final at = metric.length * progress.clamp(0.0, 1.0);
    canvas.drawPath(
      metric.extractPath(0, at),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(p.first, 6, Paint()..color = line);
    canvas.drawCircle(p.first, 3, Paint()..color = Colors.white);
    canvas.drawCircle(p.last, 7, Paint()..color = line.withValues(alpha: .3));
    canvas.drawCircle(p.last, 3.5, Paint()..color = line);

    final tangent = metric.getTangentForOffset(at);
    if (tangent != null) {
      final pos = tangent.position;
      canvas.drawCircle(
          pos, 8 + 14 * t, Paint()..color = line.withValues(alpha: .28 * (1 - t)));
      canvas.drawCircle(pos, 9, Paint()..color = Colors.white);
      canvas.drawCircle(pos, 6, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(covariant RoutePainter old) =>
      old.t != t || old.progress != progress || old.line != line;
}

// ───────────────────────────────── helpers ─────────────────────────────────

Future<T?> pushScreen<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

void toast(BuildContext context, String msg,
    {IconData icon = Icons.check_circle_rounded}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 110),
        content: Row(
          children: [
            Icon(icon, color: C.lime, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
      ),
    );
}

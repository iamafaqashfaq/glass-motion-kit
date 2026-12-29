import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kinetic_physics.dart';

/// Draggable glass-like lens with deforming contours, spring recoil, and a
/// touch-driven ripple. Everything is painted with Dart paths and shaders.
class LiquidGlassOrb extends StatefulWidget {
  const LiquidGlassOrb(
      {super.key,
      this.size = 240,
      this.accent = const Color(0xff71dbfd),
      this.onTap,
      this.label = 'Drag or tap the glass orb',
      this.spring = MotionSpring.playful});
  final double size;
  final Color accent;
  final VoidCallback? onTap;
  final String label;
  final MotionSpring spring;
  @override
  State<LiquidGlassOrb> createState() => _LiquidGlassOrbState();
}

class _LiquidGlassOrbState extends State<LiquidGlassOrb>
    with TickerProviderStateMixin {
  late final x = AnimationController.unbounded(vsync: this);
  late final y = AnimationController.unbounded(vsync: this);
  late final pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 950), value: 1);
  bool reduced = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  void release([Velocity velocity = Velocity.zero]) {
    widget.spring.drive(x, 0,
        velocity: velocity.pixelsPerSecond.dx / widget.size, reduced: reduced);
    widget.spring.drive(y, 0,
        velocity: velocity.pixelsPerSecond.dy / widget.size, reduced: reduced);
  }

  void excite() {
    if (!reduced) pulse.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  void dispose() {
    x.dispose();
    y.dispose();
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
        button: true,
        label: widget.label,
        onTap: excite,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: excite,
          onPanStart: (_) {
            x.stop();
            y.stop();
          },
          onPanUpdate: (event) {
            x.value = MotionSpring.clamp(
                x.value + event.delta.dx / widget.size, -.24, .24);
            y.value = MotionSpring.clamp(
                y.value + event.delta.dy / widget.size, -.24, .24);
          },
          onPanEnd: (event) => release(event.velocity),
          onPanCancel: release,
          child: SizedBox.square(
            dimension: widget.size,
            child: AnimatedBuilder(
                animation: Listenable.merge([x, y, pulse]),
                builder: (context, _) => CustomPaint(
                    painter: _LiquidOrbPainter(
                        offset: Offset(x.value, y.value),
                        pulse: pulse.value,
                        accent: widget.accent))),
          ),
        ));
  }
}

class _LiquidOrbPainter extends CustomPainter {
  const _LiquidOrbPainter(
      {required this.offset, required this.pulse, required this.accent});
  final Offset offset;
  final double pulse;
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide;
    final base = size.center(Offset.zero);
    final center = base + offset * unit;
    final len = offset.distance;
    final direction = math.atan2(offset.dy, offset.dx);
    final b = unit * .255;
    final ripple = (1 - pulse).clamp(0.0, 1.0);
    final phase = pulse * math.pi * 5;
    final glowRect = Rect.fromCircle(center: center, radius: b * 1.95);
    canvas.drawCircle(
        center,
        b * 1.95,
        Paint()
          ..shader = RadialGradient(colors: [
            accent.withAlpha(120),
            accent.withAlpha(35),
            Colors.transparent
          ], stops: const [
            0,
            .47,
            1
          ]).createShader(glowRect));
    // Draw optical contours. The tail stretches opposite the drag vector.
    Path contour(double scale) {
      final path = Path();
      for (var i = 0; i <= 120; i++) {
        final t = i / 120 * math.pi * 2;
        final displacement = 1 +
            len * .75 * math.cos(t - direction - math.pi) +
            .085 * math.sin(t * 3 + phase) * ripple +
            .025 * math.cos(t * 5 - phase);
        final r = b * scale * displacement;
        final pt = center + Offset(math.cos(t) * r, math.sin(t) * r);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      return path..close();
    }

    if (pulse < 1) {
      for (var j = 0; j < 3; j++) {
        final r = b * (1 + pulse * (1.6 + j * .18));
        canvas.drawCircle(
            center,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = (1 - pulse) * 2 + 1
              ..color = accent.withAlpha(((1 - pulse) * 85 / (j + 1)).round()));
      }
    }
    final p = contour(1);
    final bounds = p.getBounds();
    canvas.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withAlpha(195),
                accent.withAlpha(135),
                const Color(0xff6352db).withAlpha(185),
                const Color(0xff10182d).withAlpha(220)
              ],
              stops: const [
                0,
                .22,
                .63,
                1
              ]).createShader(bounds));
    canvas.save();
    canvas.clipPath(p);
    final gl = Rect.fromCircle(
        center: center - Offset(b * .42, b * .53), radius: b * .95);
    canvas.drawOval(
        gl,
        Paint()
          ..shader = RadialGradient(colors: [
            Colors.white.withAlpha(215),
            accent.withAlpha(65),
            Colors.transparent
          ]).createShader(gl));
    final lower = Rect.fromCircle(
        center: center + Offset(b * .55, b * .53), radius: b * 1.07);
    canvas.drawOval(
        lower,
        Paint()
          ..shader = RadialGradient(colors: [
            const Color(0xff9875ff).withAlpha(180),
            Colors.transparent
          ]).createShader(lower));
    for (var i = 0; i < 6; i++) {
      final radius = b * (.72 + i * .055);
      final rect = Rect.fromCircle(
          center: center + Offset(-b * .1, b * .1), radius: radius);
      canvas.drawArc(
          rect,
          math.pi * 1.02 + i * .05,
          math.pi * .72,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = Colors.white.withAlpha(28 + i * 6));
    }
    final streak = Rect.fromCenter(
        center: center - Offset(b * .12, b * .57),
        width: b * .92,
        height: b * .19);
    canvas.drawOval(
        streak,
        Paint()
          ..shader = RadialGradient(
                  colors: [Colors.white.withAlpha(190), Colors.transparent])
              .createShader(streak));
    canvas.restore();
    canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                accent.withAlpha(45),
                Colors.white.withAlpha(110)
              ]).createShader(bounds));
    canvas.drawPath(
        contour(.91),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = Colors.white.withAlpha(48));
    for (var i = 0; i < 11; i++) {
      final a = i * math.pi * 2 / 11 + phase * .23;
      final dist = b * (1.29 + .10 * math.sin(i * 2 + phase));
      final pt = base + Offset(math.cos(a) * dist, math.sin(a) * dist);
      canvas.drawCircle(pt, i % 3 == 0 ? 1.7 : 1.0,
          Paint()..color = accent.withAlpha(60 + (i % 3) * 30));
    }
  }

  @override
  bool shouldRepaint(_LiquidOrbPainter old) =>
      offset != old.offset || pulse != old.pulse || accent != old.accent;
}

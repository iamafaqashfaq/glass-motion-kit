import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'glass_surface.dart';

/// A morphing progress fill, with a highlight that travels to its end.
class LiquidProgress extends StatelessWidget {
  const LiquidProgress(
      {super.key,
      required this.value,
      this.accent = const Color(0xff78e9d0),
      this.height = 22})
      : assert(value >= 0 && value <= 1);
  final double value, height;
  final Color accent;
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Progress',
      value: '${(value * 100).round()}%',
      child: TweenAnimationBuilder<double>(
          tween: Tween(end: value),
          duration: motionDuration(context, const Duration(milliseconds: 800)),
          curve: Curves.easeOutCubic,
          builder: (c, t, _) => SizedBox(
              height: height,
              child: CustomPaint(painter: _ProgressPainter(t, accent)))));
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter(this.t, this.accent);
  final double t;
  final Color accent;
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    final r = RRect.fromRectAndRadius(rect, Radius.circular(s.height / 2));
    c.drawRRect(r, Paint()..color = Colors.white.withAlpha(18));
    c.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white24);
    if (t <= 0) return;
    c.save();
    c.clipRRect(r);
    final end = s.width * t;
    final fill = Path()
      ..moveTo(0, 0)
      ..lineTo(math.max(0, end - s.height * .45), 0)
      ..quadraticBezierTo(
          end + s.height * .36, s.height * .15, end, s.height * .50)
      ..quadraticBezierTo(end + s.height * .22, s.height * .86,
          math.max(0, end - s.height * .38), s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
                  colors: [accent.withAlpha(70), accent, Colors.white])
              .createShader(Rect.fromLTWH(0, 0, math.max(1, end), s.height)));
    c.drawCircle(
        Offset(end - s.height * .28, s.height * .5),
        s.height * .7,
        Paint()
          ..color = accent.withAlpha(95)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    c.restore();
  }

  @override
  bool shouldRepaint(_ProgressPainter o) => t != o.t || accent != o.accent;
}

/// Orbital loading indicator. Stops ticking when inactive or reduced motion.
class OrbitLoader extends StatefulWidget {
  const OrbitLoader(
      {super.key,
      this.active = true,
      this.size = 72,
      this.accent = const Color(0xff92dfff)});
  final bool active;
  final double size;
  final Color accent;
  @override
  State<OrbitLoader> createState() => _OrbitLoaderState();
}

class _OrbitLoaderState extends State<OrbitLoader>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1700));
  void sync() {
    if (widget.active &&
        !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
      if (!motion.isAnimating) motion.repeat();
    } else {
      motion.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(OrbitLoader old) {
    super.didUpdateWidget(old);
    sync();
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
      label: widget.active ? 'Loading' : 'Idle',
      child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
              animation: motion,
              builder: (context, _) => CustomPaint(
                  painter: _OrbitPainter(
                      motion.value, widget.accent, widget.active)))));
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.t, this.accent, this.active);
  final double t;
  final Color accent;
  final bool active;
  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero);
    final r = s.width * .35;
    final a = t * math.pi * 2;
    c.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = accent.withAlpha(55));
    for (var j = 0; j < 3; j++) {
      final angle = a + j * 2 * math.pi / 3;
      final p = center +
          Offset(math.cos(angle), math.sin(angle)) *
              (r + (math.sin(a * 2 + j) * 5));
      c.drawCircle(
          p,
          s.width * .09,
          Paint()
            ..color = accent.withAlpha(90)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      c.drawCircle(
          p,
          s.width * .05,
          Paint()
            ..color = active
                ? Color.lerp(Colors.white, accent, j / 3)!
                : accent.withAlpha(70));
    }
    c.drawCircle(center, r * .18, Paint()..color = accent.withAlpha(70));
  }

  @override
  bool shouldRepaint(_OrbitPainter o) =>
      t != o.t || accent != o.accent || active != o.active;
}

/// Animated message with scale, slide and fade. Host controls [visible].
class MotionToast extends StatelessWidget {
  const MotionToast(
      {super.key,
      required this.visible,
      required this.message,
      this.icon = Icons.check_circle_outline,
      this.onDismiss,
      this.accent = const Color(0xff78e8bf)});
  final bool visible;
  final String message;
  final IconData icon;
  final VoidCallback? onDismiss;
  final Color accent;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
      duration: motionDuration(context, const Duration(milliseconds: 420)),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, a) => FadeTransition(
          opacity: a.drive(CurveTween(curve: Curves.easeOutCubic)),
          child: SlideTransition(
              position: Tween(begin: const Offset(0, .35), end: Offset.zero)
                  .animate(a),
              child: ScaleTransition(
                  scale: Tween(begin: .88, end: 1.0).animate(a),
                  child: child))),
      child: visible
          ? GlassSurface(
              key: ValueKey(message),
              radius: 19,
              blur: 18,
              tint: accent.withAlpha(38),
              borderColor: accent.withAlpha(145),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, color: accent),
                const SizedBox(width: 10),
                Flexible(
                    child: Text(message,
                        style: const TextStyle(fontWeight: FontWeight.w600))),
                if (onDismiss != null)
                  IconButton(
                      tooltip: 'Dismiss',
                      onPressed: onDismiss,
                      icon: const Icon(Icons.close_rounded, size: 18))
              ]))
          : const SizedBox.shrink(key: ValueKey('hidden')));
}

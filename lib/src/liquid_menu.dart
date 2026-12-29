import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kinetic_physics.dart';

class LiquidMenuItem {
  const LiquidMenuItem(
      {required this.icon, required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// A radial menu with spring orbit, staggered satellites and liquid bridges.
class LiquidRadialMenu extends StatefulWidget {
  const LiquidRadialMenu(
      {super.key,
      required this.items,
      this.size = 260,
      this.accent = const Color(0xff8bdfff),
      this.initiallyOpen = false})
      : assert(items.length >= 2 && items.length <= 6);
  final List<LiquidMenuItem> items;
  final double size;
  final Color accent;
  final bool initiallyOpen;
  @override
  State<LiquidRadialMenu> createState() => _LiquidRadialMenuState();
}

class _LiquidRadialMenuState extends State<LiquidRadialMenu>
    with SingleTickerProviderStateMixin {
  late bool open = widget.initiallyOpen;
  late final motion =
      AnimationController.unbounded(vsync: this, value: open ? 1 : 0);
  void toggle() {
    setState(() => open = !open);
    MotionSpring.playful.drive(motion, open ? 1 : 0,
        reduced: MediaQuery.maybeOf(context)?.disableAnimations ?? false);
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final size = widget.size;
            final p = motion.value;
            final alpha = p.clamp(0.0, 1.0);
            final c = Offset(size / 2, size / 2);
            final radius = size * .29;
            final points = List.generate(widget.items.length, (i) {
              final angle =
                  -math.pi / 2 + i * 2 * math.pi / widget.items.length;
              final t = MotionSpring.clamp(p * (1.12 - i * .028), 0, 1.17);
              return c + Offset(math.cos(angle), math.sin(angle)) * radius * t;
            });
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: CustomPaint(
                      painter: _LiquidMenuPainter(
                          points, c, alpha, widget.accent, size))),
              for (var i = 0; i < points.length; i++)
                Positioned(
                    left: points[i].dx - size * .11,
                    top: points[i].dy - size * .11,
                    width: size * .22,
                    height: size * .22,
                    child: IgnorePointer(
                        ignoring: !open || alpha < .7,
                        child: ExcludeSemantics(
                            excluding: !open,
                            child: Opacity(
                                opacity: alpha,
                                child: Transform.scale(
                                    scale: .45 + alpha * .55,
                                    child: Tooltip(
                                        message: widget.items[i].label,
                                        child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        size * .11),
                                                onTap: () {
                                                  widget.items[i].onPressed();
                                                  if (open) toggle();
                                                },
                                                child: Icon(
                                                    widget.items[i].icon,
                                                    color:
                                                        const Color(0xff102138),
                                                    size: size * .085))))))))),
              Positioned(
                  left: c.dx - size * .145,
                  top: c.dy - size * .145,
                  width: size * .29,
                  height: size * .29,
                  child: Semantics(
                      label: open ? 'Close radial menu' : 'Open radial menu',
                      button: true,
                      child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                              borderRadius: BorderRadius.circular(size * .145),
                              onTap: toggle,
                              child: Transform.rotate(
                                  angle: alpha * math.pi / 4,
                                  child: Icon(Icons.add_rounded,
                                      color: const Color(0xff102138),
                                      size: size * .14))))))
            ]);
          }));
}

class _LiquidMenuPainter extends CustomPainter {
  _LiquidMenuPainter(this.points, this.center, this.t, this.accent, this.size);
  final List<Offset> points;
  final Offset center;
  final double t;
  final Color accent;
  final double size;
  @override
  void paint(Canvas canvas, Size sz) {
    final r = size * .145, r2 = size * .095;
    final overall = Offset.zero & sz;
    final shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, accent, const Color(0xff8f89ee)],
        stops: const [0, .45, 1]).createShader(overall);
    final paint = Paint()..shader = shader;
    final glow = Paint()
      ..color = accent.withAlpha(60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13);
    var all = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    for (final p in points) {
      if (t < .02) continue;
      final d = (p - center).distance;
      final v = (p - center) / (d == 0 ? 1 : d);
      final n = Offset(-v.dy, v.dx);
      final satellite = r2 * (.65 + .35 * t);
      all = Path.combine(PathOperation.union, all,
          Path()..addOval(Rect.fromCircle(center: p, radius: satellite)));
      if (d < r + satellite + size * .028) {
        final neck = math.max(1.0, (r + satellite + size * .028 - d) * .24);
        final path = Path()
          ..moveTo(center.dx + n.dx * r * .7, center.dy + n.dy * r * .7)
          ..cubicTo(
              center.dx + v.dx * d * .46 + n.dx * neck,
              center.dy + v.dy * d * .46 + n.dy * neck,
              p.dx - v.dx * d * .35 + n.dx * neck,
              p.dy - v.dy * d * .35 + n.dy * neck,
              p.dx + n.dx * satellite * .75,
              p.dy + n.dy * satellite * .75)
          ..lineTo(p.dx - n.dx * satellite * .75, p.dy - n.dy * satellite * .75)
          ..cubicTo(
              p.dx - v.dx * d * .35 - n.dx * neck,
              p.dy - v.dy * d * .35 - n.dy * neck,
              center.dx + v.dx * d * .46 - n.dx * neck,
              center.dy + v.dy * d * .46 - n.dy * neck,
              center.dx - n.dx * r * .7,
              center.dy - n.dy * r * .7)
          ..close();
        all = Path.combine(PathOperation.union, all, path);
      }
    }
    canvas.drawPath(all, glow);
    canvas.drawPath(all, paint);
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: r - 2),
        3.6,
        1.7,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white70);
    if (t > .4) {
      for (final p in points) {
        canvas.drawArc(
            Rect.fromCircle(center: p, radius: r2 - 1),
            3.4,
            1.4,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = Colors.white70);
      }
    }
  }

  @override
  bool shouldRepaint(_LiquidMenuPainter o) =>
      t != o.t || points != o.points || accent != o.accent;
}

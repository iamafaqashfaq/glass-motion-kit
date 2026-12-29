import 'package:flutter/material.dart';
import 'kinetic_physics.dart';

/// A perspective-tilting glass card with a moving specular light and spring reset.
/// Drag/touch or hover; the child remains an ordinary Flutter widget tree.
class PrismCard extends StatefulWidget {
  const PrismCard(
      {super.key,
      required this.child,
      this.width = 300,
      this.height = 180,
      this.accent = const Color(0xff75ceff),
      this.radius = 28,
      this.spring = MotionSpring.playful});
  final Widget child;
  final double width, height, radius;
  final Color accent;
  final MotionSpring spring;
  @override
  State<PrismCard> createState() => _PrismCardState();
}

class _PrismCardState extends State<PrismCard> with TickerProviderStateMixin {
  late final x = AnimationController.unbounded(vsync: this);
  late final y = AnimationController.unbounded(vsync: this);
  bool reduced = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  void move(Offset p, Size size) {
    if (reduced) return;
    x.stop();
    y.stop();
    x.value = MotionSpring.clamp(p.dx / size.width * 2 - 1, -1, 1);
    y.value = MotionSpring.clamp(p.dy / size.height * 2 - 1, -1, 1);
  }

  void reset() {
    widget.spring.drive(x, 0, reduced: reduced);
    widget.spring.drive(y, 0, reduced: reduced);
  }

  @override
  void dispose() {
    x.dispose();
    y.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
      width: widget.width,
      height: widget.height,
      child: LayoutBuilder(builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        return MouseRegion(
            onHover: (e) => move(e.localPosition, size),
            onExit: (_) => reset(),
            child: Listener(
                onPointerDown: (e) => move(e.localPosition, size),
                onPointerMove: (e) => move(e.localPosition, size),
                onPointerUp: (_) => reset(),
                onPointerCancel: (_) => reset(),
                child: AnimatedBuilder(
                    animation: Listenable.merge([x, y]),
                    builder: (context, _) => Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .0017)
                          ..rotateX(-y.value * .23)
                          ..rotateY(x.value * .28),
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(widget.radius),
                                gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      widget.accent.withAlpha(115),
                                      const Color(0xff263262),
                                      const Color(0xff151e38)
                                    ]),
                                boxShadow: [
                                  BoxShadow(
                                      color: widget.accent.withAlpha(60),
                                      blurRadius: 35,
                                      offset: Offset(
                                          -x.value * 16, -y.value * 12 + 12))
                                ],
                                border: Border.all(
                                    color: Colors.white.withAlpha(90))),
                            child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(widget.radius),
                                child: Stack(fit: StackFit.expand, children: [
                                  Positioned.fill(
                                      child: CustomPaint(
                                          painter: _PrismPainter(x.value,
                                              y.value, widget.accent))),
                                  Transform.translate(
                                      offset: Offset(x.value * 6, y.value * 6),
                                      child: widget.child),
                                  Positioned.fill(
                                      child: IgnorePointer(
                                          child: CustomPaint(
                                              painter: _PrismSheen(
                                                  x.value, y.value))))
                                ])))))));
      }));
}

class _PrismPainter extends CustomPainter {
  _PrismPainter(this.x, this.y, this.accent);
  final double x, y;
  final Color accent;
  @override
  void paint(Canvas c, Size s) {
    final center =
        Offset(s.width * (.74 + x * .16), s.height * (.25 + y * .16));
    for (var i = 0; i < 8; i++) {
      final r = 24.0 + i * 15;
      final rect = Rect.fromCircle(center: center, radius: r);
      c.drawArc(
          rect,
          -1.9,
          4.5,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = accent.withAlpha(45 - i * 4));
    }
    final rect = Rect.fromLTWH(0, 0, s.width, s.height);
    for (var i = 0; i < 7; i++) {
      final path = Path()
        ..moveTo(-20.0, s.height * .8 - i * 22)
        ..cubicTo(s.width * .22, s.height * .05 - i * 10, s.width * .65,
            s.height * 1.2 - i * 32, s.width + 20, s.height * .12 - i * 12);
      c.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .9
            ..shader = LinearGradient(colors: [
              Colors.transparent,
              accent.withAlpha(75),
              Colors.transparent
            ]).createShader(rect));
    }
  }

  @override
  bool shouldRepaint(_PrismPainter o) =>
      x != o.x || y != o.y || accent != o.accent;
}

class _PrismSheen extends CustomPainter {
  _PrismSheen(this.x, this.y);
  final double x, y;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width * (.5 + x * .52), s.height * (.5 + y * .52));
    final rect = Rect.fromCircle(center: center, radius: s.width * .57);
    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = RadialGradient(colors: [
            Colors.white.withAlpha(85),
            Colors.white.withAlpha(15),
            Colors.transparent
          ]).createShader(rect));
  }

  @override
  bool shouldRepaint(_PrismSheen o) => x != o.x || y != o.y;
}

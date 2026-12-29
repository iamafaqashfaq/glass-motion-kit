import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'glass_surface.dart';

/// Shared circular reveal transition from a normalized origin.
class IrisPageRoute<T> extends PageRouteBuilder<T> {
  IrisPageRoute(
      {required WidgetBuilder builder,
      Alignment origin = Alignment.center,
      Duration duration = const Duration(milliseconds: 650),
      bool reducedMotion = false})
      : super(
            transitionDuration: reducedMotion ? Duration.zero : duration,
            reverseTransitionDuration: reducedMotion ? Duration.zero : duration,
            pageBuilder: (context, a, s) => builder(context),
            transitionsBuilder: (context, a, s, child) {
              final curved =
                  CurvedAnimation(parent: a, curve: Curves.easeInOutCubic);
              return AnimatedBuilder(
                  animation: curved,
                  builder: (context, _) => ClipPath(
                      clipper: _IrisClipper(curved.value, origin),
                      child: Transform.scale(
                          scale: .95 + .05 * curved.value, child: child)));
            });
}

class _IrisClipper extends CustomClipper<Path> {
  const _IrisClipper(this.t, this.origin);
  final double t;
  final Alignment origin;
  @override
  Path getClip(Size s) {
    final center = origin.alongSize(s);
    final radius = [
      center.distance,
      (center - Offset(s.width, 0)).distance,
      (center - Offset(0, s.height)).distance,
      (center - Offset(s.width, s.height)).distance
    ].reduce(math.max);
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius * t + 1));
  }

  @override
  bool shouldReclip(_IrisClipper old) => t != old.t || origin != old.origin;
}

/// Spring-like modal sheet presentation, no package or overlay dependency.
Future<T?> showGlassMotionSheet<T>(
        {required BuildContext context, required WidgetBuilder builder}) =>
    showGeneralDialog<T>(
        context: context,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierDismissible: true,
        barrierColor: Colors.black54,
        transitionDuration:
            motionDuration(context, const Duration(milliseconds: 480)),
        pageBuilder: (context, _, __) => Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Material(
                            type: MaterialType.transparency,
                            child: GlassSurface(
                                radius: 30,
                                blur: 30,
                                tint: const Color(0xd020304e),
                                borderColor: Colors.white38,
                                child: builder(context))))))),
        transitionBuilder: (context, a, s, child) {
          final slide = CurvedAnimation(
              parent: a,
              curve: Curves.easeOutBack,
              reverseCurve: Curves.easeInCubic);
          return SlideTransition(
              position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(slide),
              child: FadeTransition(opacity: a, child: child));
        });

/// A staggered entrance for a short list of widgets; replay by changing the key.
class MotionStagger extends StatefulWidget {
  const MotionStagger(
      {super.key,
      required this.children,
      this.replayKey,
      this.spacing = 10,
      this.duration = const Duration(milliseconds: 850)});
  final List<Widget> children;
  final Object? replayKey;
  final double spacing;
  final Duration duration;
  @override
  State<MotionStagger> createState() => _MotionStaggerState();
}

class _MotionStaggerState extends State<MotionStagger>
    with SingleTickerProviderStateMixin {
  late final controller =
      AnimationController(vsync: this, duration: widget.duration);
  bool started = false;
  void run() {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      controller.value = 1;
    } else {
      controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!started) {
      started = true;
      run();
    } else if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      controller.stop();
      controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(MotionStagger old) {
    super.didUpdateWidget(old);
    if (old.duration != widget.duration) controller.duration = widget.duration;
    if (old.replayKey != widget.replayKey) run();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: controller,
      builder: (c, _) => Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < widget.children.length; i++)
              Padding(
                  padding: EdgeInsets.only(
                      bottom:
                          i == widget.children.length - 1 ? 0 : widget.spacing),
                  child: _item(i))
          ]));
  Widget _item(int i) {
    final start = widget.children.length <= 1
        ? 0.0
        : i / (widget.children.length - 1) * .45;
    final value =
        Interval(start, math.min(1, start + .55), curve: Curves.easeOutCubic)
            .transform(controller.value);
    return Opacity(
        opacity: value,
        child: Transform.translate(
            offset: Offset(0, (1 - value) * 24),
            child: Transform.scale(
                scale: .94 + .06 * value, child: widget.children[i])));
  }
}

import 'package:flutter/widgets.dart';

/// A one-shot fade-and-slide entrance animation; remount or change [replayKey]
/// to deliberately replay it. Reduced-motion users see the final state.
class MotionReveal extends StatelessWidget {
  const MotionReveal({
    super.key,
    required this.child,
    this.replayKey,
    this.offset = const Offset(0, .12),
    this.duration = const Duration(milliseconds: 500),
  });
  final Widget child;
  final Object? replayKey;
  final Offset offset;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations == true) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey(replayKey),
      duration: duration,
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: FractionalTranslation(
          translation: offset * (1 - value),
          child: child,
        ),
      ),
    );
  }
}

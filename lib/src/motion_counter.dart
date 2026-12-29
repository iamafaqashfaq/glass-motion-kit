import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Animates an integer value from the last rendered value to [value].
/// Use [formatter] to provide units or locale-specific formatting.
class MotionCounter extends StatelessWidget {
  const MotionCounter({
    super.key,
    required this.value,
    this.formatter,
    this.style,
    this.duration = const Duration(milliseconds: 600),
  });
  final int value;
  final String Function(int)? formatter;
  final TextStyle? style;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    final format = formatter ?? (v) => '$v';
    return Semantics(
      label: format(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: value.toDouble(), end: value.toDouble()),
        duration: motionDuration(context, duration),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text(format(v.round()), style: style),
      ),
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';

/// A clipped backdrop blur with a configurable translucent fill and rim.
/// Set [blur] to zero for a cheaper surface (e.g. in a scrolling list).
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.blur = 18,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.borderColor,
    this.borderWidth = 1,
  })  : assert(blur >= 0),
        assert(radius >= 0),
        assert(borderWidth >= 0);
  final Widget child;
  final double blur, radius, borderWidth;
  final EdgeInsetsGeometry padding;
  final Color? tint, borderColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill =
        tint ?? (dark ? const Color(0x295F7897) : const Color(0xA6FFFFFF));
    final rim = borderColor ??
        (dark ? const Color(0x42FFFFFF) : const Color(0xBFFFFFFF));
    final shape = BorderRadius.circular(radius);
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: shape,
        border: Border.all(color: rim, width: borderWidth),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [fill, fill.withAlpha((fill.a * 255 * .45).round())],
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    return ClipRRect(
      borderRadius: shape,
      child: blur == 0
          ? content
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: content,
            ),
    );
  }
}

/// Honor the platform's reduced-animation preference.
Duration motionDuration(BuildContext context, Duration duration) =>
    MediaQuery.maybeOf(context)?.disableAnimations == true
        ? Duration.zero
        : duration;

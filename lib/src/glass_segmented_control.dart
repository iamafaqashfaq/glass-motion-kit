import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Controlled selection with an animated, direction-aware indicator.
class GlassSegmentedControl<T> extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.accent = const Color(0xFF70C7FF),
    this.duration = const Duration(milliseconds: 300),
  }) : assert(segments.length > 1);
  final Map<T, Widget> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final Color accent;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    final keys = segments.keys.toList(growable: false);
    final index = keys.indexOf(value);
    assert(index >= 0, 'value must exist in segments');
    final d = motionDuration(context, duration);
    return GlassSurface(
      radius: 19,
      padding: const EdgeInsets.all(4),
      blur: 12,
      child: LayoutBuilder(
        builder: (context, limits) {
          final width = limits.maxWidth / keys.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositionedDirectional(
                  duration: d,
                  curve: Curves.easeInOutCubic,
                  start: width * index,
                  width: width,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: accent.withAlpha(54),
                      border: Border.all(color: accent.withAlpha(118)),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final key in keys)
                    Expanded(
                      child: Semantics(
                        selected: key == value,
                        button: true,
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            onTap: () => onChanged(key),
                            borderRadius: BorderRadius.circular(15),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: segments[key]!,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

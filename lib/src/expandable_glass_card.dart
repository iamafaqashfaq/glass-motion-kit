import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// An explicitly controlled, accessible expandable glass panel.
class ExpandableGlassCard extends StatelessWidget {
  const ExpandableGlassCard({
    super.key,
    required this.title,
    required this.child,
    required this.expanded,
    required this.onChanged,
    this.leading,
    this.duration = const Duration(milliseconds: 320),
  });
  final Widget title, child;
  final Widget? leading;
  final bool expanded;
  final ValueChanged<bool> onChanged;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, duration);
    return GlassSurface(
      radius: 22,
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            expanded: expanded,
            button: true,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => onChanged(!expanded),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 12),
                      ],
                      Expanded(child: title),
                      AnimatedRotation(
                        turns: expanded ? .5 : 0,
                        duration: d,
                        curve: Curves.easeInOutCubic,
                        child: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: d,
              alignment: Alignment.topCenter,
              curve: Curves.easeInOutCubic,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: child,
                    )
                  : const SizedBox(width: double.infinity, height: 0),
            ),
          ),
        ],
      ),
    );
  }
}

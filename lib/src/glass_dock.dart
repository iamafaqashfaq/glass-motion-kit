import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// A compact, reusable navigation item.
class GlassDockItem {
  const GlassDockItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}

/// Controlled navigation dock with animated focus/selection, keyboard interaction
/// and labelled touch targets. The host owns the selected index and navigation.
class GlassDock extends StatelessWidget {
  const GlassDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.accent = const Color(0xFF70C7FF),
    this.duration = const Duration(milliseconds: 280),
  })  : assert(items.length > 1),
        assert(selectedIndex >= 0);
  final List<GlassDockItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color accent;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    assert(selectedIndex < items.length);
    final d = motionDuration(context, duration);
    return GlassSurface(
      radius: 24,
      padding: const EdgeInsets.all(5),
      blur: 18,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (i) {
          final item = items[i];
          final active = i == selectedIndex;
          return Flexible(
            child: Semantics(
              button: true,
              selected: active,
              label: item.label,
              child: Tooltip(
                message: item.label,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => onChanged(i),
                    borderRadius: BorderRadius.circular(19),
                    child: AnimatedContainer(
                      duration: d,
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        vertical: 9,
                        horizontal: 10,
                      ),
                      constraints: const BoxConstraints(
                        minHeight: 52,
                        minWidth: 48,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(19),
                        color:
                            active ? accent.withAlpha(45) : Colors.transparent,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: active ? 1.12 : .94,
                            duration: d,
                            curve: Curves.easeOutCubic,
                            child: Icon(
                              item.icon,
                              color: active
                                  ? accent
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: active ? accent : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// A keyboard-accessible glass button with press, hover and focus feedback.
class MotionGlassButton extends StatefulWidget {
  const MotionGlassButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.label,
    this.accent = const Color(0xFF70C7FF),
    this.duration = const Duration(milliseconds: 180),
  });
  final Widget child;
  final VoidCallback? onPressed;
  final String? label;
  final Color accent;
  final Duration duration;
  @override
  State<MotionGlassButton> createState() => _MotionGlassButtonState();
}

class _MotionGlassButtonState extends State<MotionGlassButton> {
  bool _pressed = false, _hovered = false, _focused = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final d = motionDuration(context, widget.duration);
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: AnimatedScale(
        duration: d,
        curve: Curves.easeOutCubic,
        scale: enabled && _pressed ? .95 : 1,
        child: AnimatedContainer(
          duration: d,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              if (enabled && (_focused || _hovered))
                BoxShadow(
                  color: widget.accent.withAlpha(78),
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: GlassSurface(
            radius: 18,
            blur: 12,
            padding: EdgeInsets.zero,
            tint: widget.accent.withAlpha(enabled ? (_pressed ? 100 : 48) : 18),
            borderColor: widget.accent.withAlpha(_focused ? 230 : 100),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: enabled
                    ? (value) => setState(() => _pressed = value)
                    : null,
                onHover: enabled
                    ? (value) => setState(() => _hovered = value)
                    : null,
                onFocusChange: (value) => setState(() => _focused = value),
                borderRadius: BorderRadius.circular(18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

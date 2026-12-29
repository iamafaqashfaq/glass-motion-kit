import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// A controlled animated switch with Material keyboard and focus behavior.
class GlassSwitch extends StatelessWidget {
  const GlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Toggle',
    this.accent = const Color(0xFF72D8C1),
    this.duration = const Duration(milliseconds: 260),
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final Color accent;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, duration);
    return Semantics(
      label: label,
      toggled: value,
      enabled: onChanged != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(!value),
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            width: 66,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: d,
                curve: Curves.easeInOutCubic,
                width: 62,
                height: 34,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color:
                      value ? accent.withAlpha(105) : const Color(0x283F7397),
                  border: Border.all(
                    color: value ? accent : const Color(0x66FFFFFF),
                  ),
                ),
                child: AnimatedAlign(
                  duration: d,
                  curve: Curves.easeInOutCubic,
                  alignment: value
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, Color(0xFFB6D5ED)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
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

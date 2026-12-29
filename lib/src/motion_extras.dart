import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'glass_surface.dart';

/// PIN entry keeps the native editable field while animating progress segments.
class MotionPinInput extends StatefulWidget {
  const MotionPinInput(
      {super.key,
      required this.controller,
      this.length = 6,
      this.onCompleted,
      this.label = 'Verification code',
      this.accent = const Color(0xffa4b8ff)})
      : assert(length > 0 && length <= 10);
  final TextEditingController controller;
  final int length;
  final ValueChanged<String>? onCompleted;
  final String label;
  final Color accent;
  @override
  State<MotionPinInput> createState() => _MotionPinInputState();
}

class _MotionPinInputState extends State<MotionPinInput> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(changed);
  }

  void changed() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(MotionPinInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(changed);
      widget.controller.addListener(changed);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, const Duration(milliseconds: 300));
    return GlassSurface(
        radius: 21,
        blur: 0,
        padding: const EdgeInsets.all(13),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
              controller: widget.controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length)
              ],
              onChanged: (v) {
                if (v.length == widget.length) widget.onCompleted?.call(v);
              },
              decoration: InputDecoration(
                  labelText: widget.label,
                  counterText: '',
                  border: InputBorder.none),
              style: const TextStyle(
                  fontSize: 22, letterSpacing: 9, fontWeight: FontWeight.w700)),
          Row(children: [
            for (var i = 0; i < widget.length; i++)
              Expanded(
                  child: AnimatedContainer(
                      duration: d,
                      curve: Curves.easeOutBack,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: i < widget.controller.text.length ? 7 : 3,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: i < widget.controller.text.length
                              ? widget.accent
                              : Colors.white24,
                          boxShadow: [
                            if (i < widget.controller.text.length)
                              BoxShadow(
                                  color: widget.accent.withAlpha(85),
                                  blurRadius: 9)
                          ])))
          ])
        ]));
  }
}

/// Accessible star rating, with spring-driven selected stars.
class MotionRating extends StatelessWidget {
  const MotionRating(
      {super.key,
      required this.value,
      required this.onChanged,
      this.max = 5,
      this.accent = const Color(0xffffd68c)})
      : assert(max > 0 && value >= 0 && value <= max);
  final int value, max;
  final ValueChanged<int> onChanged;
  final Color accent;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 2, children: [
        for (var i = 1; i <= max; i++)
          Semantics(
              label: 'Rate $i of $max',
              selected: i == value,
              child: IconButton(
                  tooltip: '$i stars',
                  onPressed: () => onChanged(i),
                  icon: TweenAnimationBuilder<double>(
                      tween: Tween(end: i <= value ? 1 : 0),
                      duration: motionDuration(
                          context, const Duration(milliseconds: 420)),
                      curve: Curves.easeOutBack,
                      builder: (c, t, _) => Transform.scale(
                          scale: .92 + t * .13,
                          child: Icon(
                              i <= value
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: i <= value ? accent : Colors.white38,
                              size: 30)))))
      ]);
}

/// Controlled floating action pill, smoothly morphing between icon and label.
class MorphingFab extends StatelessWidget {
  const MorphingFab(
      {super.key,
      required this.expanded,
      required this.onPressed,
      required this.label,
      this.icon = Icons.add_rounded,
      this.accent = const Color(0xff9ce8ff)});
  final bool expanded;
  final VoidCallback onPressed;
  final String label;
  final IconData icon;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, const Duration(milliseconds: 480));
    return Semantics(
        button: true,
        label: label,
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                    duration: d,
                    curve: Curves.easeInOutCubic,
                    padding: EdgeInsets.symmetric(
                        horizontal: expanded ? 22 : 17, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(colors: [
                          Colors.white,
                          accent,
                          const Color(0xff9b8dff)
                        ]),
                        boxShadow: [
                          BoxShadow(
                              color: accent.withAlpha(85),
                              blurRadius: 20,
                              offset: const Offset(0, 8))
                        ]),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AnimatedRotation(
                          turns: expanded ? .125 : 0,
                          duration: d,
                          child: Icon(icon,
                              color: const Color(0xff0f203a), size: 27)),
                      AnimatedSize(
                          duration: d,
                          curve: Curves.easeInOutCubic,
                          child: expanded
                              ? Padding(
                                  padding: const EdgeInsets.only(left: 9),
                                  child: Text(label,
                                      style: const TextStyle(
                                          color: Color(0xff0f203a),
                                          fontWeight: FontWeight.w700)))
                              : const SizedBox.shrink())
                    ])))));
  }
}

/// Swipe-reveal list row with SDK Dismissible behavior and host-owned data.
class MotionSwipeTile extends StatelessWidget {
  const MotionSwipeTile(
      {super.key,
      required this.id,
      required this.child,
      required this.onDismissed,
      this.label = 'Remove',
      this.accent = const Color(0xfffa8bab)});
  final Object id;
  final Widget child;
  final VoidCallback onDismissed;
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) => Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      movementDuration:
          motionDuration(context, const Duration(milliseconds: 420)),
      resizeDuration:
          motionDuration(context, const Duration(milliseconds: 280)),
      onDismissed: (_) => onDismissed(),
      background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: accent.withAlpha(70),
              border: Border.all(color: accent.withAlpha(130))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.delete_outline, color: accent),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: accent))
          ])),
      child: GlassSurface(radius: 18, blur: 0, child: child));
}

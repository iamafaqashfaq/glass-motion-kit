import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'glass_surface.dart';
import 'kinetic_physics.dart';

/// A pressable pill that bends toward the pointer and recoils on release.
class MagneticButton extends StatefulWidget {
  const MagneticButton(
      {super.key,
      required this.child,
      required this.onPressed,
      this.accent = const Color(0xff81dbff),
      this.spring = MotionSpring.playful});
  final Widget child;
  final VoidCallback? onPressed;
  final Color accent;
  final MotionSpring spring;
  @override
  State<MagneticButton> createState() => _MagneticButtonState();
}

class _MagneticButtonState extends State<MagneticButton>
    with TickerProviderStateMixin {
  late final x = AnimationController.unbounded(vsync: this);
  late final y = AnimationController.unbounded(vsync: this);
  late final scale = AnimationController.unbounded(vsync: this, value: 1);
  bool pressed = false;
  bool reduced = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  void move(Offset p, Size s) {
    if (widget.onPressed == null || reduced) return;
    x.stop();
    y.stop();
    x.value = (p.dx - s.width / 2) * .12;
    y.value = (p.dy - s.height / 2) * .24;
  }

  void reset() {
    widget.spring.drive(x, 0, reduced: reduced);
    widget.spring.drive(y, 0, reduced: reduced);
  }

  void highlight(bool v) {
    setState(() => pressed = v);
    widget.spring.drive(scale, v ? .89 : 1, reduced: reduced);
    if (!v) reset();
  }

  @override
  void dispose() {
    x.dispose();
    y.dispose();
    scale.dispose();
    super.dispose();
  }

  final _measureKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
        onHover: (e) {
          final render = _measureKey.currentContext?.findRenderObject();
          if (render is RenderBox) move(e.localPosition, render.size);
        },
        onExit: (_) => reset(),
        child: AnimatedBuilder(
            animation: Listenable.merge([x, y, scale]),
            builder: (context, _) {
              final inner = Material(
                  key: _measureKey,
                  color: Colors.transparent,
                  child: InkWell(
                      onTap: widget.onPressed,
                      onHighlightChanged:
                          widget.onPressed == null ? null : highlight,
                      borderRadius: BorderRadius.circular(35),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          child: DefaultTextStyle.merge(
                              style: const TextStyle(
                                  color: Color(0xff101c36),
                                  fontWeight: FontWeight.w800),
                              child: IconTheme.merge(
                                  data: const IconThemeData(
                                      color: Color(0xff101c36)),
                                  child: widget.child)))));
              final tile = DecoratedBox(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(35),
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.onPressed == null
                              ? [Colors.grey, Colors.black54]
                              : [
                                  Colors.white,
                                  widget.accent,
                                  const Color(0xff9389f7)
                                ]),
                      boxShadow: [
                        BoxShadow(
                            color: widget.accent.withAlpha(pressed ? 100 : 55),
                            blurRadius: pressed ? 28 : 18,
                            spreadRadius: pressed ? 3 : 0)
                      ]),
                  child: inner);
              return Transform.translate(
                  offset: Offset(x.value, y.value),
                  child: Transform.scale(scale: scale.value, child: tile));
            }));
  }
}

/// A spring-toggled checkbox with an animated, hand-drawn tick.
class MotionCheckbox extends StatelessWidget {
  const MotionCheckbox(
      {super.key,
      required this.value,
      required this.onChanged,
      this.label,
      this.accent = const Color(0xff75e6c5)});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Color accent;
  @override
  Widget build(BuildContext context) => Semantics(
      checked: value,
      enabled: onChanged != null,
      label: label,
      child: Material(
          type: MaterialType.transparency,
          child: InkWell(
              onTap: onChanged == null ? null : () => onChanged!(!value),
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    TweenAnimationBuilder<double>(
                        tween: Tween(end: value ? 1 : 0),
                        duration: motionDuration(
                            context, const Duration(milliseconds: 420)),
                        curve: Curves.easeOutBack,
                        builder: (context, t, _) {
                          final p = t.clamp(0.0, 1.0);
                          return Transform.scale(
                              scale: 1 + math.sin(p * math.pi) * .17,
                              child: CustomPaint(
                                  size: const Size(29, 29),
                                  painter: _CheckPainter(p, accent)));
                        }),
                    if (label != null) ...[
                      const SizedBox(width: 10),
                      Flexible(child: Text(label!))
                    ]
                  ])))));
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.accent);
  final double t;
  final Color accent;
  @override
  void paint(Canvas c, Size s) {
    final r =
        RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(9));
    c.drawRRect(
        r, Paint()..color = Color.lerp(Colors.white.withAlpha(18), accent, t)!);
    c.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = Color.lerp(Colors.white.withAlpha(100), Colors.white, t)!);
    final path = Path()
      ..moveTo(s.width * .22, s.height * .51)
      ..lineTo(s.width * .44, s.height * .72)
      ..lineTo(s.width * .80, s.height * .29);
    final metric = path.computeMetrics().first;
    c.drawPath(
        metric.extractPath(0, metric.length * t),
        Paint()
          ..color = const Color(0xff123133)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_CheckPainter o) => o.t != t || o.accent != accent;
}

/// Animated radio group item with a pulsing selection ring.
class MotionRadio<T> extends StatelessWidget {
  const MotionRadio(
      {super.key,
      required this.value,
      required this.groupValue,
      required this.onChanged,
      required this.label,
      this.accent = const Color(0xff9aafff)});
  final T value, groupValue;
  final ValueChanged<T>? onChanged;
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final active = value == groupValue;
    return Semantics(
        checked: active,
        inMutuallyExclusiveGroup: true,
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                onTap: onChanged == null ? null : () => onChanged!(value),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      TweenAnimationBuilder<double>(
                          tween: Tween(end: active ? 1 : 0),
                          duration: motionDuration(
                              context, const Duration(milliseconds: 460)),
                          curve: Curves.easeOutBack,
                          builder: (context, t, _) => SizedBox.square(
                              dimension: 30,
                              child:
                                  Stack(alignment: Alignment.center, children: [
                                Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Color.lerp(Colors.white54,
                                                accent, t.clamp(0.0, 1.0))!,
                                            width: 1.8),
                                        boxShadow: [
                                          BoxShadow(
                                              color: accent.withAlpha((math.sin(
                                                          t.clamp(0, 1) *
                                                              math.pi) *
                                                      120)
                                                  .round()),
                                              blurRadius: 15)
                                        ])),
                                Transform.scale(
                                    scale: t.clamp(0.0, 1.2),
                                    child: Container(
                                        width: 15,
                                        height: 15,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(colors: [
                                              Colors.white,
                                              accent
                                            ]))))
                              ]))),
                      const SizedBox(width: 9),
                      Text(label)
                    ])))));
  }
}

/// A shaped switch whose thumb stretches and recoils between its states.
class LiquidToggle extends StatelessWidget {
  const LiquidToggle(
      {super.key,
      required this.value,
      required this.onChanged,
      this.label = 'Toggle',
      this.accent = const Color(0xff74ecd1)});
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final animated = TweenAnimationBuilder<double>(
        tween: Tween(end: value ? 1 : 0),
        duration: motionDuration(context, const Duration(milliseconds: 600)),
        curve: Curves.easeOutBack,
        builder: (context, t, _) => CustomPaint(
            size: const Size(92, 42),
            painter: _TogglePainter(
                t, accent, Directionality.of(context) == TextDirection.rtl)));
    return Semantics(
        toggled: value,
        label: label,
        enabled: onChanged != null,
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                onTap: onChanged == null ? null : () => onChanged!(!value),
                borderRadius: BorderRadius.circular(30),
                child: Padding(
                    padding: const EdgeInsets.all(6), child: animated))));
  }
}

class _TogglePainter extends CustomPainter {
  _TogglePainter(this.t, this.accent, this.rtl);
  final double t;
  final Color accent;
  final bool rtl;
  @override
  void paint(Canvas c, Size s) {
    final v = t.clamp(0.0, 1.0);
    final pos = rtl ? 1 - v : v;
    final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(1, 3, s.width - 2, s.height - 6),
        const Radius.circular(22));
    c.drawRRect(
        r,
        Paint()
          ..color =
              Color.lerp(const Color(0x243b527e), accent.withAlpha(100), v)!);
    c.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Color.lerp(Colors.white38, accent, v)!);
    final center = Offset(21 + pos * (s.width - 42), s.height / 2);
    final stretch = 1 + math.sin(v * math.pi) * .52;
    final rect = Rect.fromCenter(
        center: center, width: 30 * stretch, height: 30 / stretch * .99);
    c.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(30)),
        Paint()
          ..color = accent.withAlpha(90)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9));
    c.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(30)),
        Paint()
          ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Color.lerp(const Color(0xffa0b4de), accent, v)!
              ]).createShader(rect));
    c.drawOval(
        Rect.fromCenter(
            center: center - const Offset(4, 6), width: 12, height: 6),
        Paint()..color = Colors.white.withAlpha(160));
  }

  @override
  bool shouldRepaint(_TogglePainter o) =>
      t != o.t || accent != o.accent || rtl != o.rtl;
}

/// Original animated choice chip with selected-state icon and border.
class MotionChoiceChip extends StatelessWidget {
  const MotionChoiceChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onChanged,
      this.accent = const Color(0xff9b9cff)});
  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, const Duration(milliseconds: 350));
    return Semantics(
        selected: selected,
        button: true,
        child: AnimatedContainer(
            duration: d,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: selected
                    ? accent.withAlpha(70)
                    : Colors.white.withAlpha(12),
                border: Border.all(color: selected ? accent : Colors.white24),
                boxShadow: [
                  if (selected)
                    BoxShadow(color: accent.withAlpha(40), blurRadius: 12)
                ]),
            child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                    onTap:
                        onChanged == null ? null : () => onChanged!(!selected),
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          AnimatedSwitcher(
                              duration: d,
                              transitionBuilder: (c, a) =>
                                  ScaleTransition(scale: a, child: c),
                              child: selected
                                  ? Icon(Icons.check_rounded,
                                      key: const ValueKey(1),
                                      size: 17,
                                      color: accent)
                                  : const SizedBox.shrink(key: ValueKey(0))),
                          AnimatedSize(
                              duration: d,
                              child: SizedBox(width: selected ? 6 : 0)),
                          Text(label)
                        ]))))));
  }
}

/// A slider with an elastic animated value bubble and custom gradient track.
class MotionSlider extends StatelessWidget {
  const MotionSlider(
      {super.key,
      required this.value,
      required this.onChanged,
      this.min = 0,
      this.max = 100,
      this.accent = const Color(0xff92c8ff),
      this.formatter});
  final double value, min, max;
  final ValueChanged<double>? onChanged;
  final Color accent;
  final String Function(double)? formatter;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(formatter?.call(min) ?? '${min.round()}'),
          TweenAnimationBuilder<double>(
              tween: Tween(end: value),
              duration:
                  motionDuration(context, const Duration(milliseconds: 260)),
              builder: (c, v, _) => GlassSurface(
                  blur: 0,
                  radius: 14,
                  tint: accent.withAlpha(42),
                  borderColor: accent.withAlpha(110),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  child: Text(formatter?.call(v) ?? '${v.round()}',
                      style: TextStyle(
                          color: accent, fontWeight: FontWeight.w800)))),
          Text(formatter?.call(max) ?? '${max.round()}')
        ]),
        SliderTheme(
            data: SliderTheme.of(context).copyWith(
                activeTrackColor: accent,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
                overlayColor: accent.withAlpha(50),
                trackHeight: 6,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 10)),
            child:
                Slider(value: value, min: min, max: max, onChanged: onChanged))
      ]);
}

/// Range selection with two native focusable handles and animated readout.
class MotionRangeSlider extends StatelessWidget {
  const MotionRangeSlider(
      {super.key,
      required this.values,
      required this.onChanged,
      this.min = 0,
      this.max = 100,
      this.accent = const Color(0xffa499ff)});
  final RangeValues values;
  final ValueChanged<RangeValues>? onChanged;
  final double min, max;
  final Color accent;
  @override
  Widget build(BuildContext context) => Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${values.start.round()}',
              style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
          Text('${values.end.round()}',
              style: TextStyle(color: accent, fontWeight: FontWeight.w700))
        ]),
        SliderTheme(
            data: SliderTheme.of(context).copyWith(
                activeTrackColor: accent,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
                overlayColor: accent.withAlpha(45),
                trackHeight: 5),
            child: RangeSlider(
                values: values, onChanged: onChanged, min: min, max: max))
      ]);
}

import 'package:flutter/material.dart';
import 'glass_surface.dart';
import 'motion_counter.dart';
import 'motion_button.dart';

/// A focus-responsive input surface. Use native text editing, IME and semantics;
/// custom focus bloom, floating label and animated error feedback surround it.
class GlassTextInput extends StatefulWidget {
  const GlassTextInput(
      {super.key,
      required this.controller,
      required this.label,
      this.hint,
      this.icon,
      this.error,
      this.onChanged,
      this.keyboardType,
      this.obscureText = false,
      this.maxLines = 1,
      this.enabled = true,
      this.accent = const Color(0xff83cfff)});
  final TextEditingController controller;
  final String label;
  final String? hint, error;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final bool obscureText, enabled;
  final int maxLines;
  final Color accent;
  @override
  State<GlassTextInput> createState() => _GlassTextInputState();
}

class _GlassTextInputState extends State<GlassTextInput> {
  final focus = FocusNode();
  bool focused = false;
  @override
  void initState() {
    super.initState();
    focus.addListener(_focus);
    widget.controller.addListener(_change);
  }

  void _focus() {
    setState(() => focused = focus.hasFocus);
  }

  void _change() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(GlassTextInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_change);
      widget.controller.addListener(_change);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_change);
    focus.removeListener(_focus);
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, const Duration(milliseconds: 320));
    final active = focused || widget.controller.text.isNotEmpty;
    final color =
        widget.error != null ? const Color(0xffff839a) : widget.accent;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AnimatedContainer(
          duration: d,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(focused ? 20 : 16),
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withAlpha(focused ? 45 : 13),
                    Colors.white.withAlpha(6)
                  ]),
              border: Border.all(
                  color:
                      focused || widget.error != null ? color : Colors.white24,
                  width: focused ? 1.8 : 1),
              boxShadow: [
                if (focused)
                  BoxShadow(
                      color: color.withAlpha(65),
                      blurRadius: 22,
                      spreadRadius: 1)
              ]),
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            if (widget.icon != null) ...[
              AnimatedScale(
                  scale: focused ? 1.13 : 1,
                  duration: d,
                  child: Icon(widget.icon,
                      color: active
                          ? color
                          : Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(width: 12)
            ],
            Expanded(
                child: TextField(
                    controller: widget.controller,
                    focusNode: focus,
                    keyboardType: widget.keyboardType,
                    obscureText: widget.obscureText,
                    maxLines: widget.obscureText ? 1 : widget.maxLines,
                    enabled: widget.enabled,
                    onChanged: widget.onChanged,
                    decoration: InputDecoration(
                        labelText: widget.label,
                        hintText: widget.hint,
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 9),
                        floatingLabelStyle: TextStyle(
                            color: color, fontWeight: FontWeight.w600),
                        labelStyle: TextStyle(
                            color: active
                                ? color
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant)))),
            AnimatedSwitcher(
                duration: d,
                transitionBuilder: (c, a) =>
                    ScaleTransition(scale: a, child: c),
                child: widget.controller.text.isEmpty ||
                        widget.obscureText ||
                        !widget.enabled
                    ? const SizedBox(width: 8, key: ValueKey('empty'))
                    : IconButton(
                        key: const ValueKey('clear'),
                        tooltip: 'Clear ${widget.label}',
                        onPressed: () {
                          widget.controller.clear();
                          widget.onChanged?.call('');
                        },
                        icon: Icon(Icons.cancel_outlined,
                            size: 19, color: color)))
          ])),
      AnimatedSize(
          duration: d,
          alignment: Alignment.topLeft,
          child: widget.error == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 0, 0),
                  child: Text(widget.error!,
                      style: TextStyle(color: color, fontSize: 12))))
    ]);
  }
}

/// An expanding selection field. The caller owns selection; the menu animates
/// its own disclosure and selected-item indicator.
class GlassSelect<T> extends StatefulWidget {
  const GlassSelect(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged,
      this.label = 'Choose',
      this.accent = const Color(0xffa8baff)});
  final Map<T, String> options;
  final T value;
  final ValueChanged<T>? onChanged;
  final String label;
  final Color accent;
  @override
  State<GlassSelect<T>> createState() => _GlassSelectState<T>();
}

class _GlassSelectState<T> extends State<GlassSelect<T>> {
  bool open = false;
  @override
  Widget build(BuildContext context) {
    final d = motionDuration(context, const Duration(milliseconds: 360));
    final header = GlassSurface(
        radius: 18,
        blur: 0,
        tint: widget.accent.withAlpha(open ? 38 : 17),
        borderColor: widget.accent.withAlpha(open ? 180 : 65),
        padding: EdgeInsets.zero,
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
                onTap: widget.onChanged == null
                    ? null
                    : () => setState(() => open = !open),
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(widget.label,
                                style: TextStyle(
                                    color: widget.accent, fontSize: 11)),
                            Text(
                                widget.options[widget.value] ??
                                    'Choose an option',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))
                          ])),
                      AnimatedRotation(
                          turns: open ? .5 : 0,
                          duration: d,
                          child: Icon(Icons.keyboard_arrow_down,
                              color: widget.accent))
                    ])))));
    final items = Column(mainAxisSize: MainAxisSize.min, children: [
      for (final entry in widget.options.entries)
        Semantics(
            selected: widget.value == entry.key,
            child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                    onTap: () {
                      widget.onChanged?.call(entry.key);
                      setState(() => open = false);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                        duration: d,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: widget.value == entry.key
                                ? widget.accent.withAlpha(47)
                                : Colors.transparent),
                        child: Row(children: [
                          Expanded(child: Text(entry.value)),
                          if (widget.value == entry.key)
                            Icon(Icons.check_rounded,
                                color: widget.accent, size: 19)
                        ])))))
    ]);
    final body = Padding(
        padding: const EdgeInsets.only(top: 7),
        child: GlassSurface(
            radius: 18,
            blur: 12,
            padding: const EdgeInsets.all(5),
            child: items));
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          AnimatedSize(
              duration: d,
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: open ? body : const SizedBox.shrink())
        ]);
  }
}

/// Numeric input with animated value and accessible increment/decrement actions.
class MotionStepper extends StatelessWidget {
  const MotionStepper(
      {super.key,
      required this.value,
      required this.onChanged,
      this.min = 0,
      this.max = 20,
      this.accent = const Color(0xff77ddfc)});
  final int value, min, max;
  final ValueChanged<int> onChanged;
  final Color accent;
  @override
  Widget build(BuildContext context) => GlassSurface(
      radius: 20,
      blur: 0,
      padding: const EdgeInsets.all(6),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        MotionGlassButton(
            label: 'Decrease',
            accent: accent,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            child: const Icon(Icons.remove_rounded)),
        SizedBox(
            width: 72,
            child: Center(
                child: MotionCounter(
                    value: value,
                    style: TextStyle(
                        color: accent,
                        fontSize: 28,
                        fontWeight: FontWeight.w800),
                    duration: const Duration(milliseconds: 320)))),
        MotionGlassButton(
            label: 'Increase',
            accent: accent,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            child: const Icon(Icons.add_rounded))
      ]));
}

/// Date and time picker field, preserving platform localization and validation.
class MotionDateField extends StatelessWidget {
  const MotionDateField(
      {super.key,
      required this.value,
      required this.onChanged,
      required this.firstDate,
      required this.lastDate,
      this.label = 'Date',
      this.accent = const Color(0xff84dfdb)});
  final DateTime value, firstDate, lastDate;
  final ValueChanged<DateTime> onChanged;
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) => _PickerField(
      label: label,
      display: MaterialLocalizations.of(context).formatMediumDate(value),
      icon: Icons.calendar_month_outlined,
      accent: accent,
      onPressed: () async {
        final picked = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: firstDate,
            lastDate: lastDate);
        if (picked != null && context.mounted) onChanged(picked);
      });
}

class MotionTimeField extends StatelessWidget {
  const MotionTimeField(
      {super.key,
      required this.value,
      required this.onChanged,
      this.label = 'Time',
      this.accent = const Color(0xff84dfdb)});
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;
  final String label;
  final Color accent;
  @override
  Widget build(BuildContext context) => _PickerField(
      label: label,
      display: value.format(context),
      icon: Icons.schedule_rounded,
      accent: accent,
      onPressed: () async {
        final picked =
            await showTimePicker(context: context, initialTime: value);
        if (picked != null && context.mounted) onChanged(picked);
      });
}

class _PickerField extends StatelessWidget {
  const _PickerField(
      {required this.label,
      required this.display,
      required this.icon,
      required this.accent,
      required this.onPressed});
  final String label, display;
  final IconData icon;
  final Color accent;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => MotionGlassButton(
      onPressed: onPressed,
      accent: accent,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: accent),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: accent, fontSize: 11)),
          AnimatedSwitcher(
              duration:
                  motionDuration(context, const Duration(milliseconds: 300)),
              child: Text(display,
                  key: ValueKey(display),
                  style: const TextStyle(fontWeight: FontWeight.w600)))
        ])
      ]));
}

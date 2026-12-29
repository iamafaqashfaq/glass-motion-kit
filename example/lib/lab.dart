import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

/// The public gallery is a real consumer of the reusable package APIs.
class MotionLabApp extends StatefulWidget {
  const MotionLabApp({super.key});
  @override
  State<MotionLabApp> createState() => _MotionLabAppState();
}

class _MotionLabAppState extends State<MotionLabApp> {
  bool reduced = false, light = false;
  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xff8f9cff),
        brightness: light ? Brightness.light : Brightness.dark);
    return MaterialApp(
        title: 'Glass Motion Lab',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            colorScheme: scheme, useMaterial3: true, fontFamily: 'sans-serif'),
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
                disableAnimations:
                    reduced || MediaQuery.of(context).disableAnimations),
            child: child!),
        home: LabPage(
            reduced: reduced,
            light: light,
            onReduced: () => setState(() => reduced = !reduced),
            onTheme: () => setState(() => light = !light)));
  }
}

class LabPage extends StatefulWidget {
  const LabPage(
      {super.key,
      required this.reduced,
      required this.light,
      required this.onReduced,
      required this.onTheme});
  final bool reduced, light;
  final VoidCallback onReduced, onTheme;
  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> {
  int tab = 0,
      launches = 0,
      step = 3,
      rating = 3,
      dock = 0,
      segment = 0,
      replay = 0;
  double level = 62, progress = .42, blur = 16;
  RangeValues range = const RangeValues(22, 76);
  bool checked = true,
      choice = false,
      toggled = true,
      loading = false,
      toast = false,
      expanded = false,
      fab = false;
  String choiceValue = 'Balanced',
      radio = 'Studio',
      menuStatus = 'Ready to orbit';
  DateTime date = DateTime(2026, 12, 28);
  TimeOfDay time = const TimeOfDay(hour: 10, minute: 30);
  final tags = <String>{'Web', 'Mobile'};
  final notes = <int>[1, 2, 3];
  final name = TextEditingController(),
      search = TextEditingController(),
      secret = TextEditingController(),
      message = TextEditingController(),
      pin = TextEditingController();
  Color get ink =>
      widget.light ? const Color(0xff151a35) : const Color(0xfff3f5ff);
  Color get quiet =>
      widget.light ? const Color(0xff48516c) : const Color(0xffa0a9ce);
  Color get cyan =>
      widget.light ? const Color(0xff196587) : const Color(0xff97e5ff);
  Color get purple =>
      widget.light ? const Color(0xff6752b0) : const Color(0xffb8a9ff);
  Color get mint =>
      widget.light ? const Color(0xff187c69) : const Color(0xff82f3cd);
  Color get bg =>
      widget.light ? const Color(0xffe8ecff) : const Color(0xff080b16);
  Color get tile =>
      widget.light ? const Color(0xc9ffffff) : const Color(0x7a1a2039);
  @override
  void dispose() {
    for (final c in [name, search, secret, message, pin]) {
      c.dispose();
    }
    super.dispose();
  }

  TextStyle label([Color? c]) => TextStyle(
      color: c ?? cyan,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8);
  TextStyle body([double size = 14]) =>
      TextStyle(color: quiet, fontSize: size, height: 1.5);
  TextStyle heading([double size = 24]) => TextStyle(
      color: ink,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.1,
      letterSpacing: -.9);
  Widget chip(String s, {Color? color}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: (color ?? cyan).withAlpha(23),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: (color ?? cyan).withAlpha(65))),
      child: Text(s,
          style: label(color).copyWith(fontSize: 10, letterSpacing: .8)));
  Widget panel(String n, String title, String subtitle, Widget child,
          {Color? accent}) =>
      GlassSurface(
          radius: 29,
          blur: 12,
          tint: tile,
          borderColor: (accent ?? purple).withAlpha(62),
          padding: const EdgeInsets.all(22),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Text(n, style: label(accent)),
                  const Spacer(),
                  Icon(Icons.auto_awesome_outlined,
                      color: (accent ?? cyan).withAlpha(155), size: 17)
                ]),
                const SizedBox(height: 11),
                Text(title, style: heading()),
                const SizedBox(height: 7),
                Text(subtitle, style: body()),
                const SizedBox(height: 19),
                SizedBox(width: double.infinity, child: child)
              ]));
  Widget grid(List<Widget> cards) => LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth > 800;
        final w = wide ? (c.maxWidth - 16) / 2 : c.maxWidth;
        return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: cards.map((x) => SizedBox(width: w, child: x)).toList());
      });
  Widget _divider(String no, String title, String desc) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(no, style: label(purple)),
        const SizedBox(height: 7),
        Text(title, style: heading(34)),
        const SizedBox(height: 7),
        Text(desc, style: body(15))
      ]));
  Widget _rowText(String title, String desc, Widget end) => Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: ink, fontWeight: FontWeight.w700, fontSize: 15)),
          Text(desc, style: body(12))
        ])),
        const SizedBox(width: 8),
        end
      ]);
  Widget _header(bool wide) => Row(children: [
        Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [Color(0xff9069fa), Color(0xff85eeec)]),
                boxShadow: [
                  BoxShadow(color: purple.withAlpha(100), blurRadius: 24)
                ]),
            child: const Icon(Icons.blur_on_rounded,
                color: Color(0xff15152d), size: 32)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('GLASS / MOTION LAB',
              style: heading(16).copyWith(letterSpacing: .5)),
          Text('FLUTTER ANIMATION TOOLKIT',
              style: label(quiet).copyWith(fontSize: 9, letterSpacing: 1.4))
        ])),
        IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onTheme,
            icon: Icon(
                widget.light
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: ink)),
        IconButton(
            tooltip: widget.reduced ? 'Enable motion' : 'Reduce motion',
            onPressed: widget.onReduced,
            icon: Icon(
                widget.reduced
                    ? Icons.motion_photos_off_outlined
                    : Icons.motion_photos_on_outlined,
                color: ink))
      ]);
  Widget _nav() => GlassSurface(
      radius: 22,
      blur: 14,
      tint: tile,
      padding: const EdgeInsets.all(5),
      child: GlassSegmentedControl<int>(
          segments: const {
            0: Text('Motion'),
            1: Text('Inputs'),
            2: Text('Feedback'),
            3: Text('Utilities')
          },
          value: tab,
          onChanged: (v) => setState(() => tab = v),
          accent: purple));
  Widget _hero(bool wide) => GlassSurface(
      radius: 38,
      blur: 22,
      tint: tile,
      borderColor: purple.withAlpha(90),
      padding: EdgeInsets.all(wide ? 30 : 18),
      child: LayoutBuilder(builder: (context, box) {
        final horizontal = box.maxWidth > 650;
        final copy =
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 7, runSpacing: 7, children: [
            chip('NATIVE SDK'),
            chip('ORIGINAL MOTION', color: mint),
            chip('v0.2', color: purple)
          ]),
          const SizedBox(height: 20),
          Text('Motion as\na material.',
              style: heading(wide ? 62 : 43)
                  .copyWith(letterSpacing: wide ? -3.4 : -1.9)),
          const SizedBox(height: 12),
          Text(
              'Physics-driven interaction, liquid geometry and responsive glass. A reusable toolkit for interfaces with a little magic.',
              style: body(wide ? 17 : 14)),
          const SizedBox(height: 22),
          Wrap(spacing: 16, runSpacing: 10, children: [
            _metric('30+', 'Widgets & primitives'),
            _metric('00', 'Added packages'),
            _metric('01', 'Motion system')
          ])
        ]);
        final art = Stack(alignment: Alignment.center, children: [
          CustomPaint(
              size: Size(horizontal ? 360 : 290, 300),
              painter: LabRingsPainter(cyan, purple)),
          LiquidGlassOrb(size: horizontal ? 310 : 255, accent: cyan),
          Positioned(left: 4, top: 8, child: chip('DRAG ME', color: mint)),
          Positioned(
              right: 2,
              bottom: 10,
              child: chip('SPRING / RIPPLE', color: purple))
        ]);
        return horizontal
            ? Row(children: [
                Expanded(flex: 6, child: copy),
                const SizedBox(width: 15),
                Expanded(flex: 4, child: art)
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                copy,
                const SizedBox(height: 18),
                Center(child: art)
              ]);
      }));
  Widget _metric(String number, String name) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: heading(26).copyWith(color: cyan)),
        Text(name, style: body(11))
      ]);
  Widget signature(bool wide) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _hero(wide),
        _divider('01 / SIGNATURE MOTION', 'See the physics. Feel the motion.',
            'Drag, press, hover and open the components. These are actual Flutter render paths, not video assets.'),
        grid([
          panel(
              '01 / PERSPECTIVE',
              'Prism card',
              'Tilt the surface. Light and depth follow your touch; release to spring home.',
              Center(
                  child: PrismCard(
                      width: 340,
                      height: 200,
                      accent: purple,
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.blur_on_rounded,
                                      color: Colors.white, size: 33),
                                  const Spacer(),
                                  Text('PRISM / 01',
                                      style: label(Colors.white70))
                                ]),
                                const Spacer(),
                                const Text('A new dimension.',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 25,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -.5)),
                                const SizedBox(height: 6),
                                const Text('Drag • Hover • Release',
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12))
                              ])))),
              accent: purple),
          panel(
              '02 / LIQUID GEOMETRY',
              'Liquid radial menu',
              'Open the central lens. Satellites stretch out on spring trajectories.',
              Column(children: [
                LiquidRadialMenu(size: 260, accent: mint, items: [
                  LiquidMenuItem(
                      icon: Icons.bolt_rounded,
                      label: 'Energy',
                      onPressed: () =>
                          setState(() => menuStatus = 'Energy selected')),
                  LiquidMenuItem(
                      icon: Icons.favorite_border,
                      label: 'Favorite',
                      onPressed: () =>
                          setState(() => menuStatus = 'Favorite selected')),
                  LiquidMenuItem(
                      icon: Icons.bookmark_border,
                      label: 'Save',
                      onPressed: () => setState(() => menuStatus = 'Saved')),
                  LiquidMenuItem(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onPressed: () =>
                          setState(() => menuStatus = 'Share selected'))
                ]),
                Text(menuStatus, style: body())
              ]),
              accent: mint),
          panel(
              '03 / ELASTIC INTERACTION',
              'Magnetic button',
              'Drag the pointer over it, press and watch the surface rebound.',
              Column(children: [
                const SizedBox(height: 14),
                MagneticButton(
                    accent: cyan,
                    onPressed: () => setState(() => launches++),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.bolt_rounded),
                      SizedBox(width: 10),
                      Text('Ignite motion')
                    ])),
                const SizedBox(height: 19),
                MotionCounter(
                    value: launches,
                    formatter: (v) => '$v interactions',
                    style: heading(22).copyWith(color: cyan))
              ]),
              accent: cyan),
          panel(
              '04 / SHAPE MORPH',
              'Liquid toggle & FAB',
              'Stretch the toggle thumb, then morph the floating action between states.',
              Column(children: [
                _rowText(
                    'Fluid switch',
                    toggled ? 'Active' : 'Paused',
                    LiquidToggle(
                        value: toggled,
                        onChanged: (v) => setState(() => toggled = v),
                        accent: mint)),
                const SizedBox(height: 18),
                Center(
                    child: MorphingFab(
                        expanded: fab,
                        onPressed: () => setState(() => fab = !fab),
                        label: 'Create motion',
                        accent: purple))
              ]),
              accent: purple),
          panel(
              '05 / GPU SHADER',
              'Chromatic lens',
              'Drag the optical simulation. A native fragment shader bends a procedural field and separates its colors.',
              const Center(child: ChromaticLens(size: 284)),
              accent: cyan),
          panel(
              '06 / MOTION LANGUAGE',
              'Physics and optical feedback',
              'Each effect is an independent, reusable widget; compose it into your own app.',
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _rowText('Spring-driven', 'MotionSpring presets',
                    Icon(Icons.bolt, color: mint)),
                const SizedBox(height: 16),
                _rowText('GPU-rendered', 'Custom fragment shader',
                    Icon(Icons.blur_on, color: purple)),
                const SizedBox(height: 16),
                _rowText('Accessible', 'Reduced-motion support',
                    Icon(Icons.accessibility_new, color: cyan)),
                const SizedBox(height: 18),
                MotionGlassButton(
                    onPressed: () => setState(() => tab = 1),
                    accent: purple,
                    child: const Text('Explore animated inputs'))
              ]),
              accent: mint),
        ]),
        _divider('02 / THE MOTION SYSTEM', 'Reusable by design',
            'Spring presets, directional animation, reduced-motion behavior and local state. No third-party animation engines.'),
        GlassSurface(
            radius: 23,
            tint: tile,
            child: Wrap(spacing: 22, runSpacing: 12, children: [
              _metric('SPRING', 'Physics simulation'),
              _metric('PATH', 'Custom geometry'),
              _metric('3D', 'Matrix perspective'),
              _metric('A11Y', 'Reduced motion')
            ]))
      ]);
  Widget inputs() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _divider('03 / FORM SYSTEM', 'Inputs that come alive.',
            'Build polished forms with native editing, custom focus blooms, and animated selection.'),
        grid([
          panel(
              'INPUT 01',
              'Focus & text',
              'Native editing, label transitions, focus glow and animated clear.',
              Column(children: [
                GlassTextInput(
                    controller: name,
                    label: 'Display name',
                    hint: 'Your name',
                    icon: Icons.person_outline,
                    accent: cyan),
                const SizedBox(height: 12),
                GlassTextInput(
                    controller: search,
                    label: 'Search',
                    hint: 'Find anything',
                    icon: Icons.search,
                    accent: purple),
                const SizedBox(height: 12),
                GlassTextInput(
                    controller: secret,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    accent: mint),
                const SizedBox(height: 12),
                GlassTextInput(
                    controller: message,
                    label: 'Notes',
                    hint: 'Write your thoughts',
                    maxLines: 3,
                    icon: Icons.edit_note,
                    accent: purple)
              ])),
          panel(
              'INPUT 02',
              'Select & choose',
              'Expandable selection field; animated radio, checkbox and tags.',
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                GlassSelect<String>(
                    options: const {
                      'Balanced': 'Balanced',
                      'Expressive': 'Expressive',
                      'Minimal': 'Minimal'
                    },
                    value: choiceValue,
                    label: 'Motion style',
                    onChanged: (v) => setState(() => choiceValue = v),
                    accent: purple),
                const SizedBox(height: 16),
                Wrap(runSpacing: 4, children: [
                  MotionRadio(
                      value: 'Studio',
                      groupValue: radio,
                      label: 'Studio',
                      onChanged: (v) => setState(() => radio = v)),
                  MotionRadio(
                      value: 'System',
                      groupValue: radio,
                      label: 'System',
                      onChanged: (v) => setState(() => radio = v))
                ]),
                MotionCheckbox(
                    value: checked,
                    label: 'Enable notifications',
                    onChanged: (v) => setState(() => checked = v),
                    accent: mint),
                const SizedBox(height: 12),
                Wrap(spacing: 7, runSpacing: 7, children: [
                  for (final t in ['Web', 'Mobile', 'Desktop', 'Tablet'])
                    MotionChoiceChip(
                        label: t,
                        selected: tags.contains(t),
                        onChanged: (v) =>
                            setState(() => v ? tags.add(t) : tags.remove(t)),
                        accent: purple)
                ])
              ]),
              accent: purple),
          panel(
              'INPUT 03',
              'Precision controls',
              'Continuous sliders, dual-handle range, number stepper and rating.',
              Column(children: [
                MotionSlider(
                    value: level,
                    onChanged: (v) => setState(() => level = v),
                    accent: cyan),
                const SizedBox(height: 18),
                MotionRangeSlider(
                    values: range,
                    onChanged: (v) => setState(() => range = v),
                    accent: purple),
                const SizedBox(height: 19),
                MotionStepper(
                    value: step,
                    onChanged: (v) => setState(() => step = v),
                    accent: cyan),
                const SizedBox(height: 12),
                MotionRating(
                    value: rating, onChanged: (v) => setState(() => rating = v))
              ]),
              accent: cyan),
          panel(
              'INPUT 04',
              'Dates, time & PIN',
              'Localized date and time pickers, native numeric editing and PIN progress.',
              Column(children: [
                Wrap(spacing: 9, runSpacing: 8, children: [
                  MotionDateField(
                      value: date,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2035),
                      onChanged: (v) => setState(() => date = v),
                      accent: mint),
                  MotionTimeField(
                      value: time,
                      onChanged: (v) => setState(() => time = v),
                      accent: mint)
                ]),
                const SizedBox(height: 17),
                MotionPinInput(controller: pin, length: 6, accent: purple),
                const SizedBox(height: 14),
                _rowText(
                    'Live validation',
                    'Spring-deforming switch',
                    LiquidToggle(
                        value: choice,
                        onChanged: (v) => setState(() => choice = v),
                        accent: mint))
              ]),
              accent: mint),
        ])
      ]);
  Widget feedback() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _divider('04 / FEEDBACK & TRANSITIONS', 'Every state tells a story.',
            'From loading and progress to overlays, page reveals, animated lists, and system feedback.'),
        grid([
          panel(
              'STATE 01',
              'Liquid progress & orbit',
              'Progress fills with a soft moving liquid edge. The loader orbits while active.',
              Column(children: [
                Row(children: [
                  Expanded(
                      child: LiquidProgress(value: progress, accent: mint)),
                  const SizedBox(width: 12),
                  Text('${(progress * 100).round()}%',
                      style: heading(18).copyWith(color: mint))
                ]),
                const SizedBox(height: 14),
                MotionGlassButton(
                    onPressed: () => setState(
                        () => progress = progress > .84 ? .12 : progress + .18),
                    child: const Text('Advance progress')),
                const SizedBox(height: 14),
                _rowText(
                    'Orbit loader',
                    loading ? 'Running' : 'Tap to animate',
                    GestureDetector(
                        onTap: () => setState(() => loading = !loading),
                        child: OrbitLoader(
                            active: loading, accent: cyan, size: 88)))
              ]),
              accent: mint),
          panel(
              'STATE 02',
              'Toast, sheet & page',
              'A spring toast, bottom-sheet lift and a circular iris page transition.',
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 9, runSpacing: 9, children: [
                  MotionGlassButton(
                      onPressed: () => setState(() => toast = !toast),
                      accent: mint,
                      child: const Text('Toggle toast')),
                  MotionGlassButton(
                      onPressed: () => showGlassMotionSheet<void>(
                          context: context,
                          builder: (c) =>
                              Column(mainAxisSize: MainAxisSize.min, children: [
                                Text('A glass sheet.',
                                    style: heading(26)
                                        .copyWith(color: Colors.white)),
                                const SizedBox(height: 13),
                                const Text(
                                    'SDK-native overlay with a spring entrance.',
                                    style: TextStyle(color: Colors.white70)),
                                const SizedBox(height: 18),
                                MagneticButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('Close sheet'))
                              ])),
                      accent: purple,
                      child: const Text('Open sheet')),
                  MotionGlassButton(
                      onPressed: () => Navigator.of(context).push(
                          IrisPageRoute<void>(
                              origin: Alignment.bottomRight,
                              reducedMotion: widget.reduced,
                              builder: (context) => Scaffold(
                                  backgroundColor: const Color(0xff101d36),
                                  body: Center(
                                      child: Padding(
                                          padding: const EdgeInsets.all(22),
                                          child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const LiquidGlassOrb(size: 200),
                                                const Text('Iris transition',
                                                    style: TextStyle(
                                                        fontSize: 35,
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w800)),
                                                const SizedBox(height: 20),
                                                MagneticButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text(
                                                        'Back to lab'))
                                              ])))))),
                      accent: cyan,
                      child: const Text('Reveal page'))
                ]),
                const SizedBox(height: 17),
                MotionToast(
                    visible: toast,
                    message: 'Motion successfully updated',
                    onDismiss: () => setState(() => toast = false),
                    accent: mint)
              ]),
              accent: purple),
          panel(
              'STATE 03',
              'Staggered entry',
              'Replay the cascading entrance of independent list items.',
              Column(children: [
                MotionStagger(replayKey: replay, children: [
                  for (var i = 0; i < 3; i++)
                    GlassSurface(
                        radius: 17,
                        blur: 0,
                        tint: purple.withAlpha(19),
                        child: Row(children: [
                          Icon(
                              [
                                Icons.bolt,
                                Icons.layers_outlined,
                                Icons.check_circle_outline
                              ][i],
                              color: purple),
                          const SizedBox(width: 12),
                          Text(['Motion stage', 'Render stage', 'Ready'][i])
                        ]))
                ]),
                const SizedBox(height: 13),
                MotionGlassButton(
                    onPressed: () => setState(() => replay++),
                    child: const Text('Replay sequence'))
              ]),
              accent: purple),
          panel(
              'STATE 04',
              'Swipeable list',
              'Swipe an item away; host owns the list and can restore it.',
              Column(children: [
                for (final i in notes)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: MotionSwipeTile(
                          id: i,
                          onDismissed: () => setState(() => notes.remove(i)),
                          child: Row(children: [
                            Icon(Icons.drag_indicator, color: quiet),
                            const SizedBox(width: 9),
                            Expanded(child: Text('Scene $i')),
                            Icon(Icons.arrow_back_ios_new_rounded,
                                size: 14, color: purple)
                          ]))),
                MotionGlassButton(
                    onPressed: () => setState(() {
                          notes.clear();
                          notes.addAll([1, 2, 3]);
                        }),
                    child: const Text('Restore scenes'))
              ]),
              accent: cyan),
        ])
      ]);
  Widget utilities() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _divider('05 / FOUNDATIONS', 'The everyday essentials.',
            'Recomposable glass surfaces and controlled navigation, with animation built in.'),
        grid([
          panel(
              'BASE 01',
              'Glass material',
              'Change blur radius on the same underlying layer.',
              Column(children: [
                SizedBox(
                    height: 105,
                    child: Stack(fit: StackFit.expand, children: [
                      DecoratedBox(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(19),
                              gradient: const LinearGradient(colors: [
                                Color(0xff6d6aff),
                                Color(0xff73ddd1),
                                Color(0xffaa6fff)
                              ]))),
                      const Positioned(
                          left: 18,
                          top: 22,
                          child: Icon(Icons.bubble_chart_rounded,
                              color: Colors.white70, size: 52)),
                      Center(
                          child: GlassSurface(
                              radius: 22,
                              blur: blur,
                              child: const Text('Glass layer',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700))))
                    ])),
                Slider(
                    value: blur,
                    min: 0,
                    max: 30,
                    onChanged: (v) => setState(() => blur = v))
              ])),
          panel(
              'BASE 02',
              'Navigation',
              'Compact glass dock and animated segmented control.',
              Column(children: [
                GlassDock(
                    items: const [
                      GlassDockItem(icon: Icons.home_outlined, label: 'Home'),
                      GlassDockItem(
                          icon: Icons.explore_outlined, label: 'Explore'),
                      GlassDockItem(
                          icon: Icons.settings_outlined, label: 'Settings')
                    ],
                    selectedIndex: dock,
                    onChanged: (v) => setState(() => dock = v),
                    accent: purple),
                const SizedBox(height: 16),
                GlassSegmentedControl<int>(
                    segments: const {
                      0: Text('Overview'),
                      1: Text('Design'),
                      2: Text('Motion')
                    },
                    value: segment,
                    onChanged: (v) => setState(() => segment = v),
                    accent: cyan)
              ])),
          panel(
              'BASE 03',
              'Disclosure & reveal',
              'Controlled expandable card, and replayable entrance.',
              Column(children: [
                ExpandableGlassCard(
                    title: const Text('More about motion'),
                    expanded: expanded,
                    onChanged: (v) => setState(() => expanded = v),
                    child: const Text(
                        'Motion communicates hierarchy and state. The caller owns business logic. SDK-only.')),
                const SizedBox(height: 16),
                MotionReveal(
                    replayKey: replay,
                    child: GlassSurface(
                        radius: 18,
                        child: const Text('Entrances can be replayed.'))),
                const SizedBox(height: 10),
                MotionGlassButton(
                    onPressed: () => setState(() => replay++),
                    child: const Text('Replay'))
              ])),
          panel(
              'BASE 04',
              'Simple controls',
              'Lightweight switch and press feedback where restraint is better.',
              Column(children: [
                _rowText(
                    'Switch',
                    'Controlled state',
                    GlassSwitch(
                        value: toggled,
                        onChanged: (v) => setState(() => toggled = v),
                        accent: mint)),
                const SizedBox(height: 14),
                MotionGlassButton(
                    onPressed: () => setState(() => launches++),
                    child: const Text('Press me')),
                const SizedBox(height: 12),
                MotionCounter(
                    value: launches, style: heading(30).copyWith(color: cyan))
              ])),
        ])
      ]);
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: bg,
      body: Stack(children: [
        Positioned.fill(
            child: IgnorePointer(
                child:
                    CustomPaint(painter: LabBackgroundPainter(widget.light)))),
        SafeArea(child: LayoutBuilder(builder: (context, viewport) {
          final wide = viewport.maxWidth > 820;
          return Column(children: [
            Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Padding(
                        padding: EdgeInsets.fromLTRB(
                            wide ? 30 : 14, 15, wide ? 30 : 14, 8),
                        child: Column(children: [
                          _header(wide),
                          const SizedBox(height: 13),
                          _nav()
                        ])))),
            Expanded(
                child: SingleChildScrollView(
                    key: ValueKey(tab),
                    child: Center(
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1240),
                            child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                    wide ? 30 : 14, 16, wide ? 30 : 14, 42),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (tab == 0)
                                        signature(wide)
                                      else if (tab == 1)
                                        inputs()
                                      else if (tab == 2)
                                        feedback()
                                      else
                                        utilities(),
                                      const SizedBox(height: 24),
                                      Text(
                                          'GLASS / MOTION LAB  ·  BUILT FROM FLUTTER & DART PRIMITIVES',
                                          style: label(quiet)
                                              .copyWith(fontSize: 9))
                                    ]))))))
          ]);
        }))
      ]));
}

class LabBackgroundPainter extends CustomPainter {
  const LabBackgroundPainter(this.light);
  final bool light;
  @override
  void paint(Canvas c, Size s) {
    final specs = [
      (
        Offset(s.width * .82, s.height * .23),
        s.width * .52,
        const Color(0xff754de5)
      ),
      (
        Offset(s.width * .1, s.height * .62),
        s.width * .48,
        const Color(0xff146c91)
      ),
      (
        Offset(s.width * .92, s.height * .88),
        s.width * .43,
        const Color(0xff284a94)
      )
    ];
    for (final (p, r, col) in specs) {
      final rect = Rect.fromCircle(center: p, radius: r);
      c.drawCircle(
          p,
          r,
          Paint()
            ..shader = RadialGradient(colors: [
              col.withAlpha(light ? 75 : 105),
              Colors.transparent
            ]).createShader(rect));
    }
    final paint = Paint()
      ..color = (light ? Colors.black : Colors.white).withAlpha(10)
      ..strokeWidth = 1;
    for (double x = 0; x < s.width; x += 42) {
      c.drawLine(Offset(x, 0), Offset(x, s.height), paint);
    }
    for (double y = 0; y < s.height; y += 42) {
      c.drawLine(Offset(0, y), Offset(s.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(LabBackgroundPainter o) => light != o.light;
}

class LabRingsPainter extends CustomPainter {
  LabRingsPainter(this.cyan, this.purple);
  final Color cyan, purple;
  @override
  void paint(Canvas c, Size s) {
    final p = s.center(Offset.zero);
    for (var i = 0; i < 4; i++) {
      final r = s.shortestSide * (.32 + i * .05);
      c.drawCircle(
          p,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .7
            ..color = cyan.withAlpha(22 + i * 8));
    }
    for (var i = 0; i < 54; i++) {
      final a = 2 * math.pi * i / 54;
      final r = s.shortestSide * .445;
      c.drawLine(
          p + Offset(math.cos(a), math.sin(a)) * r,
          p + Offset(math.cos(a), math.sin(a)) * (r + ((i % 6 == 0) ? 6 : 2)),
          Paint()..color = purple.withAlpha(i % 6 == 0 ? 100 : 35));
    }
  }

  @override
  bool shouldRepaint(LabRingsPainter o) => cyan != o.cyan || purple != o.purple;
}

import 'package:flutter/material.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';
import 'lab.dart';

void main() => runApp(const MotionLabApp());

class MotionGallery extends StatefulWidget {
  const MotionGallery({super.key});
  @override
  State<MotionGallery> createState() => _MotionGalleryState();
}

class _MotionGalleryState extends State<MotionGallery> {
  bool dark = true, reduced = false;
  @override
  Widget build(BuildContext context) {
    final brightness = dark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6BD6EF),
      brightness: brightness,
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Glass Motion Kit',
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations:
              reduced || MediaQuery.of(context).disableAnimations,
        ),
        child: child!,
      ),
      home: GalleryPage(
        dark: dark,
        reduced: reduced,
        onTheme: () => setState(() => dark = !dark),
        onMotion: () => setState(() => reduced = !reduced),
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.dark,
    required this.reduced,
    required this.onTheme,
    required this.onMotion,
  });
  final bool dark, reduced;
  final VoidCallback onTheme, onMotion;
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  int selected = 0, dock = 0, count = 128, replay = 0, presses = 0;
  bool expanded = true, switched = true;
  double blur = 20;
  Color get accent =>
      widget.dark ? const Color(0xFF86E5FF) : const Color(0xFF126D89);
  Color get text =>
      widget.dark ? const Color(0xFFF2F7FF) : const Color(0xFF152C46);
  Color get muted =>
      widget.dark ? const Color(0xFFB0BFDA) : const Color(0xFF455D76);
  TextStyle get title => TextStyle(
        fontSize: 24,
        color: text,
        fontWeight: FontWeight.w700,
        letterSpacing: -.9,
      );
  TextStyle get body => TextStyle(color: muted, height: 1.55, fontSize: 14);

  Widget tag(String text, {IconData? icon}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: accent.withAlpha(20),
          border: Border.all(color: accent.withAlpha(55)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: accent, size: 13),
              const SizedBox(width: 5),
            ],
            Text(
              text,
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: .25,
              ),
            ),
          ],
        ),
      );
  Widget panel(String id, String name, String description, Widget content) =>
      GlassSurface(
        radius: 26,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                tag(id),
                const Spacer(),
                Icon(Icons.code_rounded, color: muted, size: 18),
              ],
            ),
            const SizedBox(height: 16),
            Text(name, style: title),
            const SizedBox(height: 5),
            Text(description, style: body),
            const SizedBox(height: 22),
            content,
          ],
        ),
      );
  Widget stat(String amount, String label) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            amount,
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w700,
              fontSize: 25,
              letterSpacing: -1,
            ),
          ),
          Text(label, style: TextStyle(color: muted, fontSize: 12)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.dark
                      ? const [
                          Color(0xFF091323),
                          Color(0xFF143052),
                          Color(0xFF101B32),
                        ]
                      : const [
                          Color(0xFFE3F2FF),
                          Color(0xFFE1EBFD),
                          Color(0xFFF7E9FF),
                        ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: AuroraPainter(dark: widget.dark)),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final wide = viewport.maxWidth >= 820;
                final padding = wide ? 42.0 : 19.0;
                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padding, 24, padding, 38),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF4C91FF),
                                        Color(0xFF8BE9E5),
                                      ],
                                      begin: Alignment.bottomLeft,
                                      end: Alignment.topRight,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.blur_on_rounded,
                                    color: Color(0xFF0E2441),
                                    size: 27,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Glass Motion Kit',
                                        style: TextStyle(
                                          color: text,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -.4,
                                        ),
                                      ),
                                      Text(
                                        'FLUTTER WIDGET LIBRARY',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 10,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Toggle theme',
                                  onPressed: widget.onTheme,
                                  icon: Icon(
                                    widget.dark
                                        ? Icons.light_mode_outlined
                                        : Icons.dark_mode_outlined,
                                    color: text,
                                  ),
                                ),
                                IconButton(
                                  tooltip: widget.reduced
                                      ? 'Enable motion'
                                      : 'Reduce motion',
                                  onPressed: widget.onMotion,
                                  icon: Icon(
                                    widget.reduced
                                        ? Icons.motion_photos_off_outlined
                                        : Icons.motion_photos_on_outlined,
                                    color: text,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              child: GlassSurface(
                                radius: 36,
                                blur: 22,
                                padding: EdgeInsets.all(wide ? 34 : 24),
                                child:
                                    LayoutBuilder(builder: (context, limits) {
                                  final showArt = limits.maxWidth >= 660;
                                  final copy = Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [
                                          tag('v0.1.0',
                                              icon: Icons.auto_awesome),
                                          tag('SDK only'),
                                          tag('Motion-aware'),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        'Make interfaces\nfeel alive.',
                                        style: TextStyle(
                                          fontSize: wide ? 62 : 38,
                                          height: 1.04,
                                          letterSpacing: wide ? -3.5 : -1.8,
                                          fontWeight: FontWeight.w800,
                                          color: text,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 630,
                                        ),
                                        child: Text(
                                          'A collection of reusable glass surfaces and purposeful interactions. Beautiful motion, native Flutter primitives, no third-party runtime packages.',
                                          style: body.copyWith(
                                            fontSize: wide ? 17 : 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Wrap(
                                        spacing: 28,
                                        runSpacing: 14,
                                        children: [
                                          stat('08', 'Components'),
                                          stat('00', 'External packages'),
                                          stat('100%', 'Flutter & Dart'),
                                        ],
                                      ),
                                    ],
                                  );
                                  if (!showArt) return copy;
                                  return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(flex: 6, child: copy),
                                        const SizedBox(width: 20),
                                        Expanded(
                                            flex: 4,
                                            child: _HeroVisual(
                                                accent: accent,
                                                dark: widget.dark)),
                                      ]);
                                }),
                              ),
                            ),
                            const SizedBox(height: 30),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Playground',
                                    style: title.copyWith(fontSize: 29),
                                  ),
                                ),
                                tag(
                                  'Interactive',
                                  icon: Icons.touch_app_outlined,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try the controls. Switch the theme or reduce motion at any time.',
                              style: body,
                            ),
                            const SizedBox(height: 18),
                            LayoutBuilder(
                              builder: (context, box) {
                                final width = wide
                                    ? (box.maxWidth - 16) / 2
                                    : box.maxWidth;
                                return Wrap(
                                  spacing: 16,
                                  runSpacing: 16,
                                  children: [
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '01',
                                        'Glass surface',
                                        'Adjust the backdrop blur and watch the material respond.',
                                        Column(
                                          children: [
                                            SizedBox(
                                              height: 110,
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          18,
                                                        ),
                                                        gradient:
                                                            const LinearGradient(
                                                          colors: [
                                                            Color(
                                                              0xFF2B64ED,
                                                            ),
                                                            Color(
                                                              0xFF67DECE,
                                                            ),
                                                            Color(
                                                              0xFF9B52D1,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    left: 12,
                                                    top: 15,
                                                    child: Icon(
                                                      Icons
                                                          .bubble_chart_rounded,
                                                      size: 80,
                                                      color: Colors.white
                                                          .withAlpha(120),
                                                    ),
                                                  ),
                                                  Center(
                                                    child: GlassSurface(
                                                      blur: blur,
                                                      radius: 20,
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 24,
                                                        vertical: 14,
                                                      ),
                                                      child: const Text(
                                                        'Frosted glass',
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Text(
                                                  'Blur ${blur.round()}',
                                                  style: body,
                                                ),
                                                Expanded(
                                                  child: Slider(
                                                    value: blur,
                                                    min: 0,
                                                    max: 32,
                                                    onChanged: (v) => setState(
                                                      () => blur = v,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '02',
                                        'Motion button',
                                        'Responsive press feedback with glow, focus and hover.',
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Center(
                                              child: MotionGlassButton(
                                                accent: accent,
                                                onPressed: () =>
                                                    setState(() => presses++),
                                                label: 'Launch action',
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .rocket_launch_rounded,
                                                      color: accent,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      'Launch action',
                                                      style: TextStyle(
                                                        color: text,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 15),
                                            Center(
                                              child: Text(
                                                'Pressed $presses times',
                                                style: body,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Center(
                                              child: const MotionGlassButton(
                                                onPressed: null,
                                                child: Text('Disabled'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '03',
                                        'Expandable card',
                                        'Smoothly reveal meaningful content without a route change.',
                                        ExpandableGlassCard(
                                          title: const Text(
                                            'Release notes',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          leading: Icon(
                                            Icons.layers_outlined,
                                            color: accent,
                                          ),
                                          expanded: expanded,
                                          onChanged: (v) =>
                                              setState(() => expanded = v),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Divider(),
                                              Text(
                                                'Motion primitives, accessibility preferences and customizable glass surfaces, built using native Flutter APIs.',
                                                style: body,
                                              ),
                                              const SizedBox(height: 10),
                                              tag('Tap to collapse'),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '04',
                                        'Segmented control',
                                        'An animated selection indicator follows your choice.',
                                        Column(
                                          children: [
                                            GlassSegmentedControl<int>(
                                              segments: const {
                                                0: Text('Overview'),
                                                1: Text('Design'),
                                                2: Text('Motion'),
                                              },
                                              value: selected,
                                              accent: accent,
                                              onChanged: (v) =>
                                                  setState(() => selected = v),
                                            ),
                                            const SizedBox(height: 16),
                                            AnimatedSwitcher(
                                              duration: widget.reduced
                                                  ? Duration.zero
                                                  : const Duration(
                                                      milliseconds: 250,
                                                    ),
                                              child: Text(
                                                [
                                                  'Design for clarity.',
                                                  'Glass with restraint.',
                                                  'Motion with intention.',
                                                ][selected],
                                                key: ValueKey(selected),
                                                style: body.copyWith(
                                                  fontSize: 16,
                                                  color: text,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '05',
                                        'Motion reveal',
                                        'Replay an entrance with a controlled fade and translation.',
                                        Column(
                                          children: [
                                            MotionReveal(
                                              replayKey: replay,
                                              child: GlassSurface(
                                                blur: 8,
                                                radius: 18,
                                                padding: const EdgeInsets.all(
                                                  14,
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.insights_rounded,
                                                      size: 34,
                                                      color: accent,
                                                    ),
                                                    const SizedBox(width: 13),
                                                    Expanded(
                                                      child: Text(
                                                        'Clarity in motion',
                                                        style: TextStyle(
                                                          color: text,
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            MotionGlassButton(
                                              onPressed: () =>
                                                  setState(() => replay++),
                                              child: const Text(
                                                'Replay entrance',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '06',
                                        'Glass switch',
                                        'A tactile, controlled toggle with a directional thumb.',
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Live updates',
                                                    style: TextStyle(
                                                      color: text,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  Text(
                                                    switched
                                                        ? 'Enabled'
                                                        : 'Disabled',
                                                    style: body,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            GlassSwitch(
                                              value: switched,
                                              label: 'Live updates',
                                              onChanged: (v) =>
                                                  setState(() => switched = v),
                                              accent: accent,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '07',
                                        'Motion counter',
                                        'Animate numeric changes without managing an animation controller.',
                                        Row(
                                          children: [
                                            Expanded(
                                              child: MotionCounter(
                                                value: count,
                                                formatter: (v) => '$v ms',
                                                style: title.copyWith(
                                                  fontSize: 36,
                                                  color: accent,
                                                ),
                                              ),
                                            ),
                                            MotionGlassButton(
                                              onPressed: () => setState(
                                                () => count = count >= 512
                                                    ? 64
                                                    : count + 64,
                                              ),
                                              child: const Icon(
                                                Icons.add_rounded,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: width,
                                      child: panel(
                                        '08',
                                        'Glass dock',
                                        'A compact navigation control with animated selection.',
                                        Column(
                                          children: [
                                            GlassDock(
                                              items: const [
                                                GlassDockItem(
                                                  icon: Icons.home_outlined,
                                                  label: 'Home',
                                                ),
                                                GlassDockItem(
                                                  icon: Icons.explore_outlined,
                                                  label: 'Explore',
                                                ),
                                                GlassDockItem(
                                                  icon: Icons.settings_outlined,
                                                  label: 'Settings',
                                                ),
                                              ],
                                              selectedIndex: dock,
                                              onChanged: (v) =>
                                                  setState(() => dock = v),
                                              accent: accent,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              'Selected: ${[
                                                'Home',
                                                'Explore',
                                                'Settings'
                                              ][dock]}',
                                              style: body,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 25),
                            GlassSurface(
                              blur: 8,
                              radius: 18,
                              child: Row(
                                children: [
                                  Icon(Icons.verified_outlined, color: accent),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Built with Flutter and Dart only. Each component is reusable, controlled by the host app, and respects reduced motion.',
                                      style: body,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'GLASS MOTION KIT  /  COMPONENT PLAYGROUND',
                              style: TextStyle(
                                color: muted,
                                letterSpacing: 1.6,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Decorative, static gradients: no images, external assets or animation loops.
class AuroraPainter extends CustomPainter {
  const AuroraPainter({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final max = size.width > size.height ? size.width : size.height;
    for (final (center, fraction, color) in [
      (
        Offset(size.width * .82, size.height * .18),
        .38,
        const Color(0xFF477BFF),
      ),
      (
        Offset(size.width * .18, size.height * .50),
        .28,
        const Color(0xFF49E6C7),
      ),
      (
        Offset(size.width * .92, size.height * .83),
        .31,
        const Color(0xFF9E6EF2),
      ),
    ]) {
      final radius = max * fraction;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withAlpha(dark ? 100 : 80), color.withAlpha(0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(AuroraPainter oldDelegate) => dark != oldDelegate.dark;
}

/// A code-drawn glass study, demonstrating surfaces against layered color.
class _HeroVisual extends StatelessWidget {
  const _HeroVisual({required this.accent, required this.dark});
  final Color accent;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 290,
        child: Stack(alignment: Alignment.center, children: [
          Container(
              width: 252,
              height: 252,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    accent.withAlpha(100),
                    const Color(0xFF376BD5).withAlpha(60),
                    Colors.transparent
                  ]))),
          Transform.rotate(
              angle: -.43,
              child: Container(
                  width: 182,
                  height: 245,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(56),
                      gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF74D9F3),
                            Color(0xFF455BCB),
                            Color(0xFF9073D9)
                          ]),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF4C83FF).withAlpha(72),
                            blurRadius: 38,
                            spreadRadius: 4)
                      ]))),
          Transform.rotate(
              angle: .32,
              child: GlassSurface(
                  radius: 43,
                  blur: 26,
                  padding: const EdgeInsets.all(22),
                  tint: const Color(0x46C2E9FF),
                  borderColor: const Color(0xA8FFFFFF),
                  child: SizedBox(
                      width: 124,
                      height: 165,
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.blur_on_rounded,
                                size: 44, color: Colors.white),
                            const Text('GLASS',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.4)),
                            Container(
                                height: 4,
                                width: 88,
                                decoration: BoxDecoration(
                                    color: Colors.white54,
                                    borderRadius: BorderRadius.circular(4))),
                            Container(
                                height: 4,
                                width: 57,
                                decoration: BoxDecoration(
                                    color: Colors.white38,
                                    borderRadius: BorderRadius.circular(4))),
                          ])))),
          Positioned(
              right: 0,
              bottom: 18,
              child: GlassSurface(
                  radius: 17,
                  blur: 15,
                  tint:
                      dark ? const Color(0xD01C365B) : const Color(0xD8EDF8FF),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.animation, color: accent, size: 20),
                    const SizedBox(width: 8),
                    Text('Native motion',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12))
                  ]))),
          Positioned(
              left: 0,
              top: 17,
              child: GlassSurface(
                  radius: 16,
                  blur: 10,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Text('08 WIDGETS',
                      style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700)))),
        ]));
  }
}

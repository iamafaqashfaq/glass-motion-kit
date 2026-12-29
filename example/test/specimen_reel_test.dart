import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

// An actual Flutter-engine specimen stage used only to capture reusable widgets
// at generous sizes for the README. No pre-rendered animation or fake UI.
final key = GlobalKey();
final directory = Platform.environment['MOTION_REEL_DIR'];
const cyan = Color(0xff91e5ff),
    violet = Color(0xffb2a1ff),
    mint = Color(0xff82edc5);
Future<void> frame(WidgetTester t, String file) async {
  if (directory == null) return;
  await t.runAsync(() async {
    final b = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final im = await b.toImage(pixelRatio: 1);
    try {
      final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
      await File('$directory/$file.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      im.dispose();
    }
  });
}

Future<void> seq(WidgetTester t, String prefix, int count, int ms) async {
  for (var i = 0; i < count; i++) {
    await t.pump(Duration(milliseconds: ms));
    await frame(t, '$prefix-${i.toString().padLeft(2, '0')}');
  }
}

Future<void> stage(WidgetTester t,
    {required String index,
    required String title,
    required String desc,
    required String api,
    required Widget child,
    Color accent = cyan}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(1080, 640);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(RepaintBoundary(
      key: key,
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
              textTheme:
                  ThemeData.dark().textTheme.apply(fontFamily: 'sans-serif')),
          home: Scaffold(
              body: DecoratedBox(
                  decoration: const BoxDecoration(
                      gradient: RadialGradient(
                          center: Alignment(.55, -.2),
                          radius: 1.15,
                          colors: [
                        Color(0xff302353),
                        Color(0xff10182c),
                        Color(0xff080b16)
                      ])),
                  child: Padding(
                      padding: const EdgeInsets.all(42),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Text('GLASS / MOTION LAB',
                                  style: TextStyle(
                                      color: accent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2)),
                              const Spacer(),
                              const Text('NATIVE FLUTTER  ·  ORIGINAL WIDGETS',
                                  style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 11,
                                      letterSpacing: 1.6))
                            ]),
                            const SizedBox(height: 27),
                            Expanded(
                                child: Row(children: [
                              Expanded(
                                  flex: 4,
                                  child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(index,
                                            style: TextStyle(
                                                color: accent,
                                                fontSize: 13,
                                                letterSpacing: 2.2,
                                                fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 16),
                                        Text(title,
                                            style: const TextStyle(
                                                fontSize: 43,
                                                height: 1.07,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: -1.7,
                                                color: Color(0xfff4f6ff))),
                                        const SizedBox(height: 15),
                                        Text(desc,
                                            style: const TextStyle(
                                                color: Color(0xffaebada),
                                                fontSize: 17,
                                                height: 1.5)),
                                        const SizedBox(height: 22),
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 13, vertical: 10),
                                            decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                                color: accent.withAlpha(20),
                                                border: Border.all(
                                                    color:
                                                        accent.withAlpha(90))),
                                            child: Text(api,
                                                style: TextStyle(
                                                    color: accent,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 14)))
                                      ])),
                              const SizedBox(width: 24),
                              Expanded(flex: 6, child: Center(child: child))
                            ])),
                            const Text(
                                'ACTUAL FLUTTER ENGINE RENDER  /  NO EXTERNAL ANIMATION LIBRARIES',
                                style: TextStyle(
                                    letterSpacing: 1.5,
                                    color: Colors.white38,
                                    fontSize: 10))
                          ])))))));
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root == null) return;
    final path = '$root/bin/cache/artifacts/material_fonts';
    for (final (family, names) in [
      (
        'sans-serif',
        [
          'Roboto-Regular.ttf',
          'Roboto-Medium.ttf',
          'Roboto-Bold.ttf',
          'Roboto-Black.ttf'
        ]
      ),
      ('MaterialIcons', ['MaterialIcons-Regular.otf'])
    ]) {
      final l = FontLoader(family);
      for (final name in names) {
        final f = File('$path/$name');
        if (await f.exists())
          l.addFont(f.readAsBytes().then((v) => ByteData.sublistView(v)));
      }
      await l.load();
    }
  });
  testWidgets('orb specimen drag, spring and wave', (t) async {
    await stage(t,
        index: '01 / SOFT-BODY GEOMETRY',
        title: 'Liquid\nglass orb',
        desc:
            'Parametric deformation follows your finger. Spring physics pulls the lens home; taps trigger expanding optical waves.',
        api: 'LiquidGlassOrb()',
        child: const LiquidGlassOrb(size: 435));
    await frame(t, 'spec-orb-still');
    final f = find.byType(LiquidGlassOrb);
    final g = await t.startGesture(t.getCenter(f));
    for (var i = 0; i < 11; i++) {
      await g.moveBy(const Offset(10, -7));
      await t.pump(const Duration(milliseconds: 32));
      await frame(t, 'spec-orb-drag-${i.toString().padLeft(2, '0')}');
    }
    await g.up();
    await seq(t, 'spec-orb-recoil', 24, 36);
    await t.pumpAndSettle();
    await t.tap(f);
    await seq(t, 'spec-orb-ripple', 24, 40);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('radial specimen liquid geometry', (t) async {
    await stage(t,
        index: '02 / SPRING ORBIT',
        title: 'Liquid\nradial menu',
        desc:
            'The core splits into orbiting action buttons. Cubic bridges and path unions morph the geometry as it opens and closes.',
        api: 'LiquidRadialMenu(items: …)',
        accent: mint,
        child: LiquidRadialMenu(size: 455, accent: mint, items: [
          LiquidMenuItem(
              icon: Icons.bolt_rounded, label: 'Energy', onPressed: () {}),
          LiquidMenuItem(
              icon: Icons.favorite_border, label: 'Favorite', onPressed: () {}),
          LiquidMenuItem(
              icon: Icons.bookmark_border, label: 'Save', onPressed: () {}),
          LiquidMenuItem(
              icon: Icons.share_outlined, label: 'Share', onPressed: () {})
        ]));
    await frame(t, 'spec-menu-still');
    final tap = find.descendant(
        of: find.byType(LiquidRadialMenu),
        matching: find.byIcon(Icons.add_rounded));
    await t.tap(tap);
    await seq(t, 'spec-menu-open', 30, 27);
    await t.pumpAndSettle();
    await frame(t, 'spec-menu-final');
    await t.tap(tap);
    await seq(t, 'spec-menu-close', 30, 27);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('prism specimen perspective motion', (t) async {
    await stage(t,
        index: '03 / PERSPECTIVE DEPTH',
        title: 'Prism\ncard',
        desc:
            'Pointer-driven 3D perspective and specular shading. Release and watch the tilted physical surface spring back.',
        api: 'PrismCard(child: …)',
        accent: violet,
        child: PrismCard(
            width: 455,
            height: 290,
            accent: violet,
            child: Padding(
                padding: const EdgeInsets.all(29),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.blur_on,
                            color: Colors.white, size: 43),
                        const Spacer(),
                        const Text('PRISM 03',
                            style: TextStyle(
                                color: Colors.white70,
                                letterSpacing: 3,
                                fontSize: 12))
                      ]),
                      const Spacer(),
                      const Text('Depth is dynamic.',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      const Text('SPRING AND SPECULAR',
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              letterSpacing: 1.8))
                    ]))));
    await frame(t, 'spec-prism-still');
    final f = find.byType(PrismCard);
    final g = await t.startGesture(t.getCenter(f));
    for (var i = 0; i < 12; i++) {
      await g.moveBy(const Offset(13, -7));
      await t.pump(const Duration(milliseconds: 36));
      await frame(t, 'spec-prism-drag-${i.toString().padLeft(2, '0')}');
    }
    await g.up();
    await seq(t, 'spec-prism-recoil', 24, 36);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('shader specimen native optical warp', (t) async {
    bool? ready;
    await stage(t,
        index: '04 / RUNTIME EFFECT',
        title: 'Chromatic\nlens',
        desc:
            'Native GLSL fragment shader distorts a procedural pattern, separates color channels and blooms at the edge.',
        api: 'ChromaticLens()',
        accent: violet,
        child: ChromaticLens(size: 435, onShaderReady: (v) => ready = v));
    for (var i = 0; i < 20 && ready == null; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump();
    }
    expect(ready, true);
    await t.pumpAndSettle();
    await frame(t, 'spec-lens-still');
    final f = find.byType(ChromaticLens);
    final g = await t.startGesture(t.getCenter(f));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(8, -6));
      await t.pump(const Duration(milliseconds: 35));
      await frame(t, 'spec-lens-drag-${i.toString().padLeft(2, '0')}');
    }
    await g.up();
    await seq(t, 'spec-lens-recoil', 24, 36);
    await t.pumpAndSettle();
    await t.tap(f);
    await seq(t, 'spec-lens-pulse', 25, 40);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}

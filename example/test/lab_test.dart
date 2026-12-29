import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_gallery/lab.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

final boundary = GlobalKey();
final captureDir = Platform.environment['MOTION_LAB_CAPTURE_DIR'];
Future<void> shot(WidgetTester t, String name, {double ratio = 1}) async {
  if (captureDir == null) return;
  await t.runAsync(() async {
    final b =
        boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final im = await b.toImage(pixelRatio: ratio);
    try {
      final data = await im.toByteData(format: ui.ImageByteFormat.png);
      await File('$captureDir/$name.png')
          .writeAsBytes(data!.buffer.asUint8List());
    } finally {
      im.dispose();
    }
  });
}

Future<void> animation(WidgetTester t, String name,
    {int n = 18, int ms = 39}) async {
  for (var i = 0; i < n; i++) {
    await t.pump(Duration(milliseconds: ms));
    await shot(t, '$name-${i.toString().padLeft(2, '0')}', ratio: .65);
  }
  await t.pumpAndSettle();
}

Future<void> mount(WidgetTester t, Size size) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t
      .pumpWidget(RepaintBoundary(key: boundary, child: const MotionLabApp()));
  await t.pumpAndSettle();
}

Future<void> openTab(WidgetTester t, String name) async {
  await t.tap(find.text(name).first);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root != null) {
      final dir = '$root/bin/cache/artifacts/material_fonts';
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
          final f = File('$dir/$name');
          if (await f.exists())
            l.addFont(f.readAsBytes().then((v) => ByteData.sublistView(v)));
        }
        await l.load();
      }
    }
  });
  testWidgets('desktop lab real animation captures and all sections run',
      (t) async {
    await mount(t, const Size(1440, 1000));
    await shot(t, 'lab-hero');
    final orb = find.byType(LiquidGlassOrb).first;
    final gesture = await t.startGesture(t.getCenter(orb));
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(6, -4));
      await t.pump(const Duration(milliseconds: 30));
      await shot(t, 'orb-drag-${i.toString().padLeft(2, '0')}', ratio: .65);
    }
    await gesture.up();
    await animation(t, 'orb-return', n: 24);
    await t.tap(orb);
    await animation(t, 'orb-ripple', n: 24, ms: 40);
    await t.ensureVisible(find.byType(PrismCard));
    await t.pumpAndSettle();
    await shot(t, 'lab-signature');
    final prism = find.byType(PrismCard);
    final drag = await t.startGesture(t.getCenter(prism));
    for (var i = 0; i < 9; i++) {
      await drag.moveBy(const Offset(10, -5));
      await t.pump(const Duration(milliseconds: 35));
      await shot(t, 'prism-drag-${i.toString().padLeft(2, '0')}', ratio: .65);
    }
    await drag.up();
    await animation(t, 'prism-return', n: 22);
    await t.ensureVisible(find.byType(LiquidRadialMenu));
    await t.pumpAndSettle();
    await shot(t, 'menu-closed');
    await t.tap(find.descendant(
        of: find.byType(LiquidRadialMenu),
        matching: find.byIcon(Icons.add_rounded)));
    await animation(t, 'menu-open', n: 26);
    await shot(t, 'menu-open-final');
    await t.tap(find.byTooltip('Energy'));
    await t.pumpAndSettle();
    expect(find.text('Energy selected'), findsOneWidget);
    await t.ensureVisible(find.byType(MagneticButton));
    await t.pumpAndSettle();
    final button = find.text('Ignite motion');
    final press = await t.startGesture(t.getCenter(button));
    await t.pump(const Duration(milliseconds: 110));
    await shot(t, 'magnetic-pressed');
    await press.up();
    await animation(t, 'magnetic-release', n: 18);
    expect(find.text('1 interactions'), findsOneWidget);
    await t.ensureVisible(find.byType(LiquidToggle));
    await t.pumpAndSettle();
    await t.tap(find.byType(LiquidToggle));
    await animation(t, 'toggle', n: 17);
    await t.tap(find.byType(MorphingFab));
    await animation(t, 'fab', n: 17);
    await shot(t, 'signature-bottom');
    await t.ensureVisible(find.byType(ChromaticLens));
    await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pumpAndSettle();
    await shot(t, 'lab-shader-card');
    await openTab(t, 'Inputs');
    await shot(t, 'lab-inputs');
    await t.enterText(find.byType(TextField).first, 'Nova');
    await t.pumpAndSettle();
    expect(find.text('Nova'), findsOneWidget);
    await shot(t, 'input-focus');
    await t.ensureVisible(find.byType(GlassSelect<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('Balanced'));
    await animation(t, 'select', n: 14);
    await t.tap(find.text('Expressive'));
    await t.pumpAndSettle();
    expect(find.text('Expressive'), findsOneWidget);
    await t.ensureVisible(find.byType(MotionStepper));
    await t.pumpAndSettle();
    await shot(t, 'lab-inputs-bottom');
    await t.ensureVisible(find.byType(MotionRating));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('5 stars'));
    await animation(t, 'rating', n: 10);
    await t.ensureVisible(find.byType(MotionSlider));
    await t.pumpAndSettle();
    await t.drag(find.byType(Slider).first, const Offset(85, 0));
    await animation(t, 'slider', n: 10);
    await openTab(t, 'Feedback');
    await shot(t, 'lab-feedback');
    await t.tap(find.text('Advance progress'));
    await animation(t, 'progress', n: 22);
    await t.tap(find.text('Toggle toast'));
    await animation(t, 'toast', n: 16);
    await shot(t, 'feedback-toast');
    await t.tap(find.text('Open sheet'));
    await animation(t, 'sheet', n: 20);
    await shot(t, 'feedback-sheet');
    await t.tap(find.text('Close sheet'));
    await t.pumpAndSettle();
    await t.tap(find.text('Reveal page'));
    await animation(t, 'iris', n: 20);
    await t.tap(find.text('Back to lab'));
    await t.pumpAndSettle();
    await openTab(t, 'Utilities');
    await shot(t, 'lab-utilities');
    await t.tap(find.byTooltip('Toggle theme'));
    await t.pumpAndSettle();
    await openTab(t, 'Motion');
    await shot(t, 'lab-light');
    expect(t.takeException(), isNull);
  });
  testWidgets('mobile lab sections fit 390px and reduced motion', (t) async {
    await mount(t, const Size(390, 844));
    await shot(t, 'lab-mobile');
    await t.tap(find.byTooltip('Reduce motion'));
    await t.pumpAndSettle();
    await openTab(t, 'Inputs');
    await shot(t, 'lab-mobile-inputs');
    await t.ensureVisible(find.byType(MotionRating));
    await t.pumpAndSettle();
    await openTab(t, 'Feedback');
    await t.ensureVisible(find.byType(MotionStagger));
    await t.pumpAndSettle();
    await openTab(t, 'Utilities');
    expect(t.takeException(), isNull);
  });
}

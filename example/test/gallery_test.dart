import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';
import 'package:glass_motion_gallery/main.dart';

final _boundary = GlobalKey();
final _assets = Platform.environment['GLASS_CAPTURE_DIR'];

Future<void> capture(WidgetTester tester, String filename) async {
  if (_assets == null) return;
  await tester.runAsync(() async {
    final boundary =
        _boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_assets/$filename').writeAsBytes(data!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

Future<void> captureMotion(WidgetTester tester, String prefix,
    {int frames = 12, int millis = 32}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(Duration(milliseconds: millis));
    await capture(tester, '$prefix-${i.toString().padLeft(2, '0')}.png');
  }
  await tester.pumpAndSettle();
}

Future<void> mount(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
      RepaintBoundary(key: _boundary, child: const MotionGallery()));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    // Use the SDK's regular Material font for genuine engine captures rather than
    // the default square Ahem test font. No fonts are added to the runtime app.
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root != null) {
      final dir = '$root/bin/cache/artifacts/material_fonts';
      final loader = FontLoader('sans-serif');
      for (final suffix in ['Regular', 'Medium', 'Bold', 'Black']) {
        final f = File('$dir/Roboto-$suffix.ttf');
        if (await f.exists())
          loader.addFont(f.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await loader.load();
      final iconFont = File('$dir/MaterialIcons-Regular.otf');
      if (await iconFont.exists()) {
        final icons = FontLoader('MaterialIcons');
        icons.addFont(
            iconFont.readAsBytes().then((b) => ByteData.sublistView(b)));
        await icons.load();
      }
    }
  });
  testWidgets(
      'desktop gallery runs all controls and captures true engine frames',
      (tester) async {
    await mount(tester, const Size(1440, 1000));
    expect(find.text('Make interfaces\nfeel alive.'), findsOneWidget);
    await capture(tester, 'gallery-dark.png');
    await tester.ensureVisible(find.text('Motion button'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Launch action'));
    await tester.pumpAndSettle();
    expect(find.text('Pressed 1 times'), findsOneWidget);
    await tester.ensureVisible(find.text('Segmented control'));
    await tester.pumpAndSettle();
    await capture(tester, 'segment-before.png');
    await tester.tap(find.text('Design'));
    await captureMotion(tester, 'segment');
    expect(find.text('Glass with restraint.'), findsOneWidget);
    await capture(tester, 'gallery-components.png');
    await tester.ensureVisible(find.text('Release notes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Release notes'));
    await tester.pumpAndSettle();
    expect(find.text('Tap to collapse'), findsNothing);
    // Capture true animation states from the actual app for the animation GIF.
    await tester.tap(find.text('Release notes'));
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 28));
      await capture(tester, 'expand-${i.toString().padLeft(2, '0')}.png');
    }
    await tester.pumpAndSettle();
    expect(find.text('Tap to collapse'), findsOneWidget);
    await tester.ensureVisible(find.byType(GlassSwitch));
    await tester.pumpAndSettle();
    await capture(tester, 'switch-before.png');
    await tester.tap(find.byType(GlassSwitch));
    await captureMotion(tester, 'switch', frames: 10);
    expect(find.text('Disabled'), findsWidgets);
    await tester.ensureVisible(find.byType(MotionCounter));
    await tester.pumpAndSettle();
    await capture(tester, 'counter-before.png');
    await tester.tap(find.byIcon(Icons.add_rounded));
    await captureMotion(tester, 'counter', frames: 14, millis: 46);
    expect(find.text('192 ms'), findsOneWidget);
    await tester.ensureVisible(find.text('Explore'));
    await tester.pumpAndSettle();
    await capture(tester, 'dock-before.png');
    await tester.tap(find.text('Explore'));
    await captureMotion(tester, 'dock', frames: 10);
    expect(find.text('Selected: Explore'), findsOneWidget);
    await tester.ensureVisible(find.text('Replay entrance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay entrance'));
    await captureMotion(tester, 'reveal', frames: 14, millis: 40);
    await tester.ensureVisible(find.text('Glass dock'));
    await tester.pumpAndSettle();
    await capture(tester, 'gallery-bottom.png');
    await tester.ensureVisible(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    await capture(tester, 'gallery-light.png');
    await tester.tap(find.byTooltip('Reduce motion'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Enable motion'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('390px mobile gallery renders and scrolls without overflow',
      (tester) async {
    await mount(tester, const Size(390, 844));
    await capture(tester, 'gallery-mobile.png');
    await tester.ensureVisible(find.text('Glass dock'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Selected: Home'), findsOneWidget);
  });
}

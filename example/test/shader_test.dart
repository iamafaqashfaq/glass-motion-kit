import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

void main() {
  testWidgets('native shader compiles and responds to gesture', (t) async {
    bool? ready;
    final key = GlobalKey();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(500, 500);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            backgroundColor: const Color(0xff080b16),
            body: Center(
                child: RepaintBoundary(
                    key: key,
                    child: ChromaticLens(
                        size: 400, onShaderReady: (v) => ready = v))))));
    for (var i = 0; i < 20 && ready == null; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 70)));
      await t.pump();
    }
    expect(ready, true,
        reason: 'Runtime shader should load from the package asset');
    await t.pumpAndSettle();
    Future<void> save(String file) async {
      final dir = Platform.environment['MOTION_LAB_CAPTURE_DIR'];
      if (dir == null) return;
      await t.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final im = await b.toImage(pixelRatio: 1);
        try {
          final bytes = await im.toByteData(format: ui.ImageByteFormat.png);
          await File('$dir/$file.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
        } finally {
          im.dispose();
        }
      });
    }

    await save('lens-still');
    final drag = await t.startGesture(t.getCenter(find.byType(ChromaticLens)));
    for (var i = 0; i < 9; i++) {
      await drag.moveBy(const Offset(5, -4));
      await t.pump(const Duration(milliseconds: 35));
      await save('lens-drag-${i.toString().padLeft(2, '0')}');
    }
    await drag.up();
    for (var i = 0; i < 24; i++) {
      await t.pump(const Duration(milliseconds: 35));
      await save('lens-spring-${i.toString().padLeft(2, '0')}');
    }
    await t.pumpAndSettle();
    await t.tap(find.byType(ChromaticLens));
    for (var i = 0; i < 24; i++) {
      await t.pump(const Duration(milliseconds: 40));
      await save('lens-pulse-${i.toString().padLeft(2, '0')}');
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

Widget wrap(
  Widget body, {
  bool reduced = false,
  TextDirection direction = TextDirection.ltr,
}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(child: SizedBox(width: 320, child: body)),
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    'GlassSurface clips its backdrop, renders child and allows no blur',
    (tester) async {
      await tester.pumpWidget(wrap(const GlassSurface(child: Text('Glass'))));
      expect(find.text('Glass'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.pumpWidget(
        wrap(const GlassSurface(blur: 0, child: Text('Opaque'))),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    },
  );
  testWidgets('MotionGlassButton invokes tap once', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      wrap(
        MotionGlassButton(onPressed: () => presses++, child: const Text('Tap')),
      ),
    );
    await tester.tap(find.text('Tap'));
    await tester.pumpAndSettle();
    expect(presses, 1);
  });
  testWidgets('Disabled button does not invoke callbacks', (tester) async {
    await tester.pumpWidget(
      wrap(const MotionGlassButton(onPressed: null, child: Text('Disabled'))),
    );
    await tester.tap(find.text('Disabled'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byType(MotionGlassButton),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
  });
  testWidgets('Motion button supports keyboard activation', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      wrap(
        MotionGlassButton(onPressed: () => presses++, child: const Text('Tap')),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(presses, 1);
  });
  testWidgets('Expandable card expands and collapses controlled content', (
    tester,
  ) async {
    var expanded = false;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (_, setState) => ExpandableGlassCard(
            title: const Text('Title'),
            child: const Text('Details'),
            expanded: expanded,
            onChanged: (v) => setState(() => expanded = v),
          ),
        ),
      ),
    );
    expect(find.text('Details'), findsNothing);
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
  });
  testWidgets('Segment control selection updates and supports RTL', (
    tester,
  ) async {
    var value = 0;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (_, setState) => GlassSegmentedControl<int>(
            segments: const {0: Text('One'), 1: Text('Two')},
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
        direction: TextDirection.rtl,
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(value, 1);
    expect(
      tester
          .widget<AnimatedPositionedDirectional>(
            find.byType(AnimatedPositionedDirectional),
          )
          .start,
      greaterThan(0),
    );
  });
  testWidgets('MotionReveal completes and reduced-motion removes animation', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const MotionReveal(child: Text('Reveal'))));
    final op = find.descendant(
      of: find.byType(MotionReveal),
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(op).opacity, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(op).opacity, 1);
    await tester.pumpWidget(
      wrap(const MotionReveal(child: Text('Reveal')), reduced: true),
    );
    expect(op, findsNothing);
  });
  testWidgets('Switch toggles controlled state and handles disabled callback', (
    tester,
  ) async {
    var enabled = false;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (_, setState) => GlassSwitch(
            value: enabled,
            onChanged: (v) => setState(() => enabled = v),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(GlassSwitch));
    await tester.pumpAndSettle();
    expect(enabled, true);
    await tester.pumpWidget(
      wrap(const GlassSwitch(value: true, onChanged: null)),
    );
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byType(GlassSwitch),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
  });
  testWidgets(
    'MotionCounter animates from previous value and formats the result',
    (tester) async {
      Widget counter(int value) =>
          wrap(MotionCounter(value: value, formatter: (i) => '$i ms'));
      await tester.pumpWidget(counter(100));
      expect(find.text('100 ms'), findsOneWidget);
      await tester.pumpWidget(counter(200));
      await tester.pump(const Duration(milliseconds: 120));
      expect(find.text('200 ms'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('200 ms'), findsOneWidget);
    },
  );
  testWidgets('Dock selection emits index', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (_, setState) => GlassDock(
            items: const [
              GlassDockItem(icon: Icons.home, label: 'Home'),
              GlassDockItem(icon: Icons.settings, label: 'Settings'),
            ],
            selectedIndex: index,
            onChanged: (v) => setState(() => index = v),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(index, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Reduced motion disables implicit control animations', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(GlassSwitch(value: true, onChanged: (_) {}), reduced: true),
    );
    expect(
      tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
      Duration.zero,
    );
    expect(
      tester.widget<AnimatedContainer>(find.byType(AnimatedContainer)).duration,
      Duration.zero,
    );
  });
}

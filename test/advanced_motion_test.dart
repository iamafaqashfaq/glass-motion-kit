import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_motion_kit/glass_motion_kit.dart';

Widget wrap(Widget child, {bool reduced = false}) => MaterialApp(
    home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child:
            Scaffold(body: Center(child: SizedBox(width: 340, child: child)))));
void main() {
  testWidgets('orb drag deforms and spring settles', (t) async {
    var taps = 0;
    await t
        .pumpWidget(wrap(Center(child: LiquidGlassOrb(onTap: () => taps++))));
    await t.drag(find.byType(LiquidGlassOrb), const Offset(80, -45));
    await t.pumpAndSettle();
    await t.tap(find.byType(LiquidGlassOrb));
    await t.pumpAndSettle();
    expect(taps, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets('radial satellites open and dispatch selected action', (t) async {
    var chosen = 0;
    await t.pumpWidget(wrap(Center(
        child: LiquidRadialMenu(items: [
      LiquidMenuItem(
          icon: Icons.bolt, label: 'Energy', onPressed: () => chosen = 1),
      LiquidMenuItem(
          icon: Icons.favorite, label: 'Favorite', onPressed: () => chosen = 2)
    ]))));
    await t.tap(find.descendant(
        of: find.byType(LiquidRadialMenu),
        matching: find.byIcon(Icons.add_rounded)));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.bolt));
    await t.pumpAndSettle();
    expect(chosen, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets('prism supports pointer drag and spring reset', (t) async {
    await t
        .pumpWidget(wrap(Center(child: PrismCard(child: const Text('Prism')))));
    await t.drag(find.byType(PrismCard), const Offset(50, 20));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('magnetic button dispatches once', (t) async {
    var presses = 0;
    await t.pumpWidget(wrap(Center(
        child: MagneticButton(
            onPressed: () => presses++, child: const Text('Press')))));
    await t.tap(find.text('Press'));
    await t.pumpAndSettle();
    expect(presses, 1);
  });
  testWidgets('liquid toggle and checkbox invoke controlled state', (t) async {
    var a = false, b = false;
    await t.pumpWidget(wrap(StatefulBuilder(
        builder: (c, set) => Column(mainAxisSize: MainAxisSize.min, children: [
              LiquidToggle(value: a, onChanged: (v) => set(() => a = v)),
              MotionCheckbox(
                  value: b, onChanged: (v) => set(() => b = v), label: 'Accept')
            ]))));
    await t.tap(find.byType(LiquidToggle));
    await t.pumpAndSettle();
    await t.tap(find.text('Accept'));
    await t.pumpAndSettle();
    expect(a, true);
    expect(b, true);
  });
  testWidgets('native text input supports edit and clear', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await t.pumpWidget(wrap(GlassTextInput(controller: c, label: 'Name')));
    await t.enterText(find.byType(TextField), 'A');
    await t.pumpAndSettle();
    expect(c.text, 'A');
    await t.tap(find.byTooltip('Clear Name'));
    await t.pumpAndSettle();
    expect(c.text, isEmpty);
  });
  testWidgets('animated select opens and emits value', (t) async {
    var selected = 'a';
    await t.pumpWidget(wrap(StatefulBuilder(
        builder: (c, set) => GlassSelect(
            options: const {'a': 'Alpha', 'b': 'Beta'},
            value: selected,
            onChanged: (v) => set(() => selected = v)))));
    await t.tap(find.text('Alpha'));
    await t.pumpAndSettle();
    await t.tap(find.text('Beta'));
    await t.pumpAndSettle();
    expect(selected, 'b');
  });
  testWidgets('PIN input filters digits and completes', (t) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    String? complete;
    await t.pumpWidget(wrap(MotionPinInput(
        controller: c, length: 4, onCompleted: (v) => complete = v)));
    await t.enterText(find.byType(TextField), '1a2345');
    await t.pumpAndSettle();
    expect(c.text, '1234');
    expect(complete, '1234');
  });
  testWidgets('rating and stepper update controlled values', (t) async {
    var stars = 1, step = 1;
    await t.pumpWidget(wrap(StatefulBuilder(
        builder: (c, set) => Column(mainAxisSize: MainAxisSize.min, children: [
              MotionRating(
                  value: stars, onChanged: (v) => set(() => stars = v)),
              MotionStepper(value: step, onChanged: (v) => set(() => step = v))
            ]))));
    await t.tap(find.byTooltip('4 stars'));
    await t.pumpAndSettle();
    expect(stars, 4);
    await t.tap(find.byIcon(Icons.add_rounded));
    await t.pumpAndSettle();
    expect(step, 2);
  });
  testWidgets('toast enters and leaves without opacity errors', (t) async {
    var visible = false;
    await t.pumpWidget(wrap(StatefulBuilder(
        builder: (c, set) => Column(mainAxisSize: MainAxisSize.min, children: [
              TextButton(
                  onPressed: () => set(() => visible = !visible),
                  child: const Text('Toggle')),
              MotionToast(visible: visible, message: 'Done')
            ]))));
    await t.tap(find.text('Toggle'));
    await t.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    await t.tap(find.text('Toggle'));
    await t.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('reduced motion stops orbital loader', (t) async {
    await t.pumpWidget(wrap(const OrbitLoader(), reduced: true));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('iris page navigates and reverses', (t) async {
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (c) => Scaffold(
                body: TextButton(
                    onPressed: () => Navigator.push(
                        c,
                        IrisPageRoute<void>(
                            builder: (c) => Scaffold(
                                body: TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('Back'))))),
                    child: const Text('Reveal'))))));
    await t.tap(find.text('Reveal'));
    await t.pumpAndSettle();
    expect(find.text('Back'), findsOneWidget);
    await t.tap(find.text('Back'));
    await t.pumpAndSettle();
    expect(find.text('Reveal'), findsOneWidget);
  });
}

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<double> scaleOf(WidgetTester tester) async =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

  Future<void> pump(WidgetTester tester, {bool enabled = true}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: AppPressable(
              enabled: enabled,
              child: const ColoredBox(
                key: Key('target'),
                color: Colors.red,
                child: SizedBox(width: 100, height: 100),
              ),
            ),
          ),
        ),
      );

  testWidgets('lifts slightly on hover and settles back on exit', (
    tester,
  ) async {
    await pump(tester);
    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(find.byKey(const Key('target'))));
    await tester.pump();
    expect(await scaleOf(tester), greaterThan(1));

    await mouse.moveTo(const Offset(2000, 2000));
    await tester.pump();
    expect(await scaleOf(tester), 1);
  });

  testWidgets('shrinks while pressed and restores on release', (tester) async {
    await pump(tester);
    final TestGesture touch = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('target'))),
    );
    await tester.pump();
    expect(await scaleOf(tester), lessThan(1));

    await touch.up();
    await tester.pump();
    expect(await scaleOf(tester), 1);
  });

  testWidgets('a disabled surface gives no feedback', (tester) async {
    await pump(tester, enabled: false);
    final TestGesture touch = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('target'))),
    );
    await tester.pump();
    expect(await scaleOf(tester), 1);
    await touch.up();
  });

  testWidgets('a drag is a scroll, so the shrink is released', (tester) async {
    await pump(tester);
    final TestGesture touch = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('target'))),
    );
    await tester.pump();
    expect(await scaleOf(tester), lessThan(1));

    await touch.moveBy(const Offset(0, 60));
    await tester.pump();
    expect(await scaleOf(tester), 1);
    await touch.up();
  });
}

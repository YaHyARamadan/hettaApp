import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/widgets/app_hold_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_localized.dart';

void main() {
  Future<List<int>> pumpButton(WidgetTester tester) async {
    final List<int> taken = [];
    await pumpLocalized(
      tester,
      Scaffold(
        body: Center(
          child: AppHoldButton(
            label: 'Hold to take',
            hint: 'Keep holding',
            holdFor: const Duration(milliseconds: 400),
            onConfirmed: () => taken.add(1),
          ),
        ),
      ),
    );
    return taken;
  }

  testWidgets('holding the button long enough takes the order', (
    tester,
  ) async {
    final List<int> taken = await pumpButton(tester);

    final TestGesture press = await tester.startGesture(
      tester.getCenter(find.text('Hold to take')),
    );
    // The first frame starts the fill; the next ones run it to the end.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(taken, isEmpty);
    await tester.pump(const Duration(milliseconds: 250));
    await press.up();
    await tester.pumpAndSettle();

    expect(taken, [1]);
  });

  testWidgets('a quick tap takes nothing and says to keep holding', (
    tester,
  ) async {
    final List<int> taken = await pumpButton(tester);

    await tester.tap(find.text('Hold to take'));
    await tester.pumpAndSettle();

    expect(taken, isEmpty);
    expect(find.text('Keep holding'), findsOneWidget);
  });

  testWidgets('screen readers take it with one activation', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final List<int> taken = await pumpButton(tester);

    tester.semantics.tap(find.semantics.byLabel('Hold to take'));
    await tester.pumpAndSettle();

    expect(taken, [1]);
    semantics.dispose();
  });
}

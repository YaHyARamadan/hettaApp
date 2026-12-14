import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/widgets/app_radio_indicator.dart';
import 'package:hetta/features/payment/presentation/payment/payment_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_localized.dart';
import 'payment_cubit_test.dart';

bool _isSelected(WidgetTester tester, String title) {
  final Finder tile = find.ancestor(
    of: find.text(title),
    matching: find.byType(Row),
  );
  final Finder radio = find.descendant(
    of: tile.first,
    matching: find.byType(AppRadioIndicator),
  );
  return tester.widget<AppRadioIndicator>(radio).selected;
}

void main() {
  testWidgets('shows the methods and moves the selection on tap', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      PaymentScreen(cubit: buildPaymentCubit(FakePaymentRepository())),
    );

    expect(find.bySemanticsLabel(RegExp('Choose Your Payment Method')), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);
    expect(find.text('Visa / Mastercard'), findsOneWidget);
    // Adding a card needs a payment provider, so the row is not offered yet.
    expect(find.text('Add New Card'), findsNothing);
    expect(find.text('Confirm Payment'), findsOneWidget);
    expect(_isSelected(tester, 'Cash on Delivery'), isTrue);

    await tester.tap(find.text('Visa / Mastercard'));
    await tester.pumpAndSettle();

    expect(_isSelected(tester, 'Visa / Mastercard'), isTrue);
    expect(_isSelected(tester, 'Cash on Delivery'), isFalse);
  });
}

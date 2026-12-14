import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_dependencies.dart';

/// Waits for the mock data sources' delays, then for animations to finish.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 900));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureTestDependencies(signedIn: true);
  });

  tearDown(getIt.reset);

  Future<void> openBurger(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);
    // The burger is on sale and popular; the first card is under "Deals".
    final Finder burger = find.text('Classic Burger').first;
    await tester.ensureVisible(burger);
    await tester.pumpAndSettle();
    await tester.tap(burger);
    await _settle(tester);
  }

  testWidgets('product page: size and add-ons change the price', (
    tester,
  ) async {
    await openBurger(tester);

    expect(find.text('Add to Cart · EGP 120'), findsOneWidget);

    await tester.tap(find.text('Large'));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart · EGP 140'), findsOneWidget);

    // The add-ons are below the fold of the product page.
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extra Cheese'));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart · EGP 155'), findsOneWidget);
  });

  testWidgets('a note on the product goes with it to the cart', (tester) async {
    await openBurger(tester);
    final Finder note = find.byType(TextField);
    await tester.ensureVisible(note);
    await tester.pumpAndSettle();
    await tester.enterText(note, 'No onions');
    await tester.pump();
    await tester.tap(find.textContaining('Add to Cart'));
    await _settle(tester);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('View Cart').first);
    await _settle(tester);
    expect(find.text('Classic Burger'), findsOneWidget);
    expect(find.text('No onions'), findsOneWidget);
  });

  testWidgets('add to cart, check out and reach the confirmation', (
    tester,
  ) async {
    await openBurger(tester);
    await tester.tap(find.textContaining('Add to Cart'));
    await _settle(tester);

    // Back on home (still scrolled down), bring the header back into view:
    // its cart icon counts the item.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);

    await tester.tap(find.byTooltip('View Cart').first);
    await _settle(tester);
    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('Classic Burger'), findsOneWidget);

    await tester.tap(find.text('Proceed to Checkout'));
    await _settle(tester);
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);

    await tester.tap(find.text('Place Order'));
    await _settle(tester);

    expect(find.text('Order Placed!'), findsOneWidget);
    expect(find.textContaining('#12345'), findsOneWidget);
  });

  testWidgets('an empty cart offers a way back to the menu', (tester) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);

    await tester.tap(find.byTooltip('View Cart').first);
    await _settle(tester);

    expect(find.textContaining('Your cart is empty'), findsOneWidget);
    expect(find.text('Browse Items'), findsOneWidget);
  });
}

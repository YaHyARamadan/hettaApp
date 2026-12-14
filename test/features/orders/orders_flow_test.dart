import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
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

  Future<void> openOrders(WidgetTester tester) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);
    await tester.tap(find.text('Orders').last);
    await _settle(tester);
  }

  testWidgets('the orders tab lists orders and filters them by status', (
    tester,
  ) async {
    await openOrders(tester);

    expect(find.text('Order #12345'), findsOneWidget);
    expect(find.text('Order #12344'), findsOneWidget);

    // The pills scroll sideways; the last one may start off screen.
    await tester.ensureVisible(find.widgetWithText(AppFilterPill, 'Delivered'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppFilterPill, 'Delivered'));
    await tester.pumpAndSettle();

    expect(find.text('Order #12345'), findsOneWidget);
    expect(find.text('Order #12344'), findsNothing);
  });

  testWidgets('a delivered order opens its details and can be reordered', (
    tester,
  ) async {
    await openOrders(tester);
    await tester.tap(find.text('Order #12345'));
    await _settle(tester);

    expect(find.text('Items (2)'), findsOneWidget);
    expect(find.text('Classic Burger'), findsOneWidget);
    expect(find.text('Reorder'), findsOneWidget);
    expect(find.text('Rate Order'), findsOneWidget);

    await tester.tap(find.text('Reorder'));
    await _settle(tester);

    // The products are in the cart, which opens.
    expect(find.text('Your Cart'), findsOneWidget);
    expect(find.text('Classic Burger'), findsOneWidget);
  });

  testWidgets('an order on its way shows its tracking on the same page', (
    tester,
  ) async {
    await openOrders(tester);
    await tester.tap(find.text('Order #12344'));
    await _settle(tester);

    expect(find.text('Order progress'), findsOneWidget);
    expect(find.text('Track Order'), findsNothing);
    expect(find.text('Rate Order'), findsNothing);
  });
}

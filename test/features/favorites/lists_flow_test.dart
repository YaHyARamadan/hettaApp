import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/memory_secure_storage.dart';

/// Waits for the mock data sources' delays, then for animations to finish.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 900));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureDependencies(
      showSplash: false,
      hasAccessToken: true,
      secureStorage: MemorySecureStorage(),
    );
  });

  tearDown(getIt.reset);

  /// Opens a row of the profile menu, scrolling it clear of the nav bar.
  Future<void> openFromProfile(WidgetTester tester, String row) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);
    await tester.tap(find.text('Profile').last);
    await _settle(tester);
    await tester.drag(find.byType(ListView).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text(row));
    await _settle(tester);
  }

  testWidgets('favorites lists the saved products', (tester) async {
    await openFromProfile(tester, 'Favorites');

    expect(find.text('Your favorite items all in one place'), findsOneWidget);
    expect(find.text('Classic Burger'), findsOneWidget);
    expect(find.text('Margherita Pizza'), findsOneWidget);
  });

  testWidgets('offers lists the current offers', (tester) async {
    await openFromProfile(tester, 'Offers');

    expect(find.text("Don't miss out!"), findsOneWidget);
    expect(find.text('Up to 50% OFF'), findsOneWidget);
    expect(find.text('Buy 1 Get 1 Free'), findsOneWidget);
  });

  testWidgets('notifications show their text and how long ago', (tester) async {
    await openFromProfile(tester, 'Notifications');

    expect(find.text('Special Offer!'), findsOneWidget);
    expect(find.text('2h ago'), findsOneWidget);
    expect(find.text('Your order is on the way!'), findsOneWidget);
  });

  testWidgets('the heart on a product page removes a saved favorite', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);
    // "Popular now" is below the fold, so scroll to it first.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic Burger'));
    await _settle(tester);

    // The burger is one of the seeded favorites, so its heart starts filled.
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Removed from favorites'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
  });
}

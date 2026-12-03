import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_dependencies.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'locale': 'en'});
    await configureTestDependencies(showSplash: true);
  });

  tearDown(getIt.reset);

  testWidgets('shows the brand, then hands over to onboarding', (tester) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.text('HETTA'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    // A new user has not seen onboarding yet.
    expect(find.text('Skip'), findsOneWidget);
  });
}

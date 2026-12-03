import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/memory_secure_storage.dart';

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

  Future<void> openEditProfile(WidgetTester tester) async {
    await tester.pumpWidget(const HettaApp());
    await _settle(tester);
    await tester.tap(find.text('Profile').last);
    await _settle(tester);
    await tester.tap(find.text('Edit Profile'));
    await _settle(tester);
  }

  testWidgets('saving a new name updates the profile card', (tester) async {
    await openEditProfile(tester);

    expect(find.text('Save Changes'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Full Name'), 'Nada');
    await tester.tap(find.text('Save Changes'));
    await _settle(tester);

    // Back on the profile, which reloaded with the new name.
    expect(find.text('Nada'), findsOneWidget);
    expect(find.text('Yahya Ramadan'), findsNothing);
  });

  testWidgets('an empty name shows an error and stays on the form', (
    tester,
  ) async {
    await openEditProfile(tester);

    await tester.enterText(find.widgetWithText(TextField, 'Full Name'), '');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });
}

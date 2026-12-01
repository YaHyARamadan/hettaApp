import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/memory_secure_storage.dart';

void main() {
  late MemorySecureStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    storage = MemorySecureStorage()
      ..accessToken = 'access'
      ..refreshToken = 'refresh';
    await configureDependencies(hasAccessToken: true, secureStorage: storage);
  });

  tearDown(getIt.reset);

  testWidgets('Log Out clears the session and returns to login', (
    tester,
  ) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pump(const Duration(milliseconds: 650));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    final Finder logOut = find.text('Log Out');
    await tester.ensureVisible(logOut);
    await tester.tap(logOut);
    await tester.pumpAndSettle();

    expect(getIt<AuthSession>().isSignedIn, false);
    expect(storage.accessToken, isNull);
    expect(find.text('Welcome to Hetta'), findsOneWidget);
  });
}

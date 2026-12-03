import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/app.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _MemorySecureStorage extends SecureStorage {
  String? _accessToken;
  String? _refreshToken;

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<void> setAccessToken(String token) async => _accessToken = token;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> setRefreshToken(String token) async => _refreshToken = token;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    await configureDependencies(
      showSplash: false,
      hasAccessToken: false,
      secureStorage: _MemorySecureStorage(),
    );
  });

  tearDown(getIt.reset);

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(const HettaApp());
    await tester.pumpAndSettle();
  }

  Future<void> tapLogin(WidgetTester tester) async {
    final Finder button = find.text('Log in');
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  testWidgets('invalid email shows the email error', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tapLogin(tester);
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('empty password shows the password error', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).first, 'test@hetta.com');
    await tapLogin(tester);
    await tester.pump();

    expect(find.text('Enter your password').last, findsOneWidget);
  });

  testWidgets('valid form calls login and reaches home', (tester) async {
    await pumpLogin(tester);

    await tester.enterText(find.byType(TextFormField).first, 'test@hetta.com');
    await tester.enterText(find.byType(TextFormField).last, '123456');
    await tapLogin(tester);
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pump();

    expect(find.text('Enter OTP'), findsOneWidget);
    expect(find.byType(Pinput), findsOneWidget);
    final Finder otpEditor = find.descendant(
      of: find.byType(Pinput),
      matching: find.byType(EditableText),
    );
    await tester.enterText(otpEditor.first, '7878');
    final Finder verifyButton = find.text('Verify');
    await tester.ensureVisible(verifyButton);
    await tester.tap(verifyButton);
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(find.text('HETTA'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/auth/auth_session.dart';

import '../../helpers/memory_secure_storage.dart';

void main() {
  test('starts in the state it was created with', () {
    expect(AuthSession(MemorySecureStorage(), signedIn: true).isSignedIn, true);
    expect(
      AuthSession(MemorySecureStorage(), signedIn: false).isSignedIn,
      false,
    );
  });

  test('markSignedIn flips the state and notifies listeners', () {
    final session = AuthSession(MemorySecureStorage(), signedIn: false);
    int notifications = 0;
    session.addListener(() => notifications++);

    session.markSignedIn();

    expect(session.isSignedIn, true);
    expect(notifications, 1);
  });

  test('signOut clears both tokens and notifies listeners', () async {
    final storage = MemorySecureStorage()
      ..accessToken = 'access'
      ..refreshToken = 'refresh';
    final session = AuthSession(storage, signedIn: true);
    int notifications = 0;
    session.addListener(() => notifications++);

    await session.signOut();

    expect(session.isSignedIn, false);
    expect(storage.accessToken, isNull);
    expect(storage.refreshToken, isNull);
    expect(notifications, 1);
  });
}

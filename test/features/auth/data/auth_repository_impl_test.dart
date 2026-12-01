import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:hetta/features/auth/data/repositories/auth_repository_impl.dart';

import '../../../helpers/memory_secure_storage.dart';

void main() {
  late MemorySecureStorage storage;
  late AuthSession session;
  late AuthRepositoryImpl repository;

  setUp(() {
    storage = MemorySecureStorage();
    session = AuthSession(storage, signedIn: false);
    repository = AuthRepositoryImpl(
      const AuthMockDataSource(),
      storage,
      session,
    );
  });

  test('login does not start a session before the OTP step', () async {
    final result = await repository.login(
      email: 'test@hetta.com',
      password: '123456',
    );

    expect(result.isRight(), true);
    expect(storage.accessToken, isNull);
    expect(session.isSignedIn, false);
  });

  test('verifyOtp saves the tokens and signs the session in', () async {
    final result = await repository.verifyOtp(
      email: 'test@hetta.com',
      code: '7878',
    );

    expect(result.isRight(), true);
    expect(storage.accessToken, 'mock-verified-access-token');
    expect(storage.refreshToken, 'mock-verified-refresh-token');
    expect(session.isSignedIn, true);
  });

  test('a wrong OTP leaves the session signed out', () async {
    final result = await repository.verifyOtp(
      email: 'test@hetta.com',
      code: '0000',
    );

    expect(result.isLeft(), true);
    expect(session.isSignedIn, false);
  });

  test('logout clears the tokens and signs the session out', () async {
    await repository.verifyOtp(email: 'test@hetta.com', code: '7878');

    await repository.logout();

    expect(storage.accessToken, isNull);
    expect(session.isSignedIn, false);
  });
}

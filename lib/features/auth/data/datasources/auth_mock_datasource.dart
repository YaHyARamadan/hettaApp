import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/models/login_response_model.dart';
import 'package:hetta/features/auth/data/models/user_model.dart';

/// Test credentials: test@hetta.com / 123456 succeeds; offline@hetta.com and
/// error@hetta.com exercise network and server failures respectively.
final class AuthMockDataSource implements AuthRemoteDataSource {
  const AuthMockDataSource();

  @override
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));

    if (email == 'test@hetta.com' && password == '123456') {
      return const LoginResponseModel(
        accessToken: 'mock-access-token',
        refreshToken: 'mock-refresh-token',
        user: UserModel(
          id: 'mock-user-id',
          name: 'Hetta User',
          email: 'test@hetta.com',
        ),
      );
    }
    if (email == 'offline@hetta.com') {
      throw const NetworkException('Mock network error.');
    }
    if (email == 'error@hetta.com') {
      throw const ServerException('Mock server error.');
    }
    throw const UnauthorizedException('Mock credentials are invalid.');
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (email == 'offline@hetta.com') {
      throw const NetworkException('Mock network error.');
    }
    if (email == 'error@hetta.com') {
      throw const ServerException('Mock server error.');
    }
  }

  @override
  Future<LoginResponseModel> verifyOtp({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (code != '7878') {
      throw const UnauthorizedException('Mock verification code is invalid.');
    }

    return LoginResponseModel(
      accessToken: 'mock-verified-access-token',
      refreshToken: 'mock-verified-refresh-token',
      user: UserModel(id: 'mock-user-id', name: 'Hetta User', email: email),
    );
  }

  @override
  Future<void> resendOtp({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    if (email == 'offline@hetta.com') {
      throw const NetworkException('Mock network error.');
    }
  }
}

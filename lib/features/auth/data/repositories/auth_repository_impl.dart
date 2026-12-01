import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/models/login_response_model.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(
    this._dataSource,
    this._secureStorage,
    this._session,
  );

  final AuthRemoteDataSource _dataSource;
  final SecureStorage _secureStorage;
  final AuthSession _session;

  /// Checks the credentials only. The session starts after [verifyOtp], so a
  /// user who leaves on the OTP screen isn't signed in on the next launch.
  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) => guardRequest(() async {
    final response = await _dataSource.login(email: email, password: password);
    return response.user.toEntity();
  });

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) => guardRequest(() async {
    await _dataSource.register(name: name, email: email, password: password);
    return unit;
  });

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) => guardRequest(() async {
    final response = await _dataSource.verifyOtp(email: email, code: code);
    return _startSession(response);
  });

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) =>
      guardRequest(() async {
        await _dataSource.resendOtp(email: email);
        return unit;
      });

  @override
  Future<void> logout() => _session.signOut();

  Future<User> _startSession(LoginResponseModel response) async {
    await _secureStorage.setAccessToken(response.accessToken);
    await _secureStorage.setRefreshToken(response.refreshToken);
    _session.markSignedIn();
    return response.user.toEntity();
  }
}

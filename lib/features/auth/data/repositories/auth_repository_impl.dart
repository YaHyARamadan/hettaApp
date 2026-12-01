import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/models/login_response_model.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource, this._secureStorage);

  final AuthRemoteDataSource _dataSource;
  final SecureStorage _secureStorage;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) => guardRequest(() async {
    final response = await _dataSource.login(email: email, password: password);
    return _saveSession(response);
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
    return _saveSession(response);
  });

  Future<User> _saveSession(LoginResponseModel response) async {
    await _secureStorage.setAccessToken(response.accessToken);
    await _secureStorage.setRefreshToken(response.refreshToken);
    return response.user.toEntity();
  }
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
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
  }) async {
    try {
      final response = await _dataSource.login(
        email: email,
        password: password,
      );
      await _secureStorage.setAccessToken(response.accessToken);
      await _secureStorage.setRefreshToken(response.refreshToken);
      return Right(response.user.toEntity());
    } on AppException catch (exception) {
      return Left(exception.toFailure());
    } on FormatException catch (exception) {
      return Left(ServerFailure(exception.message));
    } catch (exception) {
      return Left(ServerFailure(exception.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      await _dataSource.register(name: name, email: email, password: password);
      return const Right(unit);
    } on AppException catch (exception) {
      return Left(exception.toFailure());
    } on FormatException catch (exception) {
      return Left(ServerFailure(exception.message));
    } catch (exception) {
      return Left(ServerFailure(exception.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dataSource.verifyOtp(email: email, code: code);
      await _secureStorage.setAccessToken(response.accessToken);
      await _secureStorage.setRefreshToken(response.refreshToken);
      return Right(response.user.toEntity());
    } on AppException catch (exception) {
      return Left(exception.toFailure());
    } on FormatException catch (exception) {
      return Left(ServerFailure(exception.message));
    } catch (exception) {
      return Left(ServerFailure(exception.toString()));
    }
  }
}

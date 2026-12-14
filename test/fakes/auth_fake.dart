import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';

/// A test double for [AuthRepository].
///
/// test@hetta.com / 123456 logs in; offline@hetta.com and error@hetta.com
/// fail like a network and a server error. The code 787878 verifies. Login
/// does not start the session, the verified code does, so the OTP step can be
/// exercised.
final class FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async =>
      const Right(unit);

  FakeAuthRepository(this._session);

  final AuthSession _session;

  static const String validCode = '787878';

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (email == 'offline@hetta.com') {
      return const Left(NetworkFailure('offline'));
    }
    if (email == 'error@hetta.com') return const Left(ServerFailure('error'));
    if (email == 'test@hetta.com' && password == '123456') {
      return const Right(
        User(id: 'test-user', name: 'Test User', email: 'test@hetta.com'),
      );
    }
    return const Left(UnauthorizedFailure('invalid credentials'));
  }

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (email == 'offline@hetta.com') {
      return const Left(NetworkFailure('offline'));
    }
    if (email == 'error@hetta.com') return const Left(ServerFailure('error'));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (code != validCode) {
      return const Left(UnauthorizedFailure('invalid code'));
    }
    _session.markSignedIn();
    return Right(User(id: 'test-user', name: 'Test User', email: email));
  }

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (email == 'offline@hetta.com') {
      return const Left(NetworkFailure('offline'));
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> changePassword(String newPassword) async =>
      const Right(unit);

  /// The role the server gives on the next [refreshAccount]; null keeps it.
  String? roleOnServer;

  @override
  Future<void> refreshAccount() async {
    final String? role = roleOnServer;
    if (role != null) _session.setRole(role);
  }

  @override
  Future<void> logout() async => _session.markSignedOut();
}

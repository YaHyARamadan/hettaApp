import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  });

  /// Sends a new verification code to [email].
  Future<Either<Failure, Unit>> resendOtp({required String email});

  /// Sets a new password for the signed-in user.
  Future<Either<Failure, Unit>> changePassword(String newPassword);

  /// Emails [email] a link that opens the app to choose a new password.
  Future<Either<Failure, Unit>> requestPasswordReset(String email);

  /// Reads the account again from the server (its role and status), so a
  /// role changed meanwhile, such as an approved rider application, moves
  /// the app to the right pages.
  Future<void> refreshAccount();

  /// Ends the session.
  Future<void> logout();
}

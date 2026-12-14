import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_state.dart';

final class _Repository implements AuthRepository {
  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async =>
      const Right(unit);

  _Repository(this.result);

  final Either<Failure, Unit> result;
  String? lastPassword;

  @override
  Future<Either<Failure, Unit>> changePassword(String newPassword) async {
    lastPassword = newPassword;
    return result;
  }

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<void> refreshAccount() async {}
}

ChangePasswordCubit _cubit(_Repository repository) =>
    ChangePasswordCubit(ChangePasswordUseCase(repository));

void main() {
  test('a short password is refused before anything is sent', () async {
    final repository = _Repository(const Right(unit));
    final cubit = _cubit(repository);
    addTearDown(cubit.close);

    await cubit.submit('12345', '12345');

    expect(cubit.state.problem, PasswordProblem.tooShort);
    expect(repository.lastPassword, isNull);
  });

  test('two different passwords are refused', () async {
    final repository = _Repository(const Right(unit));
    final cubit = _cubit(repository);
    addTearDown(cubit.close);

    await cubit.submit('123456', '654321');

    expect(cubit.state.problem, PasswordProblem.mismatch);
    expect(repository.lastPassword, isNull);
  });

  test('a good password is sent and the sheet is done', () async {
    final repository = _Repository(const Right(unit));
    final cubit = _cubit(repository);
    addTearDown(cubit.close);

    await cubit.submit('s3cret-pass', 's3cret-pass');

    expect(repository.lastPassword, 's3cret-pass');
    expect(cubit.state.done, isTrue);
  });

  test('a rejected password keeps the sheet open with the failure', () async {
    final cubit = _cubit(_Repository(const Left(ServerFailure('weak'))));
    addTearDown(cubit.close);

    await cubit.submit('123456', '123456');

    expect(cubit.state.done, isFalse);
    expect(cubit.state.failure, isA<ServerFailure>());
  });
}

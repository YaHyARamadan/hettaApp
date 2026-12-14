import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/login_usecase.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_state.dart';

final class _FakeRepository implements AuthRepository {
  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async =>
      const Right(unit);

  _FakeRepository(this.result);

  final Either<Failure, User> result;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) async => result;

  @override
  Future<Either<Failure, Unit>> register({
    required String name,
    required String email,
    required String password,
  }) async => const Right(unit);

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String code,
  }) async => result;

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) async =>
      const Right(unit);

  @override
  Future<Either<Failure, Unit>> changePassword(String newPassword) async =>
      const Right(unit);

  @override
  Future<void> logout() async {}

  @override
  Future<void> refreshAccount() async {}
}

void main() {
  const User user = User(id: '1', name: 'Test User', email: 'test@hetta.com');

  test('emits loading then success', () async {
    final LoginCubit cubit = LoginCubit(
      LoginUseCase(_FakeRepository(const Right(user))),
    );
    addTearDown(cubit.close);

    final Future<void> expectation = expectLater(
      cubit.stream,
      emitsInOrder([const LoginLoading(), const LoginSuccess(user)]),
    );
    await cubit.login(email: user.email, password: '123456');
    await expectation;
  });

  test('emits loading then unauthorized failure', () async {
    const UnauthorizedFailure failure = UnauthorizedFailure('invalid');
    final LoginCubit cubit = LoginCubit(
      LoginUseCase(_FakeRepository(const Left(failure))),
    );
    addTearDown(cubit.close);

    final Future<void> expectation = expectLater(
      cubit.stream,
      emitsInOrder([const LoginLoading(), const LoginFailureState(failure)]),
    );
    await cubit.login(email: 'wrong@hetta.com', password: 'bad');
    await expectation;
  });

  test('closing the cubit while the request runs does not throw', () async {
    final cubit = LoginCubit(LoginUseCase(_FakeRepository(const Right(user))));

    final Future<void> pending = cubit.login(
      email: 'test@hetta.com',
      password: '123456',
    );
    await cubit.close();

    // Without the isClosed guard this emits on a closed cubit and throws.
    await expectLater(pending, completes);
  });
}

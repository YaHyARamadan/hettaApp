import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/password_reset_usecases.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_state.dart';

final class _Repository implements AuthRepository {
  final List<String> requested = [];
  Failure? failure;

  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async {
    requested.add(email);
    final Failure? failed = failure;
    return failed == null ? const Right(unit) : Left(failed);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('sending the link moves to the "check your email" step', () async {
    final repository = _Repository();
    final cubit = ForgotPasswordCubit(RequestPasswordResetUseCase(repository));
    addTearDown(cubit.close);

    await cubit.sendLink('a@b.com');

    expect(cubit.state.step, ForgotPasswordStep.sent);
    expect(cubit.state.email, 'a@b.com');
    expect(repository.requested, ['a@b.com']);
  });

  test('a failed send stays on the email step with the failure', () async {
    final repository = _Repository()..failure = const NetworkFailure('x');
    final cubit = ForgotPasswordCubit(RequestPasswordResetUseCase(repository));
    addTearDown(cubit.close);

    await cubit.sendLink('a@b.com');

    expect(cubit.state.step, ForgotPasswordStep.email);
    expect(cubit.state.failure, isA<NetworkFailure>());
  });

  test('changing the email goes back to the first step', () async {
    final cubit = ForgotPasswordCubit(
      RequestPasswordResetUseCase(_Repository()),
    );
    addTearDown(cubit.close);
    await cubit.sendLink('a@b.com');

    cubit.changeEmail();

    expect(cubit.state.step, ForgotPasswordStep.email);
  });
}

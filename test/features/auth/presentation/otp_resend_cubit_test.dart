import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/auth/domain/entities/user.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';

final class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, Unit>> requestPasswordReset(String email) async =>
      const Right(unit);

  Either<Failure, Unit> resendResult = const Right(unit);
  final List<String> resentTo = [];

  @override
  Future<Either<Failure, Unit>> resendOtp({required String email}) async {
    resentTo.add(email);
    return resendResult;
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
  Future<Either<Failure, Unit>> changePassword(String newPassword) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<void> refreshAccount() async {}
}

void main() {
  late _FakeAuthRepository repository;
  late OtpResendCubit cubit;

  setUp(() {
    repository = _FakeAuthRepository();
    cubit = OtpResendCubit(ResendOtpUseCase(repository));
  });

  tearDown(() => cubit.close());

  testWidgets('the cooldown counts down to zero', (tester) async {
    cubit.startCooldown();
    expect(cubit.state.secondsLeft, OtpResendCubit.cooldownSeconds);

    await tester.pump(const Duration(seconds: 1));
    expect(cubit.state.secondsLeft, OtpResendCubit.cooldownSeconds - 1);

    await tester.pump(const Duration(seconds: OtpResendCubit.cooldownSeconds));
    expect(cubit.state.secondsLeft, 0);
  });

  testWidgets('resend is ignored during the cooldown', (tester) async {
    cubit.startCooldown();

    await cubit.resend('test@hetta.com');

    expect(repository.resentTo, isEmpty);
    await tester.pump(const Duration(seconds: OtpResendCubit.cooldownSeconds));
  });

  testWidgets('resend sends a new code and restarts the cooldown', (
    tester,
  ) async {
    await cubit.resend('test@hetta.com');

    expect(repository.resentTo, ['test@hetta.com']);
    expect(cubit.state.resent, true);
    expect(cubit.state.secondsLeft, OtpResendCubit.cooldownSeconds);
    await tester.pump(const Duration(seconds: OtpResendCubit.cooldownSeconds));
  });

  testWidgets('a failed resend reports it and allows another try', (
    tester,
  ) async {
    repository.resendResult = const Left(NetworkFailure('offline'));

    await cubit.resend('test@hetta.com');

    expect(cubit.state.failure, const NetworkFailure('offline'));
    expect(cubit.state.secondsLeft, 0);
    expect(cubit.state.isSending, false);
  });
}

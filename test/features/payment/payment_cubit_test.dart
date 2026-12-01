import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/confirm_payment_usecase.dart';
import 'package:hetta/features/payment/domain/usecases/get_payment_methods_usecase.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';

final class FakePaymentRepository implements PaymentRepository {
  FakePaymentRepository({
    this.methods = const Right([
      PaymentMethod(id: 'cash', type: PaymentMethodType.cash),
      PaymentMethod(id: 'card', type: PaymentMethodType.card),
    ]),
    this.confirmResult = const Right('12345'),
  });

  final Either<Failure, List<PaymentMethod>> methods;
  final Either<Failure, String> confirmResult;
  String? confirmedWith;

  @override
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods() async =>
      methods;

  @override
  Future<Either<Failure, String>> confirmPayment({
    required String methodId,
  }) async {
    confirmedWith = methodId;
    return confirmResult;
  }
}

PaymentCubit buildPaymentCubit(FakePaymentRepository repository) =>
    PaymentCubit(
      GetPaymentMethodsUseCase(repository),
      ConfirmPaymentUseCase(repository),
    );

void main() {
  test('load selects the first method', () async {
    final cubit = buildPaymentCubit(FakePaymentRepository());
    addTearDown(cubit.close);

    await cubit.load();

    final state = cubit.state as PaymentReady;
    expect(state.methods, hasLength(2));
    expect(state.selectedMethodId, 'cash');
  });

  test('confirm sends the selected method and returns the order', () async {
    final repository = FakePaymentRepository();
    final cubit = buildPaymentCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();
    cubit.select('card');
    await cubit.confirm();

    final state = cubit.state as PaymentReady;
    expect(repository.confirmedWith, 'card');
    expect(state.confirmedOrderId, '12345');
    expect(state.isSubmitting, isFalse);
  });

  test('a failed confirm keeps the selection and reports it', () async {
    final cubit = buildPaymentCubit(
      FakePaymentRepository(
        confirmResult: const Left(ServerFailure('declined')),
      ),
    );
    addTearDown(cubit.close);

    await cubit.load();
    await cubit.confirm();

    final state = cubit.state as PaymentReady;
    expect(state.submitFailure, const ServerFailure('declined'));
    expect(state.confirmedOrderId, isNull);
    expect(state.selectedMethodId, 'cash');
  });

  test('a load failure emits the error state', () async {
    final cubit = buildPaymentCubit(
      FakePaymentRepository(methods: const Left(NetworkFailure('offline'))),
    );
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, const PaymentLoadError(NetworkFailure('offline')));
  });
}

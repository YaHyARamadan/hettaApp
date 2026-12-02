import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_state.dart';

final class FakePaymentRepository implements PaymentRepository {
  FakePaymentRepository({
    this.methods = const Right([
      PaymentMethod(id: 'cash', type: PaymentMethodType.cash),
      PaymentMethod(id: 'card', type: PaymentMethodType.card),
    ]),
    this.preferred,
  });

  final Either<Failure, List<PaymentMethod>> methods;
  String? preferred;

  @override
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods() async =>
      methods;

  @override
  String? preferredMethodId() => preferred;

  @override
  Future<void> setPreferredMethod(String methodId) async =>
      preferred = methodId;
}

PaymentCubit buildPaymentCubit(FakePaymentRepository repository) =>
    PaymentCubit(
      GetPaymentMethodsUseCase(repository),
      GetPreferredPaymentMethodUseCase(repository),
      SetPreferredPaymentMethodUseCase(repository),
    );

void main() {
  test('load selects the first method when none was saved', () async {
    final cubit = buildPaymentCubit(FakePaymentRepository());
    addTearDown(cubit.close);

    await cubit.load();

    final state = cubit.state as PaymentReady;
    expect(state.methods, hasLength(2));
    expect(state.selectedMethodId, 'cash');
  });

  test('load selects the saved default method', () async {
    final cubit = buildPaymentCubit(FakePaymentRepository(preferred: 'card'));
    addTearDown(cubit.close);

    await cubit.load();

    expect((cubit.state as PaymentReady).selectedMethodId, 'card');
  });

  test('confirm saves the selection as the default', () async {
    final repository = FakePaymentRepository();
    final cubit = buildPaymentCubit(repository);
    addTearDown(cubit.close);

    await cubit.load();
    cubit.select('card');
    await cubit.confirm();

    expect(repository.preferred, 'card');
    expect((cubit.state as PaymentReady).saved, true);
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

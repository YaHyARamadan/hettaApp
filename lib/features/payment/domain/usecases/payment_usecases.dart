import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';

class GetPaymentMethodsUseCase {
  const GetPaymentMethodsUseCase(this._repository);

  final PaymentRepository _repository;

  Future<Either<Failure, List<PaymentMethod>>> call() =>
      _repository.getPaymentMethods();
}

/// The method the user saved as their default, used to preselect checkout.
class GetPreferredPaymentMethodUseCase {
  const GetPreferredPaymentMethodUseCase(this._repository);

  final PaymentRepository _repository;

  String? call() => _repository.preferredMethodId();
}

class SetPreferredPaymentMethodUseCase {
  const SetPreferredPaymentMethodUseCase(this._repository);

  final PaymentRepository _repository;

  Future<void> call(String methodId) =>
      _repository.setPreferredMethod(methodId);
}

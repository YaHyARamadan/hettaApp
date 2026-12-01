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

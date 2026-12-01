import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';

class ConfirmPaymentUseCase {
  const ConfirmPaymentUseCase(this._repository);

  final PaymentRepository _repository;

  /// Returns the id of the order that was placed.
  Future<Either<Failure, String>> call({required String methodId}) =>
      _repository.confirmPayment(methodId: methodId);
}

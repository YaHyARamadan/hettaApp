import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';

abstract interface class PaymentRepository {
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods();

  /// Confirms the order with [methodId] and returns the new order's id.
  Future<Either<Failure, String>> confirmPayment({required String methodId});
}

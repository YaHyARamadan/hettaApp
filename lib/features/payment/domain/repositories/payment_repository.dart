import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';

abstract interface class PaymentRepository {
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods();

  /// The id of the user's default method, or null when none was saved.
  String? preferredMethodId();

  Future<void> setPreferredMethod(String methodId);
}

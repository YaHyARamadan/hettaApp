import 'package:hetta/features/payment/data/models/payment_method_model.dart';

/// API contract: GET /payment-methods → a list of
/// {id, type: cash|card|wallet}.
abstract interface class PaymentRemoteDataSource {
  Future<List<PaymentMethodModel>> getPaymentMethods();
}

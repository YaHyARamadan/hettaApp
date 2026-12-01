import 'package:hetta/features/payment/data/models/payment_method_model.dart';

/// API contract:
/// - GET /payment-methods → a list of {id, type: cash|card|wallet}.
/// - POST /payments/confirm with {methodId} → {orderId}.
abstract interface class PaymentRemoteDataSource {
  Future<List<PaymentMethodModel>> getPaymentMethods();

  Future<String> confirmPayment({required String methodId});
}

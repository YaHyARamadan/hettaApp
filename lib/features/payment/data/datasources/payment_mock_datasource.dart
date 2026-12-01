import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/models/payment_method_model.dart';

/// Dev-only data source. Replace it with PaymentRemoteDataSourceImpl when the
/// backend is available.
final class PaymentMockDataSource implements PaymentRemoteDataSource {
  const PaymentMockDataSource();

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const [
      PaymentMethodModel(id: 'cash', type: 'cash'),
      PaymentMethodModel(id: 'card', type: 'card'),
      PaymentMethodModel(id: 'wallet', type: 'wallet'),
    ];
  }

  @override
  Future<String> confirmPayment({required String methodId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return '12345';
  }
}

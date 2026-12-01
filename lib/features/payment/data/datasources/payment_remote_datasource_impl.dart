import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/models/payment_method_model.dart';

final class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  const PaymentRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.paymentMethods,
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Payment methods response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map)
          PaymentMethodModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  @override
  Future<String> confirmPayment({required String methodId}) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.confirmPayment,
      data: {'methodId': methodId},
    );
    final Object? orderId = response.data?['orderId'];
    if (orderId == null) {
      throw const FormatException('Confirm payment response has no orderId.');
    }
    return '$orderId';
  }
}

import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/models/order_tracking_model.dart';

final class OrderTrackingRemoteDataSourceImpl
    implements OrderTrackingRemoteDataSource {
  const OrderTrackingRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<OrderTrackingModel> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.orderTracking(orderId),
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! Map) {
      throw const FormatException('Tracking response is not an object.');
    }
    return OrderTrackingModel.fromJson(Map<String, dynamic>.from(data));
  }
}

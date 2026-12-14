import 'package:hetta/features/orders/data/models/order_tracking_model.dart';

/// API contract: GET /orders/{orderId}/tracking with the
/// `Accept-Language: ar|en` header. Response: {orderId,
/// status: preparing|onTheWay|delivered, etaMinutes,
/// rider: {name, rating, phone, imageUrl} | null, items: [{id, name, imageUrl}]}.
abstract interface class OrderTrackingRemoteDataSource {
  Future<OrderTrackingModel> getOrderTracking({
    required String orderId,
    required String languageCode,
  });

  Future<void> respondToFee(String orderId, {required bool accept});

  Future<void> respondToPrice(String changeId, {required bool accept});
}

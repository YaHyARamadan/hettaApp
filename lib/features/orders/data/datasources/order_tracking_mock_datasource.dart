import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/models/order_item_model.dart';
import 'package:hetta/features/orders/data/models/order_tracking_model.dart';
import 'package:hetta/features/orders/data/models/rider_model.dart';

/// Dev-only data source. Replace it with OrderTrackingRemoteDataSourceImpl
/// when the backend is available.
final class OrderTrackingMockDataSource
    implements OrderTrackingRemoteDataSource {
  const OrderTrackingMockDataSource();

  @override
  Future<OrderTrackingModel> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final bool isArabic = languageCode.toLowerCase().startsWith('ar');
    return OrderTrackingModel(
      orderId: orderId,
      status: 'onTheWay',
      etaMinutes: 15,
      rider: RiderModel(
        name: isArabic ? 'أحمد محمد' : 'Ahmed Mohamed',
        rating: 4.9,
        phone: '+201000000000',
        imageUrl: 'assets/images/profile.png',
      ),
      items: [
        OrderItemModel(
          id: 'burger',
          name: isArabic ? 'برجر كلاسيك' : 'Classic Burger',
          imageUrl: '',
        ),
        OrderItemModel(
          id: 'fries',
          name: isArabic ? 'بطاطس' : 'French Fries',
          imageUrl: '',
        ),
        OrderItemModel(
          id: 'cola',
          name: isArabic ? 'كوكا كولا' : 'Coca Cola',
          imageUrl: '',
        ),
        OrderItemModel(
          id: 'pizza',
          name: isArabic ? 'بيتزا مارجريتا' : 'Margherita Pizza',
          imageUrl: '',
        ),
      ],
    );
  }
}

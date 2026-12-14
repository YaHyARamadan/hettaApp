import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/admin/data/datasources/admin_order_datasource.dart';
import 'package:hetta/features/admin/data/models/order_file_model.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';

/// An `admin_order_details` answer (migration 0031) for order 12345: a
/// grill order on its way, with a chat, a price question and a timeline.
Map<String, dynamic> sampleOrderFileJson({bool forManager = false}) => {
  'order': {
    'id': 12345,
    'status': 'onTheWay',
    'created_at': '2026-12-07T10:00:00Z',
    'payment_method': 'cash',
    'subtotal_piasters': 25000,
    'delivery_fee_piasters': 2500,
    'discount_piasters': 0,
    'credit_piasters': 1000,
    'total_piasters': 26500,
    'address_text': 'Fouad St, Alexandria',
    'pickup_label': '',
    'distance_km': 3.4,
    'rider_fee_piasters': 2500,
    'pickup_photo_url': 'assets/images/products/burger.png',
    'rating': null,
  },
  'store': {'name_en': 'Hetta Grill', 'name_ar': 'حتة جريل'},
  'customer': {
    'id': 'c1',
    'name': 'Yahya Ramadan',
    'phone': '01012345678',
    'email': 'yahya@hetta.com',
  },
  'rider': {
    'id': 'r1',
    'name': 'Omar Said',
    'phone': '01112345678',
    'average': 4.6,
    'ratings': 12,
  },
  'items': [
    {
      'name': 'Classic Burger',
      'quantity': 2,
      'unit_price_piasters': 12500,
      'size_name': 'Large',
      'add_on_names': '',
      'note': 'No onions',
      'image_url': '',
    },
  ],
  'request': null,
  'messages': [
    {
      'id': 1,
      'sender': 'customer',
      'sender_name': 'Yahya Ramadan',
      'kind': 'text',
      'body': 'Please ring twice',
      'created_at': '2026-12-07T10:05:00Z',
    },
    {
      'id': 2,
      'sender': 'rider',
      'sender_name': 'Omar Said',
      'kind': 'step',
      'body': 'picked_up',
      'created_at': '2026-12-07T10:20:00Z',
    },
    {
      'id': 3,
      'sender': 'rider',
      'sender_name': 'Omar Said',
      'kind': 'price',
      'body': '7|26500|28000|declined|Bigger bread',
      'created_at': '2026-12-07T10:22:00Z',
    },
  ],
  'events': forManager
      ? null
      : [
          {
            'kind': 'placed',
            'detail': '26500',
            'actor_name': 'Yahya Ramadan',
            'actor_role': 'customer',
            'created_at': '2026-12-07T10:00:00Z',
          },
          {
            'kind': 'claimed',
            'detail': 'Omar Said',
            'actor_name': 'Omar Said',
            'actor_role': 'rider',
            'created_at': '2026-12-07T10:02:00Z',
          },
        ],
};

/// Test-only data source: one order file in memory, cancelled like the
/// server does (a reason, and only while open).
final class AdminOrderMockDataSource implements AdminOrderDataSource {
  AdminOrderMockDataSource({bool forManager = false})
    : _json = sampleOrderFileJson(forManager: forManager);

  final Map<String, dynamic> _json;
  String? cancelledFor;

  @override
  Future<OrderFile> file(String orderId) async =>
      OrderFileModel.fromJson(_json);

  @override
  Future<void> cancel(String orderId, String reason) async {
    final Map<String, dynamic> order = _json['order'] as Map<String, dynamic>;
    if (order['status'] == 'cancelled' || order['status'] == 'delivered') {
      throw const ServerException('order is closed');
    }
    order['status'] = 'cancelled';
    cancelledFor = reason;
    (_json['events'] as List<dynamic>?)?.add({
      'kind': 'admin_cancel',
      'detail': reason,
      'actor_name': 'Admin',
      'actor_role': 'admin',
      'created_at': '2026-12-07T10:30:00Z',
    });
  }
}

import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Orders of the signed-in user.
///
/// API contract:
/// - GET /orders → [{id, status, createdAt, totalInPiasters, itemCount}].
/// - GET /orders/{id} → {id, status, createdAt, subtotalInPiasters,
///   deliveryFeeInPiasters, discountInPiasters, totalInPiasters, rating,
///   lines: [{productId, name, imageUrl, quantity, unitPriceInPiasters,
///   optionsLabel}]}.
/// - POST /orders/{id}/rating with {stars}.
abstract interface class OrdersRemoteDataSource {
  Future<List<OrderSummary>> getOrders();

  Future<OrderDetails> getOrderDetails(String orderId);

  Future<void> rateOrder(String orderId, int stars);
}

OrderStatus _status(Object? value) =>
    OrderStatus.values.asNameMap()['$value'] ?? OrderStatus.pending;

DateTime _date(Object? value) =>
    DateTime.tryParse('$value')?.toLocal() ??
    DateTime.fromMillisecondsSinceEpoch(0);

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

OrderLine _line(Map<String, dynamic> json) => OrderLine(
  productId: '${json['productId'] ?? json['product_id'] ?? ''}',
  name: '${json['name'] ?? ''}',
  imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
  quantity: _int(json['quantity']),
  unitPriceInPiasters: _int(
    json['unitPriceInPiasters'] ?? json['unit_price_piasters'],
  ),
  optionsLabel:
      json['optionsLabel'] as String? ??
      [
        if ('${json['size_name'] ?? ''}'.isNotEmpty) '${json['size_name']}',
        if ('${json['add_on_names'] ?? ''}'.isNotEmpty)
          '${json['add_on_names']}',
      ].join(' • '),
);

List<Map<String, dynamic>> _maps(Object? value) => [
  for (final Object? item in value as List? ?? [])
    if (item is Map) Map<String, dynamic>.from(item),
];

final class OrdersRemoteDataSourceImpl implements OrdersRemoteDataSource {
  const OrdersRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<OrderSummary>> getOrders() async {
    final response = await _apiClient.get<List<dynamic>>(ApiEndpoints.orders);
    return [
      for (final json in _maps(response.data))
        OrderSummary(
          id: '${json['id']}',
          status: _status(json['status']),
          createdAt: _date(json['createdAt']),
          totalInPiasters: _int(json['totalInPiasters']),
          itemCount: _int(json['itemCount']),
        ),
    ];
  }

  @override
  Future<OrderDetails> getOrderDetails(String orderId) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.order(orderId),
    );
    final Map<String, dynamic>? json = response.data;
    if (json == null) throw const FormatException('Order response is empty.');
    return OrderDetails(
      id: '${json['id']}',
      status: _status(json['status']),
      createdAt: _date(json['createdAt']),
      lines: _maps(json['lines']).map(_line).toList(),
      subtotalInPiasters: _int(json['subtotalInPiasters']),
      deliveryFeeInPiasters: _int(json['deliveryFeeInPiasters']),
      discountInPiasters: _int(json['discountInPiasters']),
      totalInPiasters: _int(json['totalInPiasters']),
      rating: json['rating'] == null ? null : _int(json['rating']),
    );
  }

  @override
  Future<void> rateOrder(String orderId, int stars) async {
    await _apiClient.post<Object?>(
      ApiEndpoints.orderRating(orderId),
      data: {'stars': stars},
    );
  }
}

final class OrdersSupabaseDataSource implements OrdersRemoteDataSource {
  const OrdersSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<OrderSummary>> getOrders() => supabaseGuard(() async {
    final rows = await _client
        .from('orders')
        .select('id,status,created_at,total_piasters,order_items(quantity)')
        .order('created_at', ascending: false);
    return [
      for (final json in rows)
        OrderSummary(
          id: '${json['id']}',
          status: _status(json['status']),
          createdAt: _date(json['created_at']),
          totalInPiasters: _int(json['total_piasters']),
          itemCount: _maps(json['order_items'])
              .fold(0, (int sum, item) => sum + _int(item['quantity'])),
        ),
    ];
  });

  @override
  Future<OrderDetails> getOrderDetails(String orderId) =>
      supabaseGuard(() async {
        final Map<String, dynamic>? json = await _client
            .from('orders')
            .select(
              'id,status,created_at,subtotal_piasters,delivery_fee_piasters,'
              'discount_piasters,total_piasters,rating,'
              'order_items(product_id,name,image_url,quantity,'
              'unit_price_piasters,size_name,add_on_names)',
            )
            .eq('id', int.tryParse(orderId) ?? -1)
            .maybeSingle();
        if (json == null) {
          throw ServerException('Order $orderId not found.', code: 404);
        }
        return OrderDetails(
          id: '${json['id']}',
          status: _status(json['status']),
          createdAt: _date(json['created_at']),
          lines: _maps(json['order_items']).map(_line).toList(),
          subtotalInPiasters: _int(json['subtotal_piasters']),
          deliveryFeeInPiasters: _int(json['delivery_fee_piasters']),
          discountInPiasters: _int(json['discount_piasters']),
          totalInPiasters: _int(json['total_piasters']),
          rating: json['rating'] == null ? null : _int(json['rating']),
        );
      });

  @override
  Future<void> rateOrder(String orderId, int stars) => supabaseGuard(
    () => _client.rpc<void>(
      'rate_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'stars': stars},
    ),
  );
}

/// Dev-only orders, kept in memory so a rating survives navigation.
final class OrdersMockDataSource implements OrdersRemoteDataSource {
  OrdersMockDataSource({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  final Map<String, int> _ratings = {};

  static final DateTime _base = DateTime(2026, 11, 2, 13, 45);

  static const List<OrderLine> _lines = [
    OrderLine(
      productId: 'classic-burger',
      name: 'Classic Burger',
      imageUrl: 'assets/images/products/burger.png',
      quantity: 1,
      unitPriceInPiasters: 12000,
    ),
    OrderLine(
      productId: 'margherita-pizza',
      name: 'Margherita Pizza',
      imageUrl: 'assets/images/products/pizza.png',
      quantity: 1,
      unitPriceInPiasters: 15000,
    ),
  ];

  static final Map<String, OrderDetails> _orders = {
    '12345': OrderDetails(
      id: '12345',
      status: OrderStatus.delivered,
      createdAt: _base,
      lines: _lines,
      subtotalInPiasters: 27000,
      deliveryFeeInPiasters: 2000,
      discountInPiasters: 0,
      totalInPiasters: 29000,
    ),
    '12344': OrderDetails(
      id: '12344',
      status: OrderStatus.onTheWay,
      createdAt: _base.subtract(const Duration(days: 1)),
      lines: _lines,
      subtotalInPiasters: 24250,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 24250,
    ),
    '12343': OrderDetails(
      id: '12343',
      status: OrderStatus.pending,
      createdAt: _base.subtract(const Duration(days: 3)),
      lines: _lines.take(1).toList(),
      subtotalInPiasters: 9800,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 9800,
    ),
    '12342': OrderDetails(
      id: '12342',
      status: OrderStatus.cancelled,
      createdAt: _base.subtract(const Duration(days: 5)),
      lines: _lines.take(1).toList(),
      subtotalInPiasters: 12000,
      deliveryFeeInPiasters: 0,
      discountInPiasters: 0,
      totalInPiasters: 12000,
    ),
  };

  @override
  Future<List<OrderSummary>> getOrders() async {
    await Future<void>.delayed(delay);
    return [
      for (final OrderDetails order in _orders.values)
        OrderSummary(
          id: order.id,
          status: order.status,
          createdAt: order.createdAt,
          totalInPiasters: order.totalInPiasters,
          itemCount: order.lines.fold(0, (int sum, l) => sum + l.quantity),
        ),
    ];
  }

  @override
  Future<OrderDetails> getOrderDetails(String orderId) async {
    await Future<void>.delayed(delay);
    final OrderDetails? order = _orders[orderId];
    if (order == null) {
      throw ServerException('Order $orderId not found.', code: 404);
    }
    final int? stars = _ratings[orderId];
    return stars == null ? order : order.withRating(stars);
  }

  @override
  Future<void> rateOrder(String orderId, int stars) async {
    await Future<void>.delayed(delay);
    _ratings[orderId] = stars;
  }
}

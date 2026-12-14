import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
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

  Future<void> cancelOrder(String orderId);

  Future<int> clearHistory();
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
  note: '${json['note'] ?? ''}',
);

List<Map<String, dynamic>> _maps(Object? value) => [
  for (final Object? item in value as List? ?? [])
    if (item is Map) Map<String, dynamic>.from(item),
];

final class OrdersSupabaseDataSource implements OrdersRemoteDataSource {
  const OrdersSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<OrderSummary>> getOrders() => supabaseGuard(() async {
    final rows = await _client
        .from('orders')
        .select(
          'id,status,created_at,total_piasters,order_items(quantity,image_url)',
        )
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
          imageUrl: _maps(json['order_items'])
              .map((item) => '${item['image_url'] ?? ''}')
              .firstWhere((url) => url.isNotEmpty, orElse: () => ''),
        ),
    ];
  });

  @override
  Future<OrderDetails> getOrderDetails(
    String orderId,
  ) => supabaseGuard(() async {
    final Map<String, dynamic>? json = await _client
        .from('orders')
        .select(
          'id,status,created_at,subtotal_piasters,delivery_fee_piasters,'
          'discount_piasters,total_piasters,rating,payment_method,address_text,'
          'request_kind,purchase_piasters,receipt_url,'
          'order_items(product_id,name,image_url,quantity,'
          'unit_price_piasters,size_name,add_on_names,note)',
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
      paymentMethod: '${json['payment_method'] ?? 'cash'}',
      addressText: '${json['address_text'] ?? ''}',
      isPrivate: json['request_kind'] != null,
      purchasePending:
          json['request_kind'] != null && json['purchase_piasters'] == null,
      receiptUrl: switch (json['receipt_url']) {
        final String url when url.isNotEmpty => url,
        _ => null,
      },
    );
  });

  @override
  Future<void> rateOrder(String orderId, int stars) => supabaseGuard(
    () => _client.rpc<void>(
      'rate_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'stars': stars},
    ),
  );

  @override
  Future<void> cancelOrder(String orderId) => supabaseGuard(
    () => _client.rpc<void>(
      'cancel_order',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    ),
  );

  @override
  Future<int> clearHistory() => supabaseGuard(
    () async => _int(await _client.rpc<dynamic>('clear_order_history')),
  );
}

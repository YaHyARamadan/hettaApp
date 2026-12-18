import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/catalog/data/catalog_service.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_item.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/entities/rider.dart';
import 'package:hetta/features/orders/domain/entities/tracking_map.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/extra_fee_status.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

final class ReorderLine {
  const ReorderLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;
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

class OrdersService {
  static const String _trackingColumns =
      'id,status,eta_minutes,rider_id,rider_name,rider_phone,rider_rating,'
      'rider_image_url,extra_fee_piasters,extra_fee_status,total_piasters,'
      'order_items(id,name,image_url)';

  Future<List<OrderSummary>> getOrders() => supabaseGuard(() async {
    final rows = await AppServices.supabase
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

  Future<OrderDetails> getOrderDetails(String orderId) =>
      supabaseGuard(() async {
        final Map<String, dynamic>? json = await AppServices.supabase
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
          throw ServerFailure('Order $orderId not found.', code: 404);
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

  Future<void> rateOrder(String orderId, int stars) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'rate_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'stars': stars},
    ),
  );

  Future<void> cancelOrder(String orderId) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'cancel_order',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    ),
  );

  Future<int> clearHistory() => supabaseGuard(
    () async =>
        _int(await AppServices.supabase.rpc<dynamic>('clear_order_history')),
  );

  Future<List<ReorderLine>> reorder(
    OrderDetails order, {
    required String languageCode,
  }) async {
    final CatalogService catalog = CatalogService();
    final List<ProductDetails> results = await Future.wait([
      for (final OrderLine line in order.lines)
        catalog.getProductDetails(
          productId: line.productId,
          languageCode: languageCode,
        ),
    ]);
    return [
      for (int i = 0; i < results.length; i++)
        ReorderLine(
          product: results[i].product,
          quantity: order.lines[i].quantity,
        ),
    ];
  }

  Future<OrderTracking> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final Map<String, dynamic>? row = await _readOrder(orderId);
    if (row == null) throw ServerFailure('Order $orderId not found.');

    final List<dynamic> mapRows = await AppServices.supabase.rpc<List<dynamic>>(
      'order_live_map',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    );
    final bool hasRider = row['rider_id'] != null || row['rider_name'] != null;
    final List<dynamic> items = row['order_items'] as List<dynamic>? ?? [];
    final OrderStatus status = _status(row['status']);
    return OrderTracking(
      orderId: '${row['id']}',
      status: status,
      etaMinutes: int.tryParse('${row['eta_minutes']}') ?? 0,
      priceChange: await _pendingPrice(orderId),
      rider: !hasRider
          ? null
          : Rider(
              name: '${row['rider_name'] ?? ''}',
              rating: double.tryParse('${row['rider_rating']}') ?? 0,
              phone: '${row['rider_phone'] ?? ''}',
              imageUrl: '${row['rider_image_url'] ?? ''}',
            ),
      extraFeeInPiasters:
          int.tryParse('${row['extra_fee_piasters'] ?? 0}') ?? 0,
      extraFeeStatus: ExtraFeeStatus.parse(row['extra_fee_status']),
      riderStep: RiderStep.resolve(row['rider_step'], status),
      totalInPiasters: int.tryParse('${row['total_piasters'] ?? 0}') ?? 0,
      map: TrackingMap.fromJson(
        mapRows.isEmpty
            ? null
            : Map<String, dynamic>.from(mapRows.first as Map),
      ),
      items: [
        for (final Object? item in items)
          if (item is Map)
            OrderItem.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  });

  Future<Map<String, dynamic>?> _readOrder(String orderId) async {
    final int id = int.tryParse(orderId) ?? -1;
    try {
      return await AppServices.supabase
          .from('orders')
          .select('$_trackingColumns,rider_step')
          .eq('id', id)
          .maybeSingle();
    } on PostgrestException catch (error) {
      if (error.code != '42703' && error.code != 'PGRST204') rethrow;
      return AppServices.supabase
          .from('orders')
          .select(_trackingColumns)
          .eq('id', id)
          .maybeSingle();
    }
  }

  Future<PriceChange?> _pendingPrice(String orderId) async {
    try {
      final Map<String, dynamic>? row = await AppServices.supabase
          .from('price_changes')
          .select()
          .eq('order_id', int.tryParse(orderId) ?? -1)
          .eq('status', 'pending')
          .maybeSingle();
      return row == null ? null : PriceChangeModel.fromRow(row);
    } on PostgrestException catch (error) {
      if (error.code != '42P01' && error.code != 'PGRST205') rethrow;
      return null;
    }
  }

  Future<void> respondToExtraFee(
    String orderId, {
    required bool accept,
    String? priceChangeId,
  }) => supabaseGuard(() async {
    if (priceChangeId != null) {
      await AppServices.supabase.rpc<void>(
        'customer_respond_price',
        params: {
          'change_id': int.tryParse(priceChangeId) ?? -1,
          'accept': accept,
        },
      );
    } else {
      await AppServices.supabase.rpc<void>(
        'customer_respond_fee',
        params: {'order_id': int.tryParse(orderId) ?? -1, 'accept': accept},
      );
    }
  });
}

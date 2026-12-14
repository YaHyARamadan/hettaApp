import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/models/order_item_model.dart';
import 'package:hetta/features/orders/data/models/order_tracking_model.dart';
import 'package:hetta/features/orders/data/models/rider_model.dart';
import 'package:hetta/shared/data/models/price_change_model.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final class OrderTrackingSupabaseDataSource
    implements OrderTrackingRemoteDataSource {
  const OrderTrackingSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<OrderTrackingModel> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final Map<String, dynamic>? row = await _readOrder(orderId);
    if (row == null) throw ServerException('Order $orderId not found.');

    final List<dynamic> mapRows = await _client.rpc<List<dynamic>>(
      'order_live_map',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    );
    // A rider without a name on their profile is still the order's rider:
    // the card and the chat show as soon as anyone carries the order.
    final bool hasRider = row['rider_id'] != null || row['rider_name'] != null;
    final List<dynamic> items = row['order_items'] as List<dynamic>? ?? [];
    return OrderTrackingModel(
      orderId: '${row['id']}',
      status: '${row['status']}',
      etaMinutes: int.tryParse('${row['eta_minutes']}') ?? 0,
      priceChange: await _pendingPrice(orderId),
      rider: !hasRider
          ? null
          : RiderModel(
              name: '${row['rider_name'] ?? ''}',
              rating: double.tryParse('${row['rider_rating']}') ?? 0,
              phone: '${row['rider_phone'] ?? ''}',
              imageUrl: '${row['rider_image_url'] ?? ''}',
            ),
      extraFeeInPiasters:
          int.tryParse('${row['extra_fee_piasters'] ?? 0}') ?? 0,
      extraFeeStatus: '${row['extra_fee_status'] ?? ''}',
      riderStep: '${row['rider_step'] ?? ''}',
      totalInPiasters: int.tryParse('${row['total_piasters'] ?? 0}') ?? 0,
      map: OrderTrackingModel.mapFromJson(
        mapRows.isEmpty
            ? null
            : Map<String, dynamic>.from(mapRows.first as Map),
      ),
      items: [
        for (final Object? item in items)
          if (item is Map)
            OrderItemModel.fromJson(Map<String, dynamic>.from(item)),
      ],
    );
  });

  static const String _columns =
      'id,status,eta_minutes,rider_id,rider_name,rider_phone,rider_rating,'
      'rider_image_url,extra_fee_piasters,extra_fee_status,total_piasters,'
      'order_items(id,name,image_url)';

  /// The order with the rider's step (migration 0018). A database without
  /// the column refuses the whole query (42703), so it is read without it.
  Future<Map<String, dynamic>?> _readOrder(String orderId) async {
    final int id = int.tryParse(orderId) ?? -1;
    try {
      return await _client
          .from('orders')
          .select('$_columns,rider_step')
          .eq('id', id)
          .maybeSingle();
    } on PostgrestException catch (error) {
      if (error.code != '42703' && error.code != 'PGRST204') rethrow;
      return _client.from('orders').select(_columns).eq('id', id).maybeSingle();
    }
  }

  /// The rider's new total that waits for the customer (migration 0020).
  Future<PriceChange?> _pendingPrice(String orderId) async {
    try {
      final Map<String, dynamic>? row = await _client
          .from('price_changes')
          .select()
          .eq('order_id', int.tryParse(orderId) ?? -1)
          .eq('status', 'pending')
          .maybeSingle();
      return row == null ? null : PriceChangeModel.fromRow(row);
    } on PostgrestException catch (error) {
      // 42P01 / PGRST205: no price changes on this database yet.
      if (error.code != '42P01' && error.code != 'PGRST205') rethrow;
      return null;
    }
  }

  @override
  Future<void> respondToPrice(String changeId, {required bool accept}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'customer_respond_price',
          params: {'change_id': int.tryParse(changeId) ?? -1, 'accept': accept},
        ),
      );

  @override
  Future<void> respondToFee(String orderId, {required bool accept}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'customer_respond_fee',
          params: {'order_id': int.tryParse(orderId) ?? -1, 'accept': accept},
        ),
      );
}

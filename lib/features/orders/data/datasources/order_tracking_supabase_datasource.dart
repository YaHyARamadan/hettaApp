import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/models/order_item_model.dart';
import 'package:hetta/features/orders/data/models/order_tracking_model.dart';
import 'package:hetta/features/orders/data/models/rider_model.dart';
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
    final Map<String, dynamic>? row = await _client
        .from('orders')
        .select(
          'id,status,eta_minutes,rider_name,rider_phone,rider_rating,'
          'rider_image_url,extra_fee_piasters,extra_fee_status,'
          'order_items(id,name,image_url)',
        )
        .eq('id', int.tryParse(orderId) ?? -1)
        .maybeSingle();
    if (row == null) throw ServerException('Order $orderId not found.');

    final List<dynamic> mapRows = await _client.rpc<List<dynamic>>(
      'order_live_map',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    );
    final Object? riderName = row['rider_name'];
    final List<dynamic> items = row['order_items'] as List<dynamic>? ?? [];
    return OrderTrackingModel(
      orderId: '${row['id']}',
      status: '${row['status']}',
      etaMinutes: int.tryParse('${row['eta_minutes']}') ?? 0,
      rider: riderName == null
          ? null
          : RiderModel(
              name: '$riderName',
              rating: double.tryParse('${row['rider_rating']}') ?? 0,
              phone: '${row['rider_phone'] ?? ''}',
              imageUrl: '${row['rider_image_url'] ?? ''}',
            ),
      extraFeeInPiasters:
          int.tryParse('${row['extra_fee_piasters'] ?? 0}') ?? 0,
      extraFeeStatus: '${row['extra_fee_status'] ?? ''}',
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

  @override
  Future<void> respondToFee(String orderId, {required bool accept}) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'customer_respond_fee',
          params: {'order_id': int.tryParse(orderId) ?? -1, 'accept': accept},
        ),
      );
}

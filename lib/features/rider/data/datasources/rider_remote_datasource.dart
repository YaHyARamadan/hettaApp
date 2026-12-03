import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/shared/data/models/staff_order_model.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class RiderRemoteDataSource {
  Future<List<StaffOrder>> getOrders();
  Future<void> claim(String orderId, int extraFeeInPiasters);
  Future<void> reject(String orderId);
  Future<void> updateStatus(String orderId, String status);
  Future<void> shareLocation(double latitude, double longitude);
}

final class RiderSupabaseDataSource implements RiderRemoteDataSource {
  const RiderSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<StaffOrder>> getOrders() => supabaseGuard(() async {
    final String? me = _client.auth.currentUser?.id;
    final List<dynamic> rows = await _client.rpc<List<dynamic>>('staff_orders');
    return [
      for (final row in rows)
        StaffOrderModel.fromJson(
          Map<String, dynamic>.from(row as Map),
          myId: me,
        ),
    ];
  });

  @override
  Future<void> claim(String orderId, int extraFeeInPiasters) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_claim_order',
      params: {
        'order_id': int.tryParse(orderId) ?? -1,
        'extra_fee_piasters': extraFeeInPiasters,
      },
    ),
  );

  @override
  Future<void> reject(String orderId) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_reject_order',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    ),
  );

  @override
  Future<void> updateStatus(String orderId, String status) => supabaseGuard(
    () => _client.rpc<void>(
      'rider_update_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'new_status': status},
    ),
  );

  @override
  Future<void> shareLocation(double latitude, double longitude) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'rider_update_location',
          params: {'lat': latitude, 'lng': longitude},
        ),
      );
}

import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/data/models/order_file_model.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class AdminOrderDataSource {
  Future<OrderFile> file(String orderId);
  Future<void> cancel(String orderId, String reason);
}

/// The order file and the admin's cancel (migration 0031).
final class AdminOrderSupabaseDataSource implements AdminOrderDataSource {
  const AdminOrderSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<OrderFile> file(String orderId) => supabaseGuard(() async {
    final Object? json = await _client.rpc<Object?>(
      'admin_order_details',
      params: {'order_id': int.tryParse(orderId) ?? -1},
    );
    if (json is! Map) throw const FormatException('No order file.');
    return OrderFileModel.fromJson(Map<String, dynamic>.from(json));
  });

  @override
  Future<void> cancel(String orderId, String reason) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_cancel_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'reason': reason},
    ),
  );
}

import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

abstract interface class MerchantRemoteDataSource {
  Future<List<MyStore>> myStores();
  Future<List<StoreOrder>> orders(String storeId);
  Future<void> answer(String orderId, bool accept);
  Future<List<StoreMember>> team(String storeId);
  Future<void> addStaff(String storeId, NewStaffAccount account);
  Future<void> removeStaff(String storeId, String userId);
}

final class MerchantSupabaseDataSource implements MerchantRemoteDataSource {
  const MerchantSupabaseDataSource(this._client);

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> _rows(
    String fn, [
    Map<String, dynamic>? params,
  ]) async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>(
      fn,
      params: params,
    );
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

  @override
  Future<List<MyStore>> myStores() => supabaseGuard(
    () async => [
      for (final row in await _rows('my_stores'))
        MyStore(
          id: '${row['id']}',
          nameEn: '${row['name_en'] ?? ''}',
          nameAr: '${row['name_ar'] ?? ''}',
          isOwner: row['member_role'] == 'owner',
        ),
    ],
  );

  @override
  Future<List<StoreOrder>> orders(String storeId) => supabaseGuard(
    () async => [
      for (final row in await _rows('store_orders', {'store': storeId}))
        StoreOrder(
          id: '${row['id']}',
          status:
              OrderStatus.values.asNameMap()['${row['status']}'] ??
              OrderStatus.pending,
          createdAt:
              DateTime.tryParse('${row['created_at']}')?.toLocal() ??
              DateTime.fromMillisecondsSinceEpoch(0),
          totalInPiasters: int.tryParse('${row['total_piasters']}') ?? 0,
          customerName: '${row['customer_name'] ?? ''}',
          items: '${row['items'] ?? ''}',
          riderName: '${row['rider_name'] ?? ''}',
        ),
    ],
  );

  @override
  Future<void> answer(String orderId, bool accept) => supabaseGuard(
    () => _client.rpc<void>(
      'store_answer_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'accept': accept},
    ),
  );

  @override
  Future<List<StoreMember>> team(String storeId) => supabaseGuard(
    () async => [
      for (final row in await _rows('store_team', {'store': storeId}))
        StoreMember(
          userId: '${row['user_id']}',
          email: '${row['email'] ?? ''}',
          name: '${row['full_name'] ?? ''}',
          phone: '${row['phone'] ?? ''}',
          isOwner: row['member_role'] == 'owner',
        ),
    ],
  );

  @override
  Future<void> addStaff(String storeId, NewStaffAccount account) =>
      supabaseGuard(
        () => _client.rpc<dynamic>(
          'owner_add_staff',
          params: {
            'store': storeId,
            'email': account.email.trim(),
            'password': account.password,
            'full_name': account.name.trim(),
            'phone': account.phone.trim(),
          },
        ),
      );

  @override
  Future<void> removeStaff(String storeId, String userId) => supabaseGuard(
    () => _client.rpc<void>(
      'owner_remove_staff',
      params: {'store': storeId, 'member': userId},
    ),
  );
}

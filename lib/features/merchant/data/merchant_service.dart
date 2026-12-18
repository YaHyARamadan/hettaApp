import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/admin/domain/entities/new_staff_account.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';

class MerchantService {
  Future<List<Map<String, dynamic>>> _rows(
    String fn, [
    Map<String, dynamic>? params,
  ]) async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      fn,
      params: params,
    );
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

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

  Future<void> answer(String orderId, {required bool accept}) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'store_answer_order',
      params: {'order_id': int.tryParse(orderId) ?? -1, 'accept': accept},
    ),
  );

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

  Future<void> addStaff(String storeId, NewStaffAccount account) async {
    if (account.name.trim().isEmpty ||
        !account.email.contains('@') ||
        account.password.length < 6) {
      throw const ValidationFailure('Name, email and a 6+ password.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<dynamic>(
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
  }

  Future<void> removeStaff(String storeId, String userId) => supabaseGuard(
    () => AppServices.supabase.rpc<void>(
      'owner_remove_staff',
      params: {'store': storeId, 'member': userId},
    ),
  );
}

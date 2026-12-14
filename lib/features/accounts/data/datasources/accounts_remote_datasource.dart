import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show PostgrestException, SupabaseClient;

abstract interface class AccountsRemoteDataSource {
  Future<List<ManagedAccount>> search(String query);
  Future<void> setStatus(String id, AccountStatus status, String reason);
  Future<void> delete(String id, String reason);
  Future<void> grantCredit(String id, int amount, String note);
  Future<int> myCredit();
  Future<void> deleteMyAccount();
}

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

/// admin_accounts, admin_set_account_status, admin_delete_account,
/// admin_grant_credit and my_credit (migration 0026).
final class AccountsSupabaseDataSource implements AccountsRemoteDataSource {
  const AccountsSupabaseDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<ManagedAccount>> search(String query) => supabaseGuard(() async {
    final List<dynamic> rows = await _client.rpc<List<dynamic>>(
      'admin_accounts',
      params: {'q': query, 'max_rows': 150},
    );
    return [
      for (final Object? row in rows)
        if (row is Map)
          ManagedAccount(
            id: '${row['id']}',
            email: '${row['email'] ?? ''}',
            fullName: '${row['full_name'] ?? ''}',
            phone: '${row['phone'] ?? ''}',
            role: '${row['role'] ?? 'customer'}',
            status: AccountStatus.parse(row['account_status']),
            statusReason: '${row['status_reason'] ?? ''}',
            createdAt:
                DateTime.tryParse('${row['created_at']}')?.toLocal() ??
                DateTime.fromMillisecondsSinceEpoch(0),
            orders: _int(row['orders']),
            creditInPiasters: _int(row['credit_piasters']),
            reports: _int(row['reports']),
          ),
    ];
  });

  @override
  Future<void> setStatus(String id, AccountStatus status, String reason) =>
      supabaseGuard(
        () => _client.rpc<void>(
          'admin_set_account_status',
          params: {'target': id, 'new_status': status.wire, 'reason': reason},
        ),
      );

  @override
  Future<void> delete(String id, String reason) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_delete_account',
      params: {'target': id, 'reason': reason},
    ),
  );

  @override
  Future<void> grantCredit(String id, int amount, String note) => supabaseGuard(
    () => _client.rpc<void>(
      'admin_grant_credit',
      params: {'target': id, 'amount_piasters': amount, 'note': note},
    ),
  );

  @override
  Future<void> deleteMyAccount() =>
      supabaseGuard(() => _client.rpc<void>('delete_my_account'));

  /// 0 on a database without Hetta credit (PGRST202).
  @override
  Future<int> myCredit() => supabaseGuard(() async {
    try {
      return _int(await _client.rpc<dynamic>('my_credit'));
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return 0;
    }
  });
}

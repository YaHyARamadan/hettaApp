import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

const int maxCreditGrantPiasters = 10000000;

int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

class AccountsService {
  Future<List<ManagedAccount>> search(String query) => supabaseGuard(() async {
    final List<dynamic> rows = await AppServices.supabase.rpc<List<dynamic>>(
      'admin_accounts',
      params: {'q': query.trim(), 'max_rows': 150},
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

  Future<void> setStatus(
    ManagedAccount account,
    AccountStatus status,
    String reason,
  ) async {
    if (account.isAdmin) throw const ValidationFailure('Admin account.');
    if (status != AccountStatus.active && reason.trim().length < 3) {
      throw const ValidationFailure('Reason.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'admin_set_account_status',
        params: {
          'target': account.id,
          'new_status': status.wire,
          'reason': reason.trim(),
        },
      ),
    );
  }

  Future<void> delete(ManagedAccount account, String reason) async {
    if (account.isAdmin) throw const ValidationFailure('Admin account.');
    if (reason.trim().length < 3) {
      throw const ValidationFailure('Reason.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'admin_delete_account',
        params: {'target': account.id, 'reason': reason.trim()},
      ),
    );
  }

  Future<void> grantCredit(
    ManagedAccount account,
    int amountInPiasters,
    String note,
  ) async {
    if (amountInPiasters == 0 ||
        amountInPiasters.abs() > maxCreditGrantPiasters ||
        account.creditInPiasters + amountInPiasters < 0) {
      throw const ValidationFailure('Amount.');
    }
    if (note.trim().length < 3) {
      throw const ValidationFailure('Reason.');
    }
    await supabaseGuard(
      () => AppServices.supabase.rpc<void>(
        'admin_grant_credit',
        params: {
          'target': account.id,
          'amount_piasters': amountInPiasters,
          'note': note.trim(),
        },
      ),
    );
  }

  Future<void> deleteMyAccount() =>
      supabaseGuard(() => AppServices.supabase.rpc<void>('delete_my_account'));

  Future<int> myCredit() => supabaseGuard(() async {
    try {
      return _int(await AppServices.supabase.rpc<dynamic>('my_credit'));
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      return 0;
    }
  });
}

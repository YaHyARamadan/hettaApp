import 'dart:async';

import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/accounts/data/accounts_service.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';

final class AdminAccountsCubit extends LoadCubit<List<ManagedAccount>> {
  AdminAccountsCubit();

  static const Duration debounce = Duration(milliseconds: 350);

  final AccountsService _service = AccountsService();
  Timer? _timer;
  String _query = '';

  String get query => _query;

  @override
  Future<List<ManagedAccount>> request() => _service.search(_query);

  void search(String query) {
    _query = query;
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (!isClosed) load(silent: true);
    });
  }

  Future<Failure?> setStatus(
    ManagedAccount account,
    AccountStatus status,
    String reason,
  ) => _after(() => _service.setStatus(account, status, reason));

  Future<Failure?> delete(ManagedAccount account, String reason) =>
      _after(() => _service.delete(account, reason));

  Future<Failure?> grantCredit(
    ManagedAccount account,
    int amountInPiasters,
    String note,
  ) => _after(() => _service.grantCredit(account, amountInPiasters, note));

  Future<Failure?> _after(Future<void> Function() action) async {
    try {
      await action();
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

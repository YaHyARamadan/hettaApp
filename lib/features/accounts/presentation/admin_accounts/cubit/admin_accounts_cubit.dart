import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/domain/usecases/accounts_usecases.dart';

/// ViewModel for the admin's accounts: a live search and the actions on
/// one account. Every action reloads the list so it shows the server's
/// state.
final class AdminAccountsCubit extends LoadCubit<List<ManagedAccount>> {
  AdminAccountsCubit(
    this._search,
    this._setStatus,
    this._delete,
    this._grantCredit,
  );

  static const Duration debounce = Duration(milliseconds: 350);

  final SearchAccountsUseCase _search;
  final SetAccountStatusUseCase _setStatus;
  final DeleteAccountUseCase _delete;
  final GrantCreditUseCase _grantCredit;
  Timer? _timer;
  String _query = '';

  String get query => _query;

  @override
  Future<Either<Failure, List<ManagedAccount>>> request() => _search(_query);

  /// Searches after the admin stops typing.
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
  ) => _after(_setStatus(account, status, reason));

  Future<Failure?> delete(ManagedAccount account, String reason) =>
      _after(_delete(account, reason));

  Future<Failure?> grantCredit(
    ManagedAccount account,
    int amountInPiasters,
    String note,
  ) => _after(_grantCredit(account, amountInPiasters, note));

  Future<Failure?> _after(Future<Either<Failure, Unit>> action) async {
    final Either<Failure, Unit> result = await action;
    if (isClosed) return null;
    if (result.isRight()) await load(silent: true);
    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}

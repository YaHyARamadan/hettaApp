import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';

/// Accounts and Hetta credit (migration 0026). The admin's calls are
/// refused by the server for anyone else.
abstract interface class AccountsRepository {
  /// Admin: accounts whose email, name or phone match [query].
  Future<Either<Failure, List<ManagedAccount>>> search(String query);

  /// Admin.
  Future<Either<Failure, Unit>> setStatus(
    String accountId,
    AccountStatus status,
    String reason,
  );

  /// Admin: erases the account; its orders and chats stay as evidence.
  Future<Either<Failure, Unit>> delete(String accountId, String reason);

  /// Admin: cashback (positive) or a correction (negative).
  Future<Either<Failure, Unit>> grantCredit(
    String accountId,
    int amountInPiasters,
    String note,
  );

  /// The signed-in user erases their own account (Google Play requires
  /// it). Orders and payments stay; the server refuses while one is open.
  Future<Either<Failure, Unit>> deleteMyAccount();

  /// The signed-in customer's credit.
  Future<Either<Failure, int>> myCredit();
}

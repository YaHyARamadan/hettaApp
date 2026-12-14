import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/domain/repositories/accounts_repository.dart';

/// The most credit one grant can move: 100,000 EGP.
const int maxCreditGrantPiasters = 10000000;

class SearchAccountsUseCase {
  const SearchAccountsUseCase(this._repository);

  final AccountsRepository _repository;

  Future<Either<Failure, List<ManagedAccount>>> call(String query) =>
      _repository.search(query.trim());
}

class SetAccountStatusUseCase {
  const SetAccountStatusUseCase(this._repository);

  final AccountsRepository _repository;

  /// Suspending or banning needs a reason; it is shown in the audit log.
  Future<Either<Failure, Unit>> call(
    ManagedAccount account,
    AccountStatus status,
    String reason,
  ) {
    if (account.isAdmin) {
      return Future.value(const Left(ValidationFailure('Admin account.')));
    }
    if (status != AccountStatus.active && reason.trim().length < 3) {
      return Future.value(const Left(ValidationFailure('Reason.')));
    }
    return _repository.setStatus(account.id, status, reason.trim());
  }
}

class DeleteAccountUseCase {
  const DeleteAccountUseCase(this._repository);

  final AccountsRepository _repository;

  Future<Either<Failure, Unit>> call(ManagedAccount account, String reason) {
    if (account.isAdmin) {
      return Future.value(const Left(ValidationFailure('Admin account.')));
    }
    if (reason.trim().length < 3) {
      return Future.value(const Left(ValidationFailure('Reason.')));
    }
    return _repository.delete(account.id, reason.trim());
  }
}

class GrantCreditUseCase {
  const GrantCreditUseCase(this._repository);

  final AccountsRepository _repository;

  /// A correction may not take the credit below zero.
  Future<Either<Failure, Unit>> call(
    ManagedAccount account,
    int amountInPiasters,
    String note,
  ) {
    if (amountInPiasters == 0 ||
        amountInPiasters.abs() > maxCreditGrantPiasters ||
        account.creditInPiasters + amountInPiasters < 0) {
      return Future.value(const Left(ValidationFailure('Amount.')));
    }
    if (note.trim().length < 3) {
      return Future.value(const Left(ValidationFailure('Reason.')));
    }
    return _repository.grantCredit(account.id, amountInPiasters, note.trim());
  }
}

class DeleteMyAccountUseCase {
  const DeleteMyAccountUseCase(this._repository);

  final AccountsRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.deleteMyAccount();
}

class GetMyCreditUseCase {
  const GetMyCreditUseCase(this._repository);

  final AccountsRepository _repository;

  Future<Either<Failure, int>> call() => _repository.myCredit();
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/accounts/data/datasources/accounts_remote_datasource.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/domain/repositories/accounts_repository.dart';

final class AccountsRepositoryImpl implements AccountsRepository {
  const AccountsRepositoryImpl(this._source);

  final AccountsRemoteDataSource _source;

  @override
  Future<Either<Failure, List<ManagedAccount>>> search(String query) =>
      guardRequest(() => _source.search(query));

  @override
  Future<Either<Failure, Unit>> setStatus(
    String accountId,
    AccountStatus status,
    String reason,
  ) => guardRequest(() async {
    await _source.setStatus(accountId, status, reason);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> delete(String accountId, String reason) =>
      guardRequest(() async {
        await _source.delete(accountId, reason);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> grantCredit(
    String accountId,
    int amountInPiasters,
    String note,
  ) => guardRequest(() async {
    await _source.grantCredit(accountId, amountInPiasters, note);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> deleteMyAccount() => guardRequest(() async {
    await _source.deleteMyAccount();
    return unit;
  });

  @override
  Future<Either<Failure, int>> myCredit() => guardRequest(_source.myCredit);
}

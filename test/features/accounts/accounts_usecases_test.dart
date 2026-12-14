import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:hetta/features/accounts/domain/usecases/accounts_usecases.dart';

/// Records what reached the server.
final class RecordingAccountsRepository implements AccountsRepository {
  final List<String> calls = [];

  @override
  Future<Either<Failure, List<ManagedAccount>>> search(String query) async {
    calls.add('search:$query');
    return const Right([]);
  }

  @override
  Future<Either<Failure, Unit>> setStatus(
    String accountId,
    AccountStatus status,
    String reason,
  ) async {
    calls.add('status:$accountId:${status.wire}:$reason');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> delete(String accountId, String reason) async {
    calls.add('delete:$accountId');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> grantCredit(
    String accountId,
    int amountInPiasters,
    String note,
  ) async {
    calls.add('credit:$accountId:$amountInPiasters');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, int>> myCredit() async => const Right(0);

  @override
  Future<Either<Failure, Unit>> deleteMyAccount() async {
    calls.add('delete-me');
    return const Right(unit);
  }
}

ManagedAccount account({String role = 'rider', int credit = 0}) =>
    ManagedAccount(
      id: 'u1',
      email: 'rider@hetta.test',
      fullName: 'Rider',
      phone: '',
      role: role,
      status: AccountStatus.active,
      createdAt: DateTime(2026),
      creditInPiasters: credit,
    );

void main() {
  late RecordingAccountsRepository repository;

  setUp(() => repository = RecordingAccountsRepository());

  test('suspending needs a reason', () async {
    final result = await SetAccountStatusUseCase(repository)(
      account(),
      AccountStatus.suspended,
      ' ',
    );
    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    expect(repository.calls, isEmpty);
  });

  test('a ban with a reason reaches the server', () async {
    await SetAccountStatusUseCase(repository)(
      account(),
      AccountStatus.banned,
      'Kept the customer money',
    );
    expect(repository.calls, ['status:u1:banned:Kept the customer money']);
  });

  test('admin accounts are never suspended or deleted', () async {
    final ManagedAccount admin = account(role: 'admin');
    expect(
      (await SetAccountStatusUseCase(repository)(
        admin,
        AccountStatus.banned,
        'reason',
      )).isLeft(),
      isTrue,
    );
    expect(
      (await DeleteAccountUseCase(repository)(admin, 'reason')).isLeft(),
      isTrue,
    );
    expect(repository.calls, isEmpty);
  });

  test('cashback is granted in piasters', () async {
    await GrantCreditUseCase(repository)(account(), 5000, 'Late order');
    expect(repository.calls, ['credit:u1:5000']);
  });

  test('a correction cannot take the credit below zero', () async {
    final result = await GrantCreditUseCase(repository)(
      account(credit: 1000),
      -2000,
      'Correction',
    );
    expect(result.isLeft(), isTrue);
    expect(repository.calls, isEmpty);
  });

  test('deleting your own account reaches the server', () async {
    await DeleteMyAccountUseCase(repository)();
    expect(repository.calls, ['delete-me']);
  });

  test('zero and huge grants are refused', () async {
    expect(
      (await GrantCreditUseCase(repository)(account(), 0, 'note')).isLeft(),
      isTrue,
    );
    expect(
      (await GrantCreditUseCase(repository)(
        account(),
        maxCreditGrantPiasters + 1,
        'note',
      )).isLeft(),
      isTrue,
    );
  });
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations_en.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/domain/repositories/admin_finance_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/ledger_entry_tile.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_wallet_card.dart';
import 'package:hetta/features/rider/presentation/shared/rider_failure_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_localized.dart';
import '../../helpers/test_dependencies.dart';

/// A wallet server: the wallet as set, and the withdrawals asked.
final class _Wallet implements RiderRepository {
  _Wallet(this.wallet);

  RiderWallet wallet;
  final List<int> asked = [];

  @override
  Future<Either<Failure, RiderWallet>> getWallet() async => Right(wallet);

  @override
  Future<Either<Failure, List<LedgerEntry>>> getLedger() async =>
      const Right([]);

  @override
  Future<Either<Failure, Unit>> requestWithdrawal(int amountInPiasters) async {
    asked.add(amountInPiasters);
    wallet = RiderWallet(
      balanceInPiasters: wallet.balanceInPiasters,
      pendingWithdrawalInPiasters: amountInPiasters,
    );
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> cancelWithdrawal() async {
    wallet = RiderWallet(balanceInPiasters: wallet.balanceInPiasters);
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The admin's side: decisions recorded, nothing else.
final class _Admin implements AdminFinanceRepository {
  final List<(String, bool)> decided = [];

  @override
  Future<Either<Failure, Unit>> decideWithdrawal(
    String requestId, {
    required bool approve,
    String note = '',
  }) async {
    decided.add((requestId, approve));
    return const Right(unit);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final DateTime _now = DateTime(2026, 12, 8, 12);

RiderWalletCubit _cubit(_Wallet repo) => RiderWalletCubit(
  GetRiderWalletUseCase(repo),
  GetRiderLedgerUseCase(repo),
  RequestWithdrawalUseCase(repo),
  CancelWithdrawalUseCase(repo),
);

void main() {
  group('the wallet tells the rider what to do', () {
    test('at or below the limit they are blocked, before anything else', () {
      const RiderWallet wallet = RiderWallet(
        balanceInPiasters: -10000,
        blocked: true,
        pendingWithdrawalInPiasters: 500,
      );
      expect(wallet.statusAt(_now), WalletStatus.blocked);
    });

    test('a waiting withdrawal, a debt, or nothing at all', () {
      expect(
        const RiderWallet(
          balanceInPiasters: 5000,
          pendingWithdrawalInPiasters: 1000,
        ).statusAt(_now),
        WalletStatus.withdrawalWaiting,
      );
      expect(
        const RiderWallet(balanceInPiasters: -400).statusAt(_now),
        WalletStatus.owes,
      );
      expect(const RiderWallet().statusAt(_now), WalletStatus.clear);
      // Less than 1 EGP cannot be withdrawn.
      expect(
        const RiderWallet(balanceInPiasters: 99).statusAt(_now),
        WalletStatus.clear,
      );
    });

    test('a positive balance is withdrawn once the days have passed', () {
      expect(
        const RiderWallet(balanceInPiasters: 5000).statusAt(_now),
        WalletStatus.canWithdraw,
      );
      expect(
        RiderWallet(
          balanceInPiasters: 5000,
          nextWithdrawalAt: _now.add(const Duration(days: 2)),
        ).statusAt(_now),
        WalletStatus.withdrawLater,
      );
      expect(
        RiderWallet(
          balanceInPiasters: 5000,
          nextWithdrawalAt: _now.subtract(const Duration(minutes: 1)),
        ).statusAt(_now),
        WalletStatus.canWithdraw,
      );
    });
  });

  group('withdrawals', () {
    test('only 1 EGP up to the balance, one at a time, when due', () async {
      final _Wallet repo = _Wallet(const RiderWallet(balanceInPiasters: 5000));
      final RequestWithdrawalUseCase ask = RequestWithdrawalUseCase(repo);

      expect((await ask(repo.wallet, 99, now: _now)).isLeft(), isTrue);
      expect((await ask(repo.wallet, 5001, now: _now)).isLeft(), isTrue);
      final RiderWallet soon = RiderWallet(
        balanceInPiasters: 5000,
        nextWithdrawalAt: _now.add(const Duration(days: 1)),
      );
      expect((await ask(soon, 1000, now: _now)).isLeft(), isTrue);
      const RiderWallet waiting = RiderWallet(
        balanceInPiasters: 5000,
        pendingWithdrawalInPiasters: 1000,
      );
      expect((await ask(waiting, 1000, now: _now)).isLeft(), isTrue);
      expect(repo.asked, isEmpty);

      expect((await ask(repo.wallet, 5000, now: _now)).isRight(), isTrue);
      expect(repo.asked, [5000]);
    });

    test('asking reloads the wallet with the withdrawal waiting', () async {
      final _Wallet repo = _Wallet(const RiderWallet(balanceInPiasters: 5000));
      final RiderWalletCubit cubit = _cubit(repo);
      await cubit.load();

      expect(await cubit.requestWithdrawal(2000), isNull);
      final RiderWallet after =
          (cubit.state as Loaded<RiderWalletData>).data.wallet;
      expect(after.pendingWithdrawalInPiasters, 2000);

      expect(await cubit.cancelWithdrawal(), isNull);
      expect(
        (cubit.state as Loaded<RiderWalletData>)
            .data
            .wallet
            .hasPendingWithdrawal,
        isFalse,
      );
      await cubit.close();
    });

    test('the admin approves only what still fits the wallet', () async {
      final _Admin admin = _Admin();
      final DecideWithdrawalUseCase decide = DecideWithdrawalUseCase(admin);
      WithdrawalRequest request(int balance, [WithdrawalStatus? status]) =>
          WithdrawalRequest(
            id: '7',
            riderId: 'r',
            riderName: 'Omar',
            amountInPiasters: 3000,
            balanceInPiasters: balance,
            status: status ?? WithdrawalStatus.pending,
            createdAt: _now,
          );

      expect((await decide(request(2000), approve: true)).isLeft(), isTrue);
      expect(
        (await decide(
          request(5000, WithdrawalStatus.approved),
          approve: false,
        )).isLeft(),
        isTrue,
      );
      // Refusing never needs the money.
      expect((await decide(request(0), approve: false)).isRight(), isTrue);
      expect((await decide(request(3000), approve: true)).isRight(), isTrue);
      expect(admin.decided, [('7', false), ('7', true)]);
    });

    test('the database reasons read as the rider words', () {
      final AppLocalizationsEn l10n = AppLocalizationsEn();
      expect(
        RiderFailureText.of(l10n, const ServerFailure('wallet below limit')),
        l10n.riderWalletBlocked,
      );
      expect(
        RiderFailureText.of(l10n, const ServerFailure('too soon')),
        l10n.walletWithdrawNotNow,
      );
      expect(
        RiderFailureText.of(l10n, const ServerFailure('more than the balance')),
        l10n.walletWithdrawInvalid,
      );
    });
  });

  group('the statement', () {
    testWidgets('a cash order shows the company commission as a minus', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: LedgerEntryTile(
            entry: LedgerEntry(
              id: '1',
              kind: LedgerKind.earning,
              method: 'cash',
              amountInPiasters: 1600,
              walletInPiasters: -400,
              orderId: '12',
              createdAt: _now,
            ),
          ),
        ),
      );
      expect(find.textContaining('Company commission'), findsOneWidget);
      expect(find.textContaining('You earned EGP 16'), findsOneWidget);
      expect(find.text('−EGP 4'), findsOneWidget);
    });

    testWidgets('an order paid online adds the rider share', (tester) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: LedgerEntryTile(
            entry: LedgerEntry(
              id: '2',
              kind: LedgerKind.earning,
              method: 'instapay',
              amountInPiasters: 1600,
              walletInPiasters: 1600,
              createdAt: _now,
            ),
          ),
        ),
      );
      expect(find.textContaining('Earning'), findsOneWidget);
      expect(find.text('+EGP 16'), findsOneWidget);
    });
  });

  group('the wallet card', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await configureTestDependencies(signedIn: true);
    });
    tearDown(getIt.reset);

    testWidgets('a positive balance asks to withdraw and then waits', (
      tester,
    ) async {
      await pumpLocalized(
        tester,
        BlocProvider<RiderWalletCubit>(
          create: (_) => getIt<RiderWalletCubit>()..load(),
          child: const Scaffold(
            body: SingleChildScrollView(child: RiderWalletCard()),
          ),
        ),
      );
      expect(find.text('Your balance'), findsOneWidget);
      expect(find.text('EGP 125'), findsOneWidget);

      await tester.tap(find.text('Ask to withdraw'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '200');
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      // More than the balance: the sheet stays with the reason.
      expect(
        find.text('Enter an amount from EGP 1 up to your balance.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), '50');
      await tester.tap(find.text('Send request'));
      await tester.pumpAndSettle();
      expect(find.text('Withdrawal request sent'), findsOneWidget);
      expect(
        find.text('Your withdrawal of EGP 50 is waiting for approval'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Ask to withdraw'), findsOneWidget);
    });
  });
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';

/// The rider's wallet and their latest statement lines, read together.
typedef RiderWalletData = ({RiderWallet wallet, List<LedgerEntry> entries});

/// ViewModel for the rider's wallet card and statement, and their
/// withdrawals.
final class RiderWalletCubit extends LoadCubit<RiderWalletData> {
  RiderWalletCubit(
    this._getWallet,
    this._getLedger,
    this._requestWithdrawal,
    this._cancelWithdrawal,
  );

  final GetRiderWalletUseCase _getWallet;
  final GetRiderLedgerUseCase _getLedger;
  final RequestWithdrawalUseCase _requestWithdrawal;
  final CancelWithdrawalUseCase _cancelWithdrawal;

  @override
  Future<Either<Failure, RiderWalletData>> request() async {
    final (wallet, entries) = await (_getWallet(), _getLedger()).wait;
    return wallet.flatMap((w) => entries.map((e) => (wallet: w, entries: e)));
  }

  /// Asks the admin for [amountInPiasters]; null when it worked.
  Future<Failure?> requestWithdrawal(int amountInPiasters) async {
    final LoadState<RiderWalletData> current = state;
    if (current is! Loaded<RiderWalletData>) {
      return const ValidationFailure('withdraw');
    }
    return _reloadAfter(
      await _requestWithdrawal(current.data.wallet, amountInPiasters),
    );
  }

  /// Takes back the waiting withdrawal; null when it worked.
  Future<Failure?> cancelWithdrawal() async =>
      _reloadAfter(await _cancelWithdrawal());

  Future<Failure?> _reloadAfter(Either<Failure, Unit> result) async {
    final Failure? failure = result.fold((f) => f, (_) => null);
    if (failure == null) await load(silent: true);
    return failure;
  }
}

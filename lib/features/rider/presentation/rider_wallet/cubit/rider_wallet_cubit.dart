import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';

/// The rider's wallet and their latest statement lines, read together.
typedef RiderWalletData = ({RiderWallet wallet, List<LedgerEntry> entries});

/// ViewModel for the rider's wallet card and statement, and their withdrawals.
final class RiderWalletCubit extends LoadCubit<RiderWalletData> {
  RiderWalletCubit();

  final RiderService _service = RiderService();

  @override
  Future<RiderWalletData> request() async {
    final (RiderWallet wallet, List<LedgerEntry> entries) = await (
      _service.getWallet(),
      _service.getLedger(),
    ).wait;
    return (wallet: wallet, entries: entries);
  }

  Future<Failure?> requestWithdrawal(int amountInPiasters) async {
    final LoadState<RiderWalletData> current = state;
    if (current is! Loaded<RiderWalletData>) {
      return const ValidationFailure('withdraw');
    }
    return _reloadAfter(
      () => _service.requestWithdrawal(current.data.wallet, amountInPiasters),
    );
  }

  Future<Failure?> cancelWithdrawal() =>
      _reloadAfter(_service.cancelWithdrawal);

  Future<Failure?> _reloadAfter(Future<void> Function() action) async {
    try {
      await action();
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      return toFailure(error);
    }
  }
}

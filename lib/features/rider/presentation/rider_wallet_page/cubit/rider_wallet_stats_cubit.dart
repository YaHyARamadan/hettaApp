import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';

/// ViewModel for the wallet dashboard: the rider's money over the chosen
/// [period], read again when they pick another one.
final class RiderWalletStatsCubit extends LoadCubit<RiderWalletStats> {
  RiderWalletStatsCubit(this._getStats);

  final GetRiderWalletStatsUseCase _getStats;

  StatsPeriod _period = StatsPeriod.week;
  StatsPeriod get period => _period;

  /// Reads the current period. If the rider picked another one while it
  /// was on its way, the answer is old: read the new period instead, so
  /// a slow reply never shows under the wrong period.
  @override
  Future<Either<Failure, RiderWalletStats>> request() async {
    while (true) {
      final StatsPeriod asked = _period;
      final Either<Failure, RiderWalletStats> result = await _getStats(asked);
      if (asked == _period || isClosed) return result;
    }
  }

  /// Shows [period]: the dashboard turns to its skeleton (so the picker
  /// moves at once) until the period's numbers arrive.
  Future<void> choose(StatsPeriod period) async {
    if (period == _period && state is Loaded<RiderWalletStats>) return;
    _period = period;
    await load();
  }
}

import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/rider/data/rider_service.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';

/// ViewModel for the wallet dashboard: the rider's money over the chosen [period].
final class RiderWalletStatsCubit extends LoadCubit<RiderWalletStats> {
  RiderWalletStatsCubit();

  final RiderService _service = RiderService();

  StatsPeriod _period = StatsPeriod.week;
  StatsPeriod get period => _period;

  @override
  Future<RiderWalletStats> request() async {
    while (true) {
      final StatsPeriod asked = _period;
      final RiderWalletStats result = await _service.getWalletStats(asked);
      if (asked == _period || isClosed) return result;
    }
  }

  Future<void> choose(StatsPeriod period) async {
    if (period == _period && state is Loaded<RiderWalletStats>) return;
    _period = period;
    await load();
  }
}

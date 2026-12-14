import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';

/// ViewModel for the admin's profit statistics; the period is chosen with
/// [setPeriod].
final class DeliveryStatsCubit extends LoadCubit<DeliveryStats> {
  DeliveryStatsCubit(this._get);

  final GetDeliveryStatsUseCase _get;

  StatsPeriod _period = StatsPeriod.month;
  StatsPeriod get period => _period;

  Future<void> setPeriod(StatsPeriod period) async {
    if (period == _period) return;
    _period = period;
    await load();
  }

  @override
  Future<Either<Failure, DeliveryStats>> request() => _get(_period);
}

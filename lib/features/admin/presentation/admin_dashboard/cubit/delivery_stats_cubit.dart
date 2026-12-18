import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_finance_service.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';

final class DeliveryStatsCubit extends LoadCubit<DeliveryStats> {
  DeliveryStatsCubit();

  final AdminFinanceService _service = AdminFinanceService();
  StatsPeriod _period = StatsPeriod.month;

  StatsPeriod get period => _period;

  Future<void> setPeriod(StatsPeriod period) async {
    if (period == _period) return;
    _period = period;
    await load();
  }

  @override
  Future<DeliveryStats> request() => _service.getStats(_period);
}

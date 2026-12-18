import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/data/admin_finance_service.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';

final class DeliveryPricingCubit extends LoadCubit<DeliveryPricing> {
  DeliveryPricingCubit();

  final AdminFinanceService _service = AdminFinanceService();

  @override
  Future<DeliveryPricing> request() => _service.getPricing();

  Future<Failure?> save(DeliveryPricing pricing) async {
    try {
      await _service.savePricing(pricing);
      if (!isClosed) await load(silent: true);
      return null;
    } catch (error) {
      if (!isClosed) await load(silent: true);
      return toFailure(error);
    }
  }
}

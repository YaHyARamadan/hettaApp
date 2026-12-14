import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/admin/domain/entities/delivery_pricing.dart';
import 'package:hetta/features/admin/domain/usecases/admin_finance_usecases.dart';

/// ViewModel for the delivery pricing the admin sets.
final class DeliveryPricingCubit extends LoadCubit<DeliveryPricing> {
  DeliveryPricingCubit(this._get, this._save);

  final GetDeliveryPricingUseCase _get;
  final SaveDeliveryPricingUseCase _save;

  @override
  Future<Either<Failure, DeliveryPricing>> request() => _get();

  /// Saves [pricing], then reloads. Returns the failure, if any.
  Future<Failure?> save(DeliveryPricing pricing) async {
    final result = await _save(pricing);
    if (isClosed) return null;
    await load(silent: true);
    return result.getLeft().toNullable();
  }
}

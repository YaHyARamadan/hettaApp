import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';

class GetOrderTrackingUseCase {
  const GetOrderTrackingUseCase(this._repository);

  final OrderTrackingRepository _repository;

  Future<Either<Failure, OrderTracking>> call({
    required String orderId,
    required String languageCode,
  }) => _repository.getOrderTracking(
    orderId: orderId,
    languageCode: languageCode,
  );
}

/// The customer's answer to more money: a new total (with its change id)
/// or, on databases without price changes, the rider's extra fee.
class RespondToExtraFeeUseCase {
  const RespondToExtraFeeUseCase(this._repository);

  final OrderTrackingRepository _repository;

  Future<Either<Failure, Unit>> call(
    String orderId, {
    required bool accept,
    String? priceChangeId,
  }) => priceChangeId == null
      ? _repository.respondToFee(orderId, accept: accept)
      : _repository.respondToPrice(priceChangeId, accept: accept);
}

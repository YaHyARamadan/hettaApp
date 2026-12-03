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

class RespondToExtraFeeUseCase {
  const RespondToExtraFeeUseCase(this._repository);

  final OrderTrackingRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, {required bool accept}) =>
      _repository.respondToFee(orderId, accept: accept);
}

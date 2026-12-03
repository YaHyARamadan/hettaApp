import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

class GetRiderOrdersUseCase {
  const GetRiderOrdersUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, List<StaffOrder>>> call() => _repository.getOrders();
}

class ClaimOrderUseCase {
  const ClaimOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(
    String orderId, {
    int extraFeeInPiasters = 0,
  }) => _repository.claim(orderId, extraFeeInPiasters: extraFeeInPiasters);
}

class PickUpOrderUseCase {
  const PickUpOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.pickUp(orderId);
}

class DeliverOrderUseCase {
  const DeliverOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.deliver(orderId);
}

class ShareRiderLocationUseCase {
  const ShareRiderLocationUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(GeoPoint point) =>
      _repository.shareLocation(point);
}

class RejectOrderUseCase {
  const RejectOrderUseCase(this._repository);

  final RiderRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.reject(orderId);
}

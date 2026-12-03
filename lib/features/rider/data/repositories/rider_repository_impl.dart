import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

final class RiderRepositoryImpl implements RiderRepository {
  const RiderRepositoryImpl(this._source);

  final RiderRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<StaffOrder>>> getOrders() =>
      guardRequest(_source.getOrders);

  @override
  Future<Either<Failure, Unit>> claim(
    String orderId, {
    int extraFeeInPiasters = 0,
  }) => _done(() => _source.claim(orderId, extraFeeInPiasters));

  @override
  Future<Either<Failure, Unit>> reject(String orderId) =>
      _done(() => _source.reject(orderId));

  @override
  Future<Either<Failure, Unit>> pickUp(String orderId) =>
      _done(() => _source.updateStatus(orderId, OrderStatus.onTheWay.name));

  @override
  Future<Either<Failure, Unit>> deliver(String orderId) =>
      _done(() => _source.updateStatus(orderId, OrderStatus.delivered.name));

  @override
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point) =>
      _done(() => _source.shareLocation(point.latitude, point.longitude));
}

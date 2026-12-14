import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';

final class OrderTrackingRepositoryImpl implements OrderTrackingRepository {
  const OrderTrackingRepositoryImpl(this._dataSource);

  final OrderTrackingRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, OrderTracking>> getOrderTracking({
    required String orderId,
    required String languageCode,
  }) => guardRequest(() async {
    final model = await _dataSource.getOrderTracking(
      orderId: orderId,
      languageCode: languageCode,
    );
    return model.toEntity();
  });

  @override
  Future<Either<Failure, Unit>> respondToPrice(
    String changeId, {
    required bool accept,
  }) => guardRequest(() async {
    await _dataSource.respondToPrice(changeId, accept: accept);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> respondToFee(
    String orderId, {
    required bool accept,
  }) => guardRequest(() async {
    await _dataSource.respondToFee(orderId, accept: accept);
    return unit;
  });
}

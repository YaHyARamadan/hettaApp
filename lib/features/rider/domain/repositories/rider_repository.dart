import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

/// A rider's work: open orders to take and their own deliveries.
abstract interface class RiderRepository {
  Future<Either<Failure, List<StaffOrder>>> getOrders();

  /// Takes an open order. Fails when another rider took it first.
  Future<Either<Failure, Unit>> claim(
    String orderId, {
    int extraFeeInPiasters = 0,
  });

  /// Hides an open order from this rider.
  Future<Either<Failure, Unit>> reject(String orderId);

  /// The rider has the order and is driving to the customer.
  Future<Either<Failure, Unit>> pickUp(String orderId);

  Future<Either<Failure, Unit>> deliver(String orderId);

  /// Shares where the rider is, so customers can follow them on the map.
  Future<Either<Failure, Unit>> shareLocation(GeoPoint point);
}

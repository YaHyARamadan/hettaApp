import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';

abstract interface class OrderTrackingRepository {
  Future<Either<Failure, OrderTracking>> getOrderTracking({
    required String orderId,
    required String languageCode,
  });

  /// Accepts or declines a new total the rider asked for.
  Future<Either<Failure, Unit>> respondToPrice(
    String changeId, {
    required bool accept,
  });

  /// Accepts or declines the extra fee the rider asked for.
  Future<Either<Failure, Unit>> respondToFee(
    String orderId, {
    required bool accept,
  });
}

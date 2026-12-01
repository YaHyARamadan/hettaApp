import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';

abstract interface class OrderTrackingRepository {
  Future<Either<Failure, OrderTracking>> getOrderTracking({
    required String orderId,
    required String languageCode,
  });
}

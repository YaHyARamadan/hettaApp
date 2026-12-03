import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';

abstract interface class OrdersRepository {
  /// The signed-in user's orders, newest first.
  Future<Either<Failure, List<OrderSummary>>> getOrders();

  Future<Either<Failure, OrderDetails>> getOrderDetails(String orderId);

  /// Rates a delivered order from 1 to 5 stars.
  Future<Either<Failure, Unit>> rateOrder(String orderId, int stars);

  /// Deletes the delivered and cancelled orders; returns how many went.
  Future<Either<Failure, int>> clearHistory();

  /// Cancels an order the shop hasn't sent out yet.
  Future<Either<Failure, Unit>> cancelOrder(String orderId);
}

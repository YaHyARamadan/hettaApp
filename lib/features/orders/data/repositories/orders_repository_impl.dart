import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/domain/repositories/orders_repository.dart';

final class OrdersRepositoryImpl implements OrdersRepository {
  const OrdersRepositoryImpl(this._dataSource);

  final OrdersRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<OrderSummary>>> getOrders() =>
      guardRequest(_dataSource.getOrders);

  @override
  Future<Either<Failure, OrderDetails>> getOrderDetails(String orderId) =>
      guardRequest(() => _dataSource.getOrderDetails(orderId));

  @override
  Future<Either<Failure, Unit>> rateOrder(String orderId, int stars) =>
      guardRequest(() async {
        await _dataSource.rateOrder(orderId, stars);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> cancelOrder(String orderId) =>
      guardRequest(() async {
        await _dataSource.cancelOrder(orderId);
        return unit;
      });

  @override
  Future<Either<Failure, int>> clearHistory() =>
      guardRequest(_dataSource.clearHistory);
}

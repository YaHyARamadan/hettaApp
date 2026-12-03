import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/orders/domain/entities/order_details.dart';
import 'package:hetta/features/orders/domain/entities/order_summary.dart';
import 'package:hetta/features/orders/domain/repositories/orders_repository.dart';

class GetOrdersUseCase {
  const GetOrdersUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, List<OrderSummary>>> call() => _repository.getOrders();
}

class GetOrderDetailsUseCase {
  const GetOrderDetailsUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, OrderDetails>> call(String orderId) =>
      _repository.getOrderDetails(orderId);
}

class RateOrderUseCase {
  const RateOrderUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, int stars) =>
      _repository.rateOrder(orderId, stars);
}

class ClearOrderHistoryUseCase {
  const ClearOrderHistoryUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, int>> call() => _repository.clearHistory();
}

class CancelOrderUseCase {
  const CancelOrderUseCase(this._repository);

  final OrdersRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId) =>
      _repository.cancelOrder(orderId);
}

/// A product to add back to the cart, and how many.
final class ReorderLine {
  const ReorderLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;
}

/// Turns a past order into cart lines at today's catalog prices. Sizes and
/// add-ons aren't restored: each product comes back in its standard form.
class ReorderUseCase {
  const ReorderUseCase(this._catalog);

  final CatalogRepository _catalog;

  Future<Either<Failure, List<ReorderLine>>> call(
    OrderDetails order, {
    required String languageCode,
  }) async {
    final results = await Future.wait([
      for (final OrderLine line in order.lines)
        _catalog.getProductDetails(
          productId: line.productId,
          languageCode: languageCode,
        ),
    ]);
    final List<ReorderLine> lines = [];
    for (int index = 0; index < results.length; index++) {
      final failure = results[index].getLeft().toNullable();
      if (failure != null) return Left(failure);
      lines.add(
        ReorderLine(
          product: results[index].toNullable()!.product,
          quantity: order.lines[index].quantity,
        ),
      );
    }
    return Right(lines);
  }
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/repositories/admin_order_repository.dart';

class GetOrderFileUseCase {
  const GetOrderFileUseCase(this._repository);

  final AdminOrderRepository _repository;

  Future<Either<Failure, OrderFile>> call(String orderId) =>
      _repository.file(orderId);
}

/// Cancels an open order. The customer and the rider read the reason.
class CancelOrderUseCase {
  const CancelOrderUseCase(this._repository);

  static const int minReason = 3;

  final AdminOrderRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, String reason) {
    final String why = reason.trim();
    if (why.length < minReason) {
      return Future.value(const Left(ValidationFailure('reason')));
    }
    return _repository.cancel(orderId, why);
  }
}

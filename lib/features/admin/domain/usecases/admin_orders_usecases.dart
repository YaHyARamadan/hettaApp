import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';

class GetAllOrdersUseCase {
  const GetAllOrdersUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, List<StaffOrder>>> call() => _repository.getOrders();
}

class SetOrderStatusUseCase {
  const SetOrderStatusUseCase(this._repository);

  final AdminRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, OrderStatus status) =>
      _repository.setOrderStatus(orderId, status);
}

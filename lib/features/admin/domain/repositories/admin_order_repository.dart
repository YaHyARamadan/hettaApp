import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';

/// One order as the admin checks it, and stepping in.
abstract interface class AdminOrderRepository {
  Future<Either<Failure, OrderFile>> file(String orderId);
  Future<Either<Failure, Unit>> cancel(String orderId, String reason);
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/admin/data/datasources/admin_order_datasource.dart';
import 'package:hetta/features/admin/domain/entities/order_file.dart';
import 'package:hetta/features/admin/domain/repositories/admin_order_repository.dart';

final class AdminOrderRepositoryImpl implements AdminOrderRepository {
  const AdminOrderRepositoryImpl(this._source);

  final AdminOrderDataSource _source;

  @override
  Future<Either<Failure, OrderFile>> file(String orderId) =>
      guardRequest(() => _source.file(orderId));

  @override
  Future<Either<Failure, Unit>> cancel(String orderId, String reason) =>
      guardRequest(() async {
        await _source.cancel(orderId, reason);
        return unit;
      });
}

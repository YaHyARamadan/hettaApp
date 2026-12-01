import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';

final class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._dataSource);

  final PaymentRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<PaymentMethod>>> getPaymentMethods() =>
      guardRequest(() async {
        final models = await _dataSource.getPaymentMethods();
        return [
          for (final model in models)
            if (model.toEntity() case final PaymentMethod method) method,
        ];
      });

  @override
  Future<Either<Failure, String>> confirmPayment({required String methodId}) =>
      guardRequest(() => _dataSource.confirmPayment(methodId: methodId));
}

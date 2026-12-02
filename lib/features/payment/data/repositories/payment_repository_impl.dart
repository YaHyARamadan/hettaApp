import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/domain/entities/payment_method.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';

final class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._dataSource, this._localStorage);

  final PaymentRemoteDataSource _dataSource;
  final LocalStorage _localStorage;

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
  String? preferredMethodId() => _localStorage.getPreferredPaymentMethod();

  @override
  Future<void> setPreferredMethod(String methodId) =>
      _localStorage.setPreferredPaymentMethod(methodId);
}

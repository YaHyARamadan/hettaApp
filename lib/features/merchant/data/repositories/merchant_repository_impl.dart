import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/data/datasources/merchant_remote_datasource.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/domain/repositories/merchant_repository.dart';

final class MerchantRepositoryImpl implements MerchantRepository {
  const MerchantRepositoryImpl(this._source);

  final MerchantRemoteDataSource _source;

  Future<Either<Failure, Unit>> _done(Future<void> Function() call) =>
      guardRequest(() async {
        await call();
        return unit;
      });

  @override
  Future<Either<Failure, List<MyStore>>> myStores() =>
      guardRequest(_source.myStores);

  @override
  Future<Either<Failure, List<StoreOrder>>> orders(String storeId) =>
      guardRequest(() => _source.orders(storeId));

  @override
  Future<Either<Failure, Unit>> answer(
    String orderId, {
    required bool accept,
  }) => _done(() => _source.answer(orderId, accept));

  @override
  Future<Either<Failure, List<StoreMember>>> team(String storeId) =>
      guardRequest(() => _source.team(storeId));

  @override
  Future<Either<Failure, Unit>> addStaff(
    String storeId,
    NewStaffAccount account,
  ) => _done(() => _source.addStaff(storeId, account));

  @override
  Future<Either<Failure, Unit>> removeStaff(String storeId, String userId) =>
      _done(() => _source.removeStaff(storeId, userId));
}

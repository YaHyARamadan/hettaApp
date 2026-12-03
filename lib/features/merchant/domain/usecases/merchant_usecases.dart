import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/admin/admin.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/domain/repositories/merchant_repository.dart';

class GetMyStoresUseCase {
  const GetMyStoresUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, List<MyStore>>> call() => _repository.myStores();
}

class GetStoreOrdersUseCase {
  const GetStoreOrdersUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, List<StoreOrder>>> call(String storeId) =>
      _repository.orders(storeId);
}

class AnswerStoreOrderUseCase {
  const AnswerStoreOrderUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, Unit>> call(String orderId, {required bool accept}) =>
      _repository.answer(orderId, accept: accept);
}

class GetStoreTeamUseCase {
  const GetStoreTeamUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, List<StoreMember>>> call(String storeId) =>
      _repository.team(storeId);
}

class AddStoreStaffUseCase {
  const AddStoreStaffUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, Unit>> call(String storeId, NewStaffAccount account) {
    if (account.name.trim().isEmpty ||
        !account.email.contains('@') ||
        account.password.length < 6) {
      return Future.value(
        const Left(ValidationFailure('Name, email and a 6+ password.')),
      );
    }
    return _repository.addStaff(storeId, account);
  }
}

class RemoveStoreStaffUseCase {
  const RemoveStoreStaffUseCase(this._repository);

  final MerchantRepository _repository;

  Future<Either<Failure, Unit>> call(String storeId, String userId) =>
      _repository.removeStaff(storeId, userId);
}

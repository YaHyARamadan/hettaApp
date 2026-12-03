import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';

class SetDefaultAddressUseCase {
  const SetDefaultAddressUseCase(this._repository);

  final AddressRepository _repository;

  Future<Either<Failure, Unit>> call(String addressId) =>
      _repository.setDefaultAddress(addressId);
}

class DeleteAddressUseCase {
  const DeleteAddressUseCase(this._repository);

  final AddressRepository _repository;

  Future<Either<Failure, Unit>> call(String addressId) =>
      _repository.deleteAddress(addressId);
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';

class AddAddressUseCase {
  const AddAddressUseCase(this._repository);

  final AddressRepository _repository;

  Future<Either<Failure, Address>> call(NewAddress address) =>
      _repository.addAddress(address);
}

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';

abstract interface class AddressRepository {
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  });

  /// Makes [addressId] the only default address.
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId);

  /// Removes [addressId].
  Future<Either<Failure, Unit>> deleteAddress(String addressId);

  /// Saves [address] for the signed-in user and returns it with its id.
  Future<Either<Failure, Address>> addAddress(NewAddress address);
}

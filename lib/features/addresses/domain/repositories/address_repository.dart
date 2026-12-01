import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';

abstract interface class AddressRepository {
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  });
}

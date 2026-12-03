import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/models/address_model.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';

final class AddressRepositoryImpl implements AddressRepository {
  const AddressRepositoryImpl(this._dataSource);

  final AddressRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  }) => guardRequest(() async {
    final models = await _dataSource.getAddresses(languageCode: languageCode);
    return [for (final model in models) model.toEntity()];
  });

  @override
  Future<Either<Failure, Address>> addAddress(NewAddress address) =>
      guardRequest(() async {
        final model = await _dataSource.addAddress(
          NewAddressModel.fromEntity(address),
        );
        return model.toEntity();
      });

  @override
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId) =>
      guardRequest(() async {
        await _dataSource.setDefaultAddress(addressId);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) =>
      guardRequest(() async {
        await _dataSource.deleteAddress(addressId);
        return unit;
      });
}

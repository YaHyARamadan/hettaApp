import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/manage_address_usecases.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_state.dart';

Address _address(String id, {bool isDefault = false}) => Address(
  id: id,
  type: AddressType.other,
  label: id,
  street: '1 $id St',
  city: 'Alexandria',
  isDefault: isDefault,
);

final class _Repository implements AddressRepository {
  final List<Address> addresses = [
    _address('a', isDefault: true),
    _address('b'),
  ];
  Failure? failNext;

  @override
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  }) async => Right(List.of(addresses));

  @override
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId) async {
    if (failNext case final Failure failure) return Left(failure);
    for (int i = 0; i < addresses.length; i++) {
      final Address a = addresses[i];
      addresses[i] = _address(a.id, isDefault: a.id == addressId);
    }
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) async {
    if (failNext case final Failure failure) return Left(failure);
    addresses.removeWhere((a) => a.id == addressId);
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Address>> addAddress(NewAddress address) =>
      throw UnimplementedError();
}

AddressesCubit _cubit(_Repository repository) => AddressesCubit(
  GetAddressesUseCase(repository),
  SetDefaultAddressUseCase(repository),
  DeleteAddressUseCase(repository),
);

void main() {
  test('making an address the default reloads the list', () async {
    final repository = _Repository();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.makeDefault(_address('b'), 'en');

    final loaded = cubit.state as AddressesLoaded;
    expect(loaded.addresses.where((a) => a.isDefault).map((a) => a.id), ['b']);
  });

  test('deleting an address removes it from the list', () async {
    final repository = _Repository();
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.remove(_address('b'), 'en');

    final loaded = cubit.state as AddressesLoaded;
    expect(loaded.addresses.map((a) => a.id), ['a']);
  });

  test('a failed action shows the error state', () async {
    final repository = _Repository()..failNext = const ServerFailure('no');
    final cubit = _cubit(repository);
    addTearDown(cubit.close);
    await cubit.load('en');

    await cubit.remove(_address('a'), 'en');

    expect(cubit.state, isA<AddressesError>());
  });
}

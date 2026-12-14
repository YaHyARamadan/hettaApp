import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/manage_address_usecases.dart';
import 'package:hetta/features/addresses/presentation/addresses/addresses_screen.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';

import '../../helpers/pump_localized.dart';

final class _FakeAddressRepository implements AddressRepository {
  _FakeAddressRepository(this.result);

  Either<Failure, List<Address>> result;

  @override
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  }) async => result;

  @override
  Future<Either<Failure, Address>> addAddress(NewAddress address) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) async =>
      throw UnimplementedError();
}

const Address _home = Address(
  id: 'home',
  type: AddressType.home,
  label: 'Home',
  street: '123 Main Street',
  city: 'Alexandria, Egypt',
  isDefault: true,
);

const Address _work = Address(
  id: 'work',
  type: AddressType.work,
  label: 'Work',
  street: '45 Business Ave',
  city: 'Alexandria, Egypt',
  isDefault: false,
);

AddressesScreen _screen(_FakeAddressRepository repository) => AddressesScreen(
  cubit: AddressesCubit(
    GetAddressesUseCase(repository),
    SetDefaultAddressUseCase(repository),
    DeleteAddressUseCase(repository),
  ),
);

void main() {
  testWidgets('shows the addresses with the default badge', (tester) async {
    await pumpLocalized(
      tester,
      _screen(_FakeAddressRepository(const Right([_home, _work]))),
    );

    expect(find.bySemanticsLabel(RegExp('Your Addresses')), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Add New Address'), findsOneWidget);
  });

  testWidgets('shows the empty state when there are no addresses', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      _screen(_FakeAddressRepository(const Right([]))),
    );

    expect(find.textContaining("haven't added an address"), findsOneWidget);
  });

  testWidgets('error state retries and recovers', (tester) async {
    final repository = _FakeAddressRepository(
      const Left(NetworkFailure('offline')),
    );
    await pumpLocalized(tester, _screen(repository));

    expect(find.text('Try again'), findsOneWidget);

    repository.result = const Right([_home]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
  });
}

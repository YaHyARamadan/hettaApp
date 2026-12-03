import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/features/addresses/domain/entities/place.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/repositories/location_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/add_address_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_state.dart';

final class _FakeLocation implements LocationRepository {
  Either<Failure, GeoPoint> point = const Right(GeoPoint(30.0, 31.0));
  Either<Failure, Place> place = const Right(
    Place(point: GeoPoint(30.0, 31.0), street: '1 Nile St', city: 'Cairo'),
  );
  Either<Failure, List<Place>> found = const Right([]);
  int placeCalls = 0;
  final List<String> queries = [];

  @override
  Future<Either<Failure, GeoPoint>> currentPoint() async => point;

  @override
  Future<Either<Failure, Place>> placeAt(
    GeoPoint point, {
    required String languageCode,
  }) async {
    placeCalls++;
    return place;
  }

  @override
  Future<Either<Failure, List<Place>>> search(
    String query, {
    required String languageCode,
  }) async {
    queries.add(query);
    return found;
  }
}

final class _FakeAddresses implements AddressRepository {
  NewAddress? saved;
  Either<Failure, Address>? result;

  @override
  Future<Either<Failure, List<Address>>> getAddresses({
    required String languageCode,
  }) async => const Right([]);

  @override
  Future<Either<Failure, Address>> addAddress(NewAddress address) async {
    saved = address;
    return result ??
        Right(
          Address(
            id: 'new',
            type: address.type,
            label: address.label,
            street: address.street,
            city: address.city,
            isDefault: false,
          ),
        );
  }

  @override
  Future<Either<Failure, Unit>> setDefaultAddress(String addressId) async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Unit>> deleteAddress(String addressId) async =>
      throw UnimplementedError();
}

void main() {
  late _FakeLocation location;
  late _FakeAddresses addresses;
  late AddAddressCubit cubit;

  setUp(() {
    location = _FakeLocation();
    addresses = _FakeAddresses();
    cubit = AddAddressCubit(
      GetCurrentPointUseCase(location),
      GetPlaceAtUseCase(location),
      SearchPlacesUseCase(location),
      AddAddressUseCase(addresses),
      debounce: Duration.zero,
    );
  });

  tearDown(() => cubit.close());

  test('locate me moves the pin and fills in the address', () async {
    await cubit.locateMe('en');

    expect(cubit.state.point, const GeoPoint(30.0, 31.0));
    expect(cubit.state.street, '1 Nile St');
    expect(cubit.state.city, 'Cairo');
    expect(cubit.state.isLocating, isFalse);
    expect(cubit.state.moveToken, 1, reason: 'the map must jump to the point');
  });

  test('a denied permission is kept apart from other failures', () async {
    location.point = const Left(
      LocationFailure('denied', LocationProblem.deniedForever),
    );

    await cubit.locateMe('en');

    expect(cubit.state.locationFailure?.problem, LocationProblem.deniedForever);
    expect(cubit.state.failure, isNull);
    expect(cubit.state.point, defaultMapCenter, reason: 'pin stays put');
    expect(cubit.state.moveToken, 0);
  });

  test('dragging the pin looks the address up once it rests', () async {
    cubit.pinMoved(const GeoPoint(30.1, 31.1), 'en');
    expect(cubit.state.isResolving, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(location.placeCalls, 1);
    expect(cubit.state.street, '1 Nile St');
    expect(cubit.state.isResolving, isFalse);
    expect(cubit.state.moveToken, 0, reason: 'the user moved it, not us');
  });

  test('a search shorter than three letters finds nothing', () async {
    cubit.searchChanged('ab', 'en');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(location.queries, isEmpty);
  });

  test('a chosen suggestion moves the map and takes its address', () async {
    const Place place = Place(
      point: GeoPoint(31.2, 29.9),
      street: 'Mansheya Square',
      city: 'Alexandria',
    );
    location.found = const Right([place]);
    cubit.searchChanged('mansheya', 'en');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cubit.state.suggestions, [place]);

    cubit.suggestionChosen(place);

    expect(cubit.state.point, place.point);
    expect(cubit.state.street, 'Mansheya Square');
    expect(cubit.state.suggestions, isEmpty);
    expect(cubit.state.moveToken, 1);
    expect(location.placeCalls, 0, reason: 'the suggestion already has it');
  });

  test('save sends the address with the pin point, then reports it', () async {
    await cubit.locateMe('en');
    cubit.typeChanged(AddressType.work);

    await cubit.save('Work');

    expect(addresses.saved?.street, '1 Nile St');
    expect(addresses.saved?.type, AddressType.work);
    expect(addresses.saved?.point, const GeoPoint(30.0, 31.0));
    expect(cubit.state.saved?.id, 'new');
    expect(cubit.state.isSaving, isFalse);
  });

  test('save does nothing without a street', () async {
    await cubit.save('Home');
    expect(addresses.saved, isNull);
  });

  test('a failed save keeps the form and shows the failure', () async {
    await cubit.locateMe('en');
    addresses.result = const Left(ServerFailure('boom'));

    await cubit.save('Home');

    expect(cubit.state.failure, isA<ServerFailure>());
    expect(cubit.state.saved, isNull);
    expect(cubit.state.street, '1 Nile St');
  });

  test('closing while the location is read does not throw', () async {
    final Future<void> pending = cubit.locateMe('en');
    await cubit.close();
    await expectLater(pending, completes);
  });
}

import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/data/datasources/address_mock_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_supabase_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geolocator_device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/location_mock_datasources.dart';
import 'package:hetta/features/addresses/data/datasources/nominatim_geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/location_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/location_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/add_address_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// [useDeviceServices] picks the real GPS and the OpenStreetMap geocoder;
/// without it the location is a fixed spot in Alexandria (tests, previews).
void registerAddressesFeature(
  GetIt getIt, {
  SupabaseClient? supabase,
  bool useDeviceServices = false,
}) {
  getIt
    ..registerLazySingleton<AddressRemoteDataSource>(
      () => supabase == null
          ? AddressMockDataSource()
          : AddressSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(getIt<AddressRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetAddressesUseCase(getIt<AddressRepository>()),
    )
    ..registerLazySingleton<DeviceLocationDataSource>(
      () => useDeviceServices
          ? const GeolocatorDeviceLocationDataSource()
          : const DeviceLocationMockDataSource(),
    )
    ..registerLazySingleton<GeocodingDataSource>(
      () => useDeviceServices
          ? NominatimGeocodingDataSource()
          : const GeocodingMockDataSource(),
    )
    ..registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(
        getIt<DeviceLocationDataSource>(),
        getIt<GeocodingDataSource>(),
      ),
    )
    ..registerLazySingleton(() => AddAddressUseCase(getIt<AddressRepository>()))
    ..registerLazySingleton(
      () => GetCurrentPointUseCase(getIt<LocationRepository>()),
    )
    ..registerLazySingleton(
      () => GetPlaceAtUseCase(getIt<LocationRepository>()),
    )
    ..registerLazySingleton(
      () => SearchPlacesUseCase(getIt<LocationRepository>()),
    )
    ..registerFactory(() => AddressesCubit(getIt<GetAddressesUseCase>()))
    ..registerFactory(
      () => AddAddressCubit(
        getIt<GetCurrentPointUseCase>(),
        getIt<GetPlaceAtUseCase>(),
        getIt<SearchPlacesUseCase>(),
        getIt<AddAddressUseCase>(),
      ),
    );
}

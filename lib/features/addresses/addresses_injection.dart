import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_supabase_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geolocator_device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/nominatim_geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/location_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/location_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/add_address_usecase.dart';
import 'package:hetta/features/addresses/domain/usecases/manage_address_usecases.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/addresses/presentation/add_address/cubit/add_address_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerAddressesFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<AddressRemoteDataSource>(
      () => AddressSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(getIt<AddressRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetAddressesUseCase(getIt<AddressRepository>()),
    )
    ..registerLazySingleton<DeviceLocationDataSource>(
      () => const GeolocatorDeviceLocationDataSource(),
    )
    ..registerLazySingleton<GeocodingDataSource>(
      NominatimGeocodingDataSource.new,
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
    ..registerLazySingleton(
      () => SetDefaultAddressUseCase(getIt<AddressRepository>()),
    )
    ..registerLazySingleton(
      () => DeleteAddressUseCase(getIt<AddressRepository>()),
    )
    ..registerFactory(
      () => AddressesCubit(
        getIt<GetAddressesUseCase>(),
        getIt<SetDefaultAddressUseCase>(),
        getIt<DeleteAddressUseCase>(),
      ),
    )
    ..registerFactory(
      () => AddAddressCubit(
        getIt<GetCurrentPointUseCase>(),
        getIt<GetPlaceAtUseCase>(),
        getIt<SearchPlacesUseCase>(),
        getIt<AddAddressUseCase>(),
      ),
    );
}

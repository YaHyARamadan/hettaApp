import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/data/datasources/address_mock_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_supabase_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerAddressesFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<AddressRemoteDataSource>(
      () => supabase == null
          ? const AddressMockDataSource()
          : AddressSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<AddressRepository>(
      () => AddressRepositoryImpl(getIt<AddressRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetAddressesUseCase(getIt<AddressRepository>()),
    )
    ..registerFactory(() => AddressesCubit(getIt<GetAddressesUseCase>()));
}

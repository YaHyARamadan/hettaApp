import 'package:get_it/get_it.dart';
import 'package:hetta/features/merchant/data/datasources/merchant_remote_datasource.dart';
import 'package:hetta/features/merchant/data/repositories/merchant_repository_impl.dart';
import 'package:hetta/features/merchant/domain/repositories/merchant_repository.dart';
import 'package:hetta/features/merchant/domain/usecases/merchant_usecases.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/my_stores_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_orders_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_profile_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_team_cubit.dart';
import 'package:hetta/features/places/places.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerMerchantFeature(GetIt getIt, {required SupabaseClient supabase}) {
  MerchantRepository repo() => getIt<MerchantRepository>();
  getIt
    ..registerLazySingleton<MerchantRemoteDataSource>(
      () => MerchantSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<MerchantRepository>(
      () => MerchantRepositoryImpl(getIt<MerchantRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetMyStoresUseCase(repo()))
    ..registerLazySingleton(() => GetStoreOrdersUseCase(repo()))
    ..registerLazySingleton(() => AnswerStoreOrderUseCase(repo()))
    ..registerLazySingleton(() => GetStoreTeamUseCase(repo()))
    ..registerLazySingleton(() => AddStoreStaffUseCase(repo()))
    ..registerLazySingleton(() => RemoveStoreStaffUseCase(repo()))
    ..registerFactory(() => MyStoresCubit(getIt<GetMyStoresUseCase>()))
    ..registerFactoryParam<StoreOrdersCubit, String, void>(
      (storeId, _) => StoreOrdersCubit(
        getIt<GetStoreOrdersUseCase>(),
        getIt<AnswerStoreOrderUseCase>(),
        storeId,
      ),
    )
    ..registerFactoryParam<StoreTeamCubit, String, void>(
      (storeId, _) => StoreTeamCubit(
        getIt<GetStoreTeamUseCase>(),
        getIt<AddStoreStaffUseCase>(),
        getIt<RemoveStoreStaffUseCase>(),
        storeId,
      ),
    )
    ..registerFactoryParam<StoreProfileCubit, String, void>(
      (storeId, _) => StoreProfileCubit(
        getIt<GetPlaceUseCase>(),
        getIt<SavePlaceUseCase>(),
        storeId,
      ),
    );
}

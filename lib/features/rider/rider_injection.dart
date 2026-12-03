import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:hetta/features/rider/data/repositories/rider_repository_impl.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerRiderFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<RiderRemoteDataSource>(
      () => RiderSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<RiderRepository>(
      () => RiderRepositoryImpl(getIt<RiderRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetRiderOrdersUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(() => ClaimOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(() => PickUpOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(() => DeliverOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(() => RejectOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(
      () => ShareRiderLocationUseCase(getIt<RiderRepository>()),
    )
    ..registerFactory(
      () => RiderOrdersCubit(
        getIt<GetRiderOrdersUseCase>(),
        getIt<ClaimOrderUseCase>(),
        getIt<PickUpOrderUseCase>(),
        getIt<DeliverOrderUseCase>(),
        getIt<RejectOrderUseCase>(),
        getIt<GetCurrentPointUseCase>(),
        getIt<ShareRiderLocationUseCase>(),
      ),
    );
}

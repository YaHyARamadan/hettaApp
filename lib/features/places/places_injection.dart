import 'package:get_it/get_it.dart';
import 'package:hetta/features/places/data/datasources/places_remote_datasource.dart';
import 'package:hetta/features/places/data/repositories/places_repository_impl.dart';
import 'package:hetta/features/places/domain/repositories/places_repository.dart';
import 'package:hetta/features/places/domain/usecases/places_usecases.dart';
import 'package:hetta/features/places/presentation/cubit/nearby_places_cubit.dart';
import 'package:hetta/features/places/presentation/cubit/places_cubit.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerPlacesFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<PlacesRemoteDataSource>(
      () => PlacesSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<PlacesRepository>(
      () => PlacesRepositoryImpl(getIt<PlacesRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetPlacesUseCase(getIt<PlacesRepository>()))
    ..registerLazySingleton(() => SavePlaceUseCase(getIt<PlacesRepository>()))
    ..registerLazySingleton(() => DeletePlaceUseCase(getIt<PlacesRepository>()))
    ..registerLazySingleton(() => GetPlaceUseCase(getIt<PlacesRepository>()))
    ..registerLazySingleton(
      () => GetNearbyPlacesUseCase(getIt<PlacesRepository>()),
    )
    ..registerFactoryParam<NearbyPlacesCubit, GeoPoint?, void>(
      (from, _) => NearbyPlacesCubit(getIt<GetNearbyPlacesUseCase>(), from),
    )
    ..registerFactoryParam<PlacesCubit, String?, void>(
      (categoryId, _) => PlacesCubit(
        getIt<GetPlacesUseCase>(),
        getIt<SavePlaceUseCase>(),
        getIt<DeletePlaceUseCase>(),
        categoryId: categoryId,
      ),
    );
}

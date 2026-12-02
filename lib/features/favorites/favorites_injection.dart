import 'package:get_it/get_it.dart';
import 'package:hetta/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:hetta/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:hetta/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:hetta/features/favorites/domain/usecases/favorites_usecases.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Favorites are app-wide (a heart on the product page and the favorites
/// screen share them), so the cubit is a singleton provided at the root.
void registerFavoritesFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<FavoritesRemoteDataSource>(
      () => supabase == null
          ? FavoritesMockDataSource()
          : FavoritesSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(getIt<FavoritesRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetFavoritesUseCase(getIt<FavoritesRepository>()),
    )
    ..registerLazySingleton(
      () => AddFavoriteUseCase(getIt<FavoritesRepository>()),
    )
    ..registerLazySingleton(
      () => RemoveFavoriteUseCase(getIt<FavoritesRepository>()),
    )
    ..registerLazySingleton<FavoritesCubit>(
      () => FavoritesCubit(
        getIt<GetFavoritesUseCase>(),
        getIt<AddFavoriteUseCase>(),
        getIt<RemoveFavoriteUseCase>(),
      ),
      dispose: (cubit) => cubit.close(),
    );
}

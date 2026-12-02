import 'package:get_it/get_it.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/search/data/datasources/search_mock_datasource.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:hetta/features/search/data/datasources/search_supabase_datasource.dart';
import 'package:hetta/features/search/data/repositories/search_repository_impl.dart';
import 'package:hetta/features/search/domain/repositories/search_repository.dart';
import 'package:hetta/features/search/domain/usecases/get_popular_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/recent_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/search_products_usecase.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerSearchFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SearchRemoteDataSource>(
      () => supabase == null
          ? const SearchMockDataSource()
          : SearchSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<SearchRepository>(
      () => SearchRepositoryImpl(
        getIt<SearchRemoteDataSource>(),
        getIt<LocalStorage>(),
      ),
    )
    ..registerLazySingleton(
      () => GetPopularSearchesUseCase(getIt<SearchRepository>()),
    )
    ..registerLazySingleton(
      () => SearchProductsUseCase(getIt<SearchRepository>()),
    )
    ..registerLazySingleton(
      () => RecentSearchesUseCase(getIt<SearchRepository>()),
    )
    ..registerFactory(
      () => SearchCubit(
        getIt<GetPopularSearchesUseCase>(),
        getIt<SearchProductsUseCase>(),
        getIt<RecentSearchesUseCase>(),
      ),
    );
}

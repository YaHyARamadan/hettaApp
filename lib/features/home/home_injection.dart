import 'package:get_it/get_it.dart';
import 'package:hetta/features/home/data/datasources/home_mock_datasource.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/data/datasources/home_supabase_datasource.dart';
import 'package:hetta/features/home/data/repositories/home_repository_impl.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/home/cubit/home_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerHomeFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => supabase == null
          ? const HomeMockDataSource()
          : HomeSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(getIt<HomeRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetHomeUseCase(getIt<HomeRepository>()))
    ..registerFactory(() => HomeCubit(getIt<GetHomeUseCase>()));
}

import 'package:get_it/get_it.dart';
import 'package:hetta/features/support/data/datasources/support_remote_datasource.dart';
import 'package:hetta/features/support/data/repositories/support_repository_impl.dart';
import 'package:hetta/features/support/domain/repositories/support_repository.dart';
import 'package:hetta/features/support/domain/usecases/get_support_contacts_usecase.dart';
import 'package:hetta/features/support/presentation/support/cubit/support_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerSupportFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<SupportRemoteDataSource>(
      () => SupportSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<SupportRepository>(
      () => SupportRepositoryImpl(getIt<SupportRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetSupportContactsUseCase(getIt<SupportRepository>()),
    )
    ..registerFactory(() => SupportCubit(getIt<GetSupportContactsUseCase>()));
}

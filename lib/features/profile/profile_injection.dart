import 'package:get_it/get_it.dart';
import 'package:hetta/features/auth/domain/usecases/logout_usecase.dart';
import 'package:hetta/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:hetta/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:hetta/features/profile/domain/repositories/profile_repository.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_cubit.dart';
import 'package:hetta/features/profile/presentation/profile/cubit/profile_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Profile, editing it, and logging out (through the auth feature).
void registerProfileFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(getIt<ProfileRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetProfileUseCase(getIt<ProfileRepository>()))
    ..registerLazySingleton(
      () => UpdateProfileUseCase(getIt<ProfileRepository>()),
    )
    ..registerFactory(
      () => ProfileCubit(
        getIt<GetProfileUseCase>(),
        logout: () => getIt<LogoutUseCase>()(),
      ),
    )
    ..registerLazySingleton(
      () => ChangeAvatarUseCase(getIt<ProfileRepository>()),
    )
    ..registerFactory(
      () => EditProfileCubit(
        getIt<GetProfileUseCase>(),
        getIt<UpdateProfileUseCase>(),
        getIt<ChangeAvatarUseCase>(),
      ),
    );
}

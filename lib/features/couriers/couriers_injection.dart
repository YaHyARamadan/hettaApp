import 'package:get_it/get_it.dart';
import 'package:hetta/features/auth/auth.dart';
import 'package:hetta/features/couriers/data/datasources/couriers_remote_datasource.dart';
import 'package:hetta/features/couriers/data/repositories/couriers_repository_impl.dart';
import 'package:hetta/features/couriers/domain/repositories/couriers_repository.dart';
import 'package:hetta/features/couriers/domain/usecases/couriers_usecases.dart';
import 'package:hetta/features/couriers/presentation/admin_couriers/cubit/admin_couriers_cubit.dart';
import 'package:hetta/features/couriers/presentation/courier_apply/cubit/courier_apply_cubit.dart';
import 'package:hetta/features/profile/domain/usecases/profile_usecases.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// "Register as a partner": the customer's application and the main
/// admin's review.
void registerCouriersFeature(GetIt getIt, {required SupabaseClient supabase}) {
  CouriersRepository repo() => getIt<CouriersRepository>();
  getIt
    ..registerLazySingleton<CouriersRemoteDataSource>(
      () => CouriersSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<CouriersRepository>(
      () => CouriersRepositoryImpl(getIt<CouriersRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetMyCourierApplicationUseCase(repo()))
    ..registerLazySingleton(() => UploadCourierPaperUseCase(repo()))
    ..registerLazySingleton(() => SubmitCourierApplicationUseCase(repo()))
    ..registerLazySingleton(() => GetCourierApplicationsUseCase(repo()))
    ..registerLazySingleton(() => GetCourierPaperLinkUseCase(repo()))
    ..registerLazySingleton(() => ReviewCourierApplicationUseCase(repo()))
    ..registerFactory(
      () => CourierApplyCubit(
        getIt<GetMyCourierApplicationUseCase>(),
        getIt<UploadCourierPaperUseCase>(),
        getIt<SubmitCourierApplicationUseCase>(),
        getIt<GetProfileUseCase>(),
        getIt<RefreshAccountUseCase>(),
      ),
    )
    ..registerFactory(
      () => AdminCouriersCubit(
        getIt<GetCourierApplicationsUseCase>(),
        getIt<ReviewCourierApplicationUseCase>(),
        getIt<GetCourierPaperLinkUseCase>(),
      ),
    );
}

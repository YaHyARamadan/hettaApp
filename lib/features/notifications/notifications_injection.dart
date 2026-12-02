import 'package:get_it/get_it.dart';
import 'package:hetta/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:hetta/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:hetta/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:hetta/features/notifications/presentation/notifications/cubit/notifications_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerNotificationsFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => supabase == null
          ? const NotificationsMockDataSource()
          : NotificationsSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(getIt<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetNotificationsUseCase(getIt<NotificationsRepository>()),
    )
    // param1: languageCode.
    ..registerFactoryParam<NotificationsCubit, String, void>(
      (languageCode, _) => NotificationsCubit(
        getIt<GetNotificationsUseCase>(),
        languageCode: languageCode,
      ),
    );
}

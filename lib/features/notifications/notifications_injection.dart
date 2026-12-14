import 'package:get_it/get_it.dart';
import 'package:hetta/core/notifications/local_alerts.dart';
import 'package:hetta/core/notifications/push_messages.dart';
import 'package:hetta/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:hetta/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:hetta/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:hetta/features/notifications/domain/usecases/device_usecases.dart';
import 'package:hetta/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:hetta/features/notifications/presentation/live_alerts/push_device.dart';
import 'package:hetta/features/notifications/presentation/notifications/cubit/notifications_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerNotificationsFeature(
  GetIt getIt, {
  required SupabaseClient supabase,
}) {
  getIt
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(getIt<NotificationsRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetNotificationsUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton(
      () => WatchNotificationsUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton(
      () => RegisterDeviceUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton(
      () => UnregisterDeviceUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton<LocalAlerts>(PluginLocalAlerts.new)
    ..registerLazySingleton<PushMessages>(FirebasePushMessages.new)
    ..registerLazySingleton(
      () => PushDevice(getIt<PushMessages>(), getIt<RegisterDeviceUseCase>()),
    )
    // param1: languageCode.
    ..registerFactoryParam<NotificationsCubit, String, void>(
      (languageCode, _) => NotificationsCubit(
        getIt<GetNotificationsUseCase>(),
        languageCode: languageCode,
      ),
    );
}

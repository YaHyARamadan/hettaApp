import 'package:get_it/get_it.dart';
import 'package:hetta/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:hetta/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:hetta/features/reports/domain/repositories/reports_repository.dart';
import 'package:hetta/features/reports/domain/usecases/reports_usecases.dart';
import 'package:hetta/features/reports/presentation/report_thread/cubit/report_thread_cubit.dart';
import 'package:hetta/features/reports/presentation/reports/cubit/reports_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerReportsFeature(GetIt getIt, {required SupabaseClient supabase}) {
  ReportsRepository repo() => getIt<ReportsRepository>();
  getIt
    ..registerLazySingleton<ReportsRemoteDataSource>(
      () => ReportsSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<ReportsRepository>(
      () => ReportsRepositoryImpl(getIt<ReportsRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetReportsUseCase(repo()))
    ..registerLazySingleton(() => OpenReportUseCase(repo()))
    ..registerLazySingleton(() => WatchReportUseCase(repo()))
    ..registerLazySingleton(() => ReplyToReportUseCase(repo()))
    ..registerLazySingleton(() => SetReportStatusUseCase(repo()))
    ..registerFactory(
      () =>
          ReportsCubit(getIt<GetReportsUseCase>(), getIt<OpenReportUseCase>()),
    )
    ..registerFactory(
      () => ReportThreadCubit(
        getIt<WatchReportUseCase>(),
        getIt<ReplyToReportUseCase>(),
        getIt<SetReportStatusUseCase>(),
      ),
    );
}

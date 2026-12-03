import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/requests/data/datasources/requests_remote_datasource.dart';
import 'package:hetta/features/requests/data/repositories/requests_repository_impl.dart';
import 'package:hetta/features/requests/domain/repositories/requests_repository.dart';
import 'package:hetta/features/requests/domain/usecases/requests_usecases.dart';
import 'package:hetta/features/requests/presentation/my_requests/cubit/my_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/new_request/cubit/new_request_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerRequestsFeature(GetIt getIt, {required SupabaseClient supabase}) {
  RequestsRepository repo() => getIt<RequestsRepository>();
  getIt
    ..registerLazySingleton<RequestsRemoteDataSource>(
      () => RequestsSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<RequestsRepository>(
      () => RequestsRepositoryImpl(getIt<RequestsRemoteDataSource>()),
    )
    ..registerLazySingleton(() => CreateRequestUseCase(repo()))
    ..registerLazySingleton(() => GetMyRequestsUseCase(repo()))
    ..registerLazySingleton(() => GetOffersUseCase(repo()))
    ..registerLazySingleton(() => AcceptOfferUseCase(repo()))
    ..registerLazySingleton(() => CancelRequestUseCase(repo()))
    ..registerLazySingleton(() => GetOpenRequestsUseCase(repo()))
    ..registerLazySingleton(() => MakeOfferUseCase(repo()))
    ..registerFactory(
      () => NewRequestCubit(
        getIt<GetAddressesUseCase>(),
        getIt<CreateRequestUseCase>(),
      ),
    )
    ..registerFactory(
      () => MyRequestsCubit(
        getIt<GetMyRequestsUseCase>(),
        getIt<GetOffersUseCase>(),
        getIt<AcceptOfferUseCase>(),
        getIt<CancelRequestUseCase>(),
      ),
    )
    ..registerFactory(
      () => OpenRequestsCubit(
        getIt<GetOpenRequestsUseCase>(),
        getIt<MakeOfferUseCase>(),
      ),
    );
}

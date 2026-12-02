import 'package:get_it/get_it.dart';
import 'package:hetta/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:hetta/features/offers/data/repositories/offers_repository_impl.dart';
import 'package:hetta/features/offers/domain/repositories/offers_repository.dart';
import 'package:hetta/features/offers/domain/usecases/get_offers_usecase.dart';
import 'package:hetta/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerOffersFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<OffersRemoteDataSource>(
      () => supabase == null
          ? const OffersMockDataSource()
          : OffersSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<OffersRepository>(
      () => OffersRepositoryImpl(getIt<OffersRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetOffersUseCase(getIt<OffersRepository>()))
    // param1: languageCode.
    ..registerFactoryParam<OffersCubit, String, void>(
      (languageCode, _) =>
          OffersCubit(getIt<GetOffersUseCase>(), languageCode: languageCode),
    );
}

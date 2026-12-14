import 'package:get_it/get_it.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/features/addresses/domain/usecases/location_usecases.dart';
import 'package:hetta/features/rider/data/datasources/rider_remote_datasource.dart';
import 'package:hetta/features/rider/data/repositories/rider_repository_impl.dart';
import 'package:hetta/features/rider/domain/repositories/rider_repository.dart';
import 'package:hetta/features/rider/domain/usecases/rider_usecases.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_mode/cubit/rider_mode_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/cubit/rider_ratings_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_stats/cubit/rider_stats_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/cubit/rider_wallet_stats_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerRiderFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<RiderRemoteDataSource>(
      () => RiderSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<RiderRepository>(
      () => RiderRepositoryImpl(getIt<RiderRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetRiderOrdersUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(() => ClaimOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(
      () => MarkRiderStepUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => GetRiderStatsUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(() => RejectOrderUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(
      () => ShareRiderLocationUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => GetRiderOnlineUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => SetRiderOnlineUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(() => OfferPriceUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(
      () => WithdrawPriceUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(() => RateCustomerUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(() => SetPurchaseUseCase(getIt<RiderRepository>()))
    ..registerLazySingleton(
      () => GetRiderRatingsUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => GetRiderWalletUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => GetRiderLedgerUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => GetRiderWalletStatsUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => RequestWithdrawalUseCase(getIt<RiderRepository>()),
    )
    ..registerLazySingleton(
      () => CancelWithdrawalUseCase(getIt<RiderRepository>()),
    )
    ..registerFactory(
      () => RiderOrdersCubit(
        getIt<GetRiderOrdersUseCase>(),
        getIt<ClaimOrderUseCase>(),
        getIt<MarkRiderStepUseCase>(),
        getIt<RejectOrderUseCase>(),
        getIt<GetCurrentPointUseCase>(),
        getIt<ShareRiderLocationUseCase>(),
        getIt<OfferPriceUseCase>(),
        getIt<WithdrawPriceUseCase>(),
        getIt<RateCustomerUseCase>(),
        getIt<SetPurchaseUseCase>(),
      ),
    )
    ..registerFactory(
      () => RiderOnlineCubit(
        getIt<GetRiderOnlineUseCase>(),
        getIt<SetRiderOnlineUseCase>(),
      ),
    )
    ..registerFactory(
      () =>
          RiderModeCubit(getIt<SetRiderOnlineUseCase>(), getIt<AuthSession>()),
    )
    ..registerFactory(() => RiderRatingsCubit(getIt<GetRiderRatingsUseCase>()))
    ..registerFactory(
      () => RiderWalletCubit(
        getIt<GetRiderWalletUseCase>(),
        getIt<GetRiderLedgerUseCase>(),
        getIt<RequestWithdrawalUseCase>(),
        getIt<CancelWithdrawalUseCase>(),
      ),
    )
    ..registerFactory(
      () => RiderWalletStatsCubit(getIt<GetRiderWalletStatsUseCase>()),
    )
    ..registerFactory(() => RiderStatsCubit(getIt<GetRiderStatsUseCase>()));
}

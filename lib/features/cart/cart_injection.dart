import 'package:get_it/get_it.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/cart/data/datasources/pricing_remote_datasource.dart';
import 'package:hetta/features/cart/data/datasources/promo_remote_datasource.dart';
import 'package:hetta/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:hetta/features/cart/domain/repositories/cart_repository.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// The cart is app-wide, so its cubit is a singleton provided at the root.
void registerCartFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<PromoRemoteDataSource>(
      () => PromoSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<PricingRemoteDataSource>(
      () => PricingSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<CartRepository>(
      () => CartRepositoryImpl(
        getIt<LocalStorage>(),
        getIt<PromoRemoteDataSource>(),
        getIt<PricingRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<CartCubit>(
      () => CartCubit(getIt<CartRepository>())..load(),
      dispose: (cubit) => cubit.close(),
    );
}

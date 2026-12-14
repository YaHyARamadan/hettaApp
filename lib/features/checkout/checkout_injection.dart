import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:hetta/features/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:hetta/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:hetta/features/checkout/domain/usecases/get_delivery_quote_usecase.dart';
import 'package:hetta/features/checkout/domain/usecases/place_order_usecase.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Checkout reuses the addresses and payment use cases, so register it after
/// those features.
void registerCheckoutFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<CheckoutRemoteDataSource>(
      () => CheckoutSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<CheckoutRepository>(
      () => CheckoutRepositoryImpl(getIt<CheckoutRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => PlaceOrderUseCase(getIt<CheckoutRepository>()),
    )
    ..registerLazySingleton(
      () => GetDeliveryQuoteUseCase(getIt<CheckoutRepository>()),
    )
    ..registerFactory(
      () => CheckoutCubit(
        getIt<GetAddressesUseCase>(),
        getIt<GetPaymentMethodsUseCase>(),
        getIt<GetPreferredPaymentMethodUseCase>(),
        getIt<PlaceOrderUseCase>(),
        getIt<GetDeliveryQuoteUseCase>(),
      ),
    );
}

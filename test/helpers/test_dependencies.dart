import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/device_location_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/cart/data/datasources/pricing_remote_datasource.dart';
import 'package:hetta/features/cart/data/datasources/promo_remote_datasource.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:hetta/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:hetta/features/favorites/data/datasources/favorites_remote_datasource.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:hetta/features/offers/data/datasources/offers_remote_datasource.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:hetta/features/support/data/datasources/support_remote_datasource.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../fakes/address_fake.dart';
import '../fakes/auth_fake.dart';
import '../fakes/catalog_fake.dart';
import '../fakes/checkout_fake.dart';
import '../fakes/favorites_fake.dart';
import '../fakes/home_fake.dart';
import '../fakes/location_fakes.dart';
import '../fakes/notifications_fake.dart';
import '../fakes/offers_fake.dart';
import '../fakes/order_tracking_fake.dart';
import '../fakes/orders_fake.dart';
import '../fakes/payment_fake.dart';
import '../fakes/profile_fake.dart';
import '../fakes/pricing_fake.dart';
import '../fakes/promo_fake.dart';
import '../fakes/search_fake.dart';
import '../fakes/support_fake.dart';

/// Sets up the app's real dependency graph, then swaps every data source for
/// an in-memory fake, so widget flows run without a backend. The Supabase
/// client points nowhere and is never called.
Future<void> configureTestDependencies({
  bool signedIn = false,
  bool showSplash = false,
}) async {
  await configureDependencies(
    supabase: SupabaseClient('http://localhost:54321', 'test-key'),
    signedIn: signedIn,
    showSplash: showSplash,
  );
  getIt.allowReassignment = true;
  getIt
    ..registerLazySingleton<AuthRepository>(
      () => FakeAuthRepository(getIt<AuthSession>()),
    )
    ..registerLazySingleton<AddressRemoteDataSource>(AddressMockDataSource.new)
    ..registerLazySingleton<DeviceLocationDataSource>(
      () => const DeviceLocationMockDataSource(),
    )
    ..registerLazySingleton<GeocodingDataSource>(
      () => const GeocodingMockDataSource(),
    )
    ..registerLazySingleton<PricingRemoteDataSource>(
      () => const PricingFakeDataSource(),
    )
    ..registerLazySingleton<PromoRemoteDataSource>(
      () => const PromoMockDataSource(),
    )
    ..registerLazySingleton<CatalogRemoteDataSource>(
      () => const CatalogMockDataSource(),
    )
    ..registerLazySingleton<CheckoutRemoteDataSource>(
      () => const CheckoutMockDataSource(),
    )
    ..registerLazySingleton<FavoritesRemoteDataSource>(
      FavoritesMockDataSource.new,
    )
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => const HomeMockDataSource(),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => const NotificationsMockDataSource(),
    )
    ..registerLazySingleton<OffersRemoteDataSource>(
      () => const OffersMockDataSource(),
    )
    ..registerLazySingleton<OrderTrackingRemoteDataSource>(
      () => const OrderTrackingMockDataSource(),
    )
    ..registerLazySingleton<OrdersRemoteDataSource>(OrdersMockDataSource.new)
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => const PaymentMockDataSource(),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(ProfileMockDataSource.new)
    ..registerLazySingleton<SupportRemoteDataSource>(
      () => const SupportFakeDataSource(),
    )
    ..registerLazySingleton<SearchRemoteDataSource>(
      () => const SearchMockDataSource(),
    );
}

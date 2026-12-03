import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/routing/app_router.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/addresses/addresses_injection.dart';
import 'package:hetta/features/auth/auth_injection.dart';
import 'package:hetta/features/cart/cart_injection.dart';
import 'package:hetta/features/catalog/catalog_injection.dart';
import 'package:hetta/features/checkout/checkout_injection.dart';
import 'package:hetta/features/favorites/favorites_injection.dart';
import 'package:hetta/features/home/home_injection.dart';
import 'package:hetta/features/notifications/notifications_injection.dart';
import 'package:hetta/features/onboarding/onboarding_injection.dart';
import 'package:hetta/features/offers/offers_injection.dart';
import 'package:hetta/features/orders/orders_injection.dart';
import 'package:hetta/features/payment/payment_injection.dart';
import 'package:hetta/features/profile/profile_injection.dart';
import 'package:hetta/features/search/search_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// The app's service locator.
final GetIt getIt = GetIt.instance;

/// Registers the app's dependencies. Pass [supabase] to run on Supabase; the
/// features fall back to their dev mock data sources without it, which is
/// what the tests use.
Future<void> configureDependencies({
  bool? hasAccessToken,
  SecureStorage? secureStorage,
  SupabaseClient? supabase,
  bool showSplash = true,
  bool useDeviceServices = false,
}) async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  getIt.registerSingleton<LocalStorage>(LocalStorage(sharedPreferences));
  final SecureStorage storage = secureStorage ?? const SecureStorage();
  getIt.registerSingleton<SecureStorage>(storage);
  final bool signedIn = supabase != null
      ? supabase.auth.currentSession != null
      : hasAccessToken ?? (await storage.getAccessToken())?.isNotEmpty == true;
  getIt.registerSingleton<AuthSession>(
    AuthSession(storage, signedIn: signedIn),
  );
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: getIt<SecureStorage>(),
      onSessionExpired: getIt<AuthSession>().signOut,
    ),
  );
  getIt.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      getIt<LocalStorage>(),
      getIt<AuthSession>(),
      showSplash: showSplash,
    ),
  );

  // Each feature registers its own data sources, repositories, use cases
  // (lazy singletons) and cubits (factories) in <feature>_injection.dart.
  registerOnboardingFeature(getIt);
  registerAuthFeature(getIt, supabase: supabase);
  registerHomeFeature(getIt, supabase: supabase);
  registerAddressesFeature(
    getIt,
    supabase: supabase,
    useDeviceServices: useDeviceServices,
  );
  registerPaymentFeature(getIt, supabase: supabase);
  registerOrdersFeature(getIt, supabase: supabase);
  registerSearchFeature(getIt, supabase: supabase);
  registerCatalogFeature(getIt, supabase: supabase);
  registerCartFeature(getIt, supabase: supabase);
  registerCheckoutFeature(getIt, supabase: supabase);
  registerProfileFeature(getIt, supabase: supabase);
  registerFavoritesFeature(getIt, supabase: supabase);
  registerOffersFeature(getIt, supabase: supabase);
  registerNotificationsFeature(getIt, supabase: supabase);
}

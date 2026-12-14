import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/routing/app_router.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/directions/directions_injection.dart';
import 'package:hetta/features/admin/admin_injection.dart';
import 'package:hetta/features/chat/chat_injection.dart';
import 'package:hetta/features/merchant/merchant_injection.dart';
import 'package:hetta/features/places/places_injection.dart';
import 'package:hetta/features/reports/reports_injection.dart';
import 'package:hetta/features/accounts/accounts_injection.dart';
import 'package:hetta/features/couriers/couriers_injection.dart';
import 'package:hetta/features/requests/requests_injection.dart';
import 'package:hetta/features/rider/rider_injection.dart';
import 'package:hetta/features/addresses/addresses_injection.dart';
import 'package:hetta/features/auth/auth_injection.dart';
import 'package:hetta/features/cart/cart_injection.dart';
import 'package:hetta/features/catalog/catalog_injection.dart';
import 'package:hetta/features/checkout/checkout_injection.dart';
import 'package:hetta/features/favorites/favorites_injection.dart';
import 'package:hetta/features/home/home_injection.dart';
import 'package:hetta/features/notifications/notifications_injection.dart';
import 'package:hetta/features/offers/offers_injection.dart';
import 'package:hetta/features/onboarding/onboarding_injection.dart';
import 'package:hetta/features/orders/orders_injection.dart';
import 'package:hetta/features/payment/payment_injection.dart';
import 'package:hetta/features/profile/profile_injection.dart';
import 'package:hetta/features/search/search_injection.dart';
import 'package:hetta/features/support/support_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// The app's service locator.
final GetIt getIt = GetIt.instance;

/// Registers the app's dependencies. Every feature reads and writes through
/// [supabase]; there is no other backend. Tests call this with a client that
/// never connects and then replace the data sources with fakes.
///
/// [signedIn] overrides the session found on the client.
Future<void> configureDependencies({
  required SupabaseClient supabase,
  bool? signedIn,
  bool showSplash = true,
}) async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  getIt.registerSingleton<LocalStorage>(LocalStorage(sharedPreferences));
  getIt.registerSingleton<LocaleCubit>(LocaleCubit(getIt<LocalStorage>()));
  getIt.registerSingleton<ThemeModeCubit>(
    ThemeModeCubit(getIt<LocalStorage>()),
  );
  final AuthSession session = AuthSession(
    signedIn: signedIn ?? supabase.auth.currentSession != null,
    role: getIt<LocalStorage>().getRole() ?? AuthSession.customerRole,
    shopping: getIt<LocalStorage>().getShopping(),
  );
  session.addListener(() {
    final LocalStorage storage = getIt<LocalStorage>();
    storage.setRole(session.role);
    storage.setShopping(session.isShopping);
  });
  getIt.registerSingleton<AuthSession>(session);
  getIt.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      getIt<LocalStorage>(),
      getIt<AuthSession>(),
      showSplash: showSplash,
    ),
  );

  // Each feature registers its data sources, repositories, use cases (lazy
  // singletons) and cubits (factories) in <feature>_injection.dart.
  registerOnboardingFeature(getIt);
  registerAuthFeature(getIt, supabase: supabase);
  registerHomeFeature(getIt, supabase: supabase);
  registerAddressesFeature(getIt, supabase: supabase);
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
  registerSupportFeature(getIt, supabase: supabase);
  registerAdminFeature(getIt, supabase: supabase);
  registerRiderFeature(getIt, supabase: supabase);
  registerChatFeature(getIt, supabase: supabase);
  registerReportsFeature(getIt, supabase: supabase);
  registerAccountsFeature(getIt, supabase: supabase);
  registerPlacesFeature(getIt, supabase: supabase);
  registerRequestsFeature(getIt, supabase: supabase);
  registerCouriersFeature(getIt, supabase: supabase);
  registerMerchantFeature(getIt, supabase: supabase);
  registerDirectionsFeature(getIt);
}

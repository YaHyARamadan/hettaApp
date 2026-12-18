import 'package:go_router/go_router.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/routing/app_router.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:hetta/features/auth/data/auth_service.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/favorites/presentation/cubit/favorites_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Holds the few app-wide singletons (storage, session, theme, language, router).
abstract final class AppServices {
  static late SupabaseClient supabase;
  static late LocalStorage storage;
  static late LocaleCubit localeCubit;
  static late ThemeModeCubit themeModeCubit;
  static late AuthSession session;
  static late AuthService auth;
  static late CartCubit cartCubit;
  static late FavoritesCubit favoritesCubit;
  static late GoRouter router;

  static Future<void> init({
    required SupabaseClient supabase,
    bool? signedIn,
    bool showSplash = true,
  }) async {
    AppServices.supabase = supabase;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    storage = LocalStorage(prefs);
    localeCubit = LocaleCubit(storage);
    themeModeCubit = ThemeModeCubit(storage);

    session = AuthSession(
      signedIn: signedIn ?? supabase.auth.currentSession != null,
      role: storage.getRole() ?? AuthSession.customerRole,
      shopping: storage.getShopping(),
    );
    session.addListener(() {
      storage.setRole(session.role);
      storage.setShopping(session.isShopping);
    });
    auth = AuthService(supabase, session);
    cartCubit = CartCubit()..load();
    favoritesCubit = FavoritesCubit();

    router = createAppRouter(storage, session, showSplash: showSplash);
  }
}

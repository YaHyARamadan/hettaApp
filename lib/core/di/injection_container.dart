import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hatta/core/network/api_client.dart';
import 'package:hatta/core/routing/app_router.dart';
import 'package:hatta/core/storage/local_storage.dart';
import 'package:hatta/core/storage/secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's service locator.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  getIt.registerSingleton<LocalStorage>(LocalStorage(sharedPreferences));
  getIt.registerSingleton<SecureStorage>(const SecureStorage());
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(secureStorage: getIt<SecureStorage>()),
  );
  getIt.registerLazySingleton<GoRouter>(createAppRouter);

  // ───────────────────────── Features ─────────────────────────
  // Each feature registers its dependencies below, in dependency order:
  // data sources, repositories and use cases as lazy singletons, cubits as
  // factories.

  // Auth: AuthRemoteDataSource, AuthLocalDataSource, AuthRepository,
  //       LoginUseCase, RegisterUseCase, LogoutUseCase, AuthCubit.
  // Home: HomeRemoteDataSource, HomeRepository, GetHomeUseCase, HomeCubit.
  // Menu: MenuRemoteDataSource, MenuRepository, GetMenuUseCase, MenuCubit.
  // Cart: CartLocalDataSource, CartRepository, cart use cases, CartCubit.
  // Orders: OrdersRemoteDataSource, OrdersRepository, order use cases,
  //         OrdersCubit.
  // Checkout: CheckoutRemoteDataSource, CheckoutRepository, checkout use
  //           cases, CheckoutCubit.
}

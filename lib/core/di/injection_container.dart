import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/login_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/register_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/routing/app_router.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:hetta/features/home/data/datasources/home_mock_datasource.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/data/repositories/home_repository_impl.dart';
import 'package:hetta/features/home/domain/repositories/home_repository.dart';
import 'package:hetta/features/home/domain/usecases/get_home_usecase.dart';
import 'package:hetta/features/home/presentation/cubit/home_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The app's service locator.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({
  bool? hasAccessToken,
  SecureStorage? secureStorage,
}) async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  getIt.registerSingleton<LocalStorage>(LocalStorage(sharedPreferences));
  final SecureStorage storage = secureStorage ?? const SecureStorage();
  getIt.registerSingleton<SecureStorage>(storage);
  final bool accessTokenExists =
      hasAccessToken ?? (await storage.getAccessToken())?.isNotEmpty == true;
  getIt.registerSingleton<bool>(
    accessTokenExists,
    instanceName: 'hasAccessToken',
  );
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(secureStorage: getIt<SecureStorage>()),
  );
  getIt.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      getIt<LocalStorage>(),
      hasAccessToken: getIt<bool>(instanceName: 'hasAccessToken'),
    ),
  );

  // ───────────────────────── Features ─────────────────────────
  // Each feature registers its dependencies below, in dependency order:
  // data sources, repositories and use cases as lazy singletons, cubits as
  // factories.

  // Swap AuthMockDataSource for AuthRemoteDataSourceImpl when the backend is
  // ready.
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => const AuthMockDataSource(),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<AuthRemoteDataSource>(),
      getIt<SecureStorage>(),
    ),
  );
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<LoginUseCase>()));
  getIt.registerLazySingleton<RegisterUseCase>(
    () => RegisterUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<SignupCubit>(
    () => SignupCubit(getIt<RegisterUseCase>()),
  );
  getIt.registerLazySingleton<VerifyOtpUseCase>(
    () => VerifyOtpUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<OtpCubit>(() => OtpCubit(getIt<VerifyOtpUseCase>()));
  // Swap HomeMockDataSource for HomeRemoteDataSourceImpl when the backend is ready.
  getIt.registerLazySingleton<HomeRemoteDataSource>(
    () => const HomeMockDataSource(),
  );
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(getIt<HomeRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetHomeUseCase>(
    () => GetHomeUseCase(getIt<HomeRepository>()),
  );
  getIt.registerFactory<HomeCubit>(() => HomeCubit(getIt<GetHomeUseCase>()));
  // Menu: MenuRemoteDataSource, MenuRepository, GetMenuUseCase, MenuCubit.
  // Cart: CartLocalDataSource, CartRepository, cart use cases, CartCubit.
  // Orders: OrdersRemoteDataSource, OrdersRepository, order use cases,
  //         OrdersCubit.
  // Checkout: CheckoutRemoteDataSource, CheckoutRepository, checkout use
  //           cases, CheckoutCubit.

  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(getIt<LocalStorage>()),
  );
}

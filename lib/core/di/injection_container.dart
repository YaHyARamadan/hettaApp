import 'package:get_it/get_it.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/features/auth/domain/usecases/logout_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/cubit/otp_resend_cubit.dart';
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
import 'package:hetta/features/addresses/data/datasources/address_mock_datasource.dart';
import 'package:hetta/features/addresses/data/datasources/address_remote_datasource.dart';
import 'package:hetta/features/addresses/data/repositories/address_repository_impl.dart';
import 'package:hetta/features/addresses/domain/repositories/address_repository.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/addresses/presentation/addresses/cubit/addresses_cubit.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_mock_datasource.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/repositories/order_tracking_repository_impl.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/payment/data/datasources/payment_mock_datasource.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/confirm_payment_usecase.dart';
import 'package:hetta/features/payment/domain/usecases/get_payment_methods_usecase.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:hetta/features/search/data/datasources/search_mock_datasource.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';
import 'package:hetta/features/search/data/repositories/search_repository_impl.dart';
import 'package:hetta/features/search/domain/repositories/search_repository.dart';
import 'package:hetta/features/search/domain/usecases/get_popular_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/recent_searches_usecase.dart';
import 'package:hetta/features/search/domain/usecases/search_products_usecase.dart';
import 'package:hetta/features/search/presentation/search/cubit/search_cubit.dart';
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
  getIt.registerSingleton<AuthSession>(
    AuthSession(storage, signedIn: accessTokenExists),
  );
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      secureStorage: getIt<SecureStorage>(),
      onSessionExpired: getIt<AuthSession>().signOut,
    ),
  );
  getIt.registerLazySingleton<GoRouter>(
    () => createAppRouter(getIt<LocalStorage>(), getIt<AuthSession>()),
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
      getIt<AuthSession>(),
    ),
  );
  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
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
  getIt.registerLazySingleton<ResendOtpUseCase>(
    () => ResendOtpUseCase(getIt<AuthRepository>()),
  );
  getIt.registerFactory<OtpResendCubit>(
    () => OtpResendCubit(getIt<ResendOtpUseCase>()),
  );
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

  // Swap the mock data sources below for their *RemoteDataSourceImpl when the
  // backend is ready.
  // Addresses
  getIt.registerLazySingleton<AddressRemoteDataSource>(
    () => const AddressMockDataSource(),
  );
  getIt.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(getIt<AddressRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetAddressesUseCase>(
    () => GetAddressesUseCase(getIt<AddressRepository>()),
  );
  getIt.registerFactory<AddressesCubit>(
    () => AddressesCubit(getIt<GetAddressesUseCase>()),
  );

  // Payment
  getIt.registerLazySingleton<PaymentRemoteDataSource>(
    () => const PaymentMockDataSource(),
  );
  getIt.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(getIt<PaymentRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetPaymentMethodsUseCase>(
    () => GetPaymentMethodsUseCase(getIt<PaymentRepository>()),
  );
  getIt.registerLazySingleton<ConfirmPaymentUseCase>(
    () => ConfirmPaymentUseCase(getIt<PaymentRepository>()),
  );
  getIt.registerFactory<PaymentCubit>(
    () => PaymentCubit(
      getIt<GetPaymentMethodsUseCase>(),
      getIt<ConfirmPaymentUseCase>(),
    ),
  );

  // Order tracking
  getIt.registerLazySingleton<OrderTrackingRemoteDataSource>(
    () => const OrderTrackingMockDataSource(),
  );
  getIt.registerLazySingleton<OrderTrackingRepository>(
    () => OrderTrackingRepositoryImpl(getIt<OrderTrackingRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetOrderTrackingUseCase>(
    () => GetOrderTrackingUseCase(getIt<OrderTrackingRepository>()),
  );
  getIt.registerFactory<OrderTrackingCubit>(
    () => OrderTrackingCubit(getIt<GetOrderTrackingUseCase>()),
  );

  // Search
  getIt.registerLazySingleton<SearchRemoteDataSource>(
    () => const SearchMockDataSource(),
  );
  getIt.registerLazySingleton<SearchRepository>(
    () => SearchRepositoryImpl(
      getIt<SearchRemoteDataSource>(),
      getIt<LocalStorage>(),
    ),
  );
  getIt.registerLazySingleton<GetPopularSearchesUseCase>(
    () => GetPopularSearchesUseCase(getIt<SearchRepository>()),
  );
  getIt.registerLazySingleton<SearchProductsUseCase>(
    () => SearchProductsUseCase(getIt<SearchRepository>()),
  );
  getIt.registerLazySingleton<RecentSearchesUseCase>(
    () => RecentSearchesUseCase(getIt<SearchRepository>()),
  );
  getIt.registerFactory<SearchCubit>(
    () => SearchCubit(
      getIt<GetPopularSearchesUseCase>(),
      getIt<SearchProductsUseCase>(),
      getIt<RecentSearchesUseCase>(),
    ),
  );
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

import 'package:get_it/get_it.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/core/storage/secure_storage.dart';
import 'package:hetta/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:hetta/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:hetta/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hetta/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/login_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/logout_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/register_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Auth: Supabase when configured, otherwise the REST repository on the dev
/// mock data source (swap in AuthRemoteDataSourceImpl for a REST backend).
void registerAuthFeature(GetIt getIt, {SupabaseClient? supabase}) {
  if (supabase != null) {
    getIt.registerLazySingleton<AuthRepository>(
      () => SupabaseAuthRepository(supabase, getIt<AuthSession>()),
    );
  } else {
    getIt
      ..registerLazySingleton<AuthRemoteDataSource>(
        () => const AuthMockDataSource(),
      )
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          getIt<AuthRemoteDataSource>(),
          getIt<SecureStorage>(),
          getIt<AuthSession>(),
        ),
      );
  }
  getIt
    ..registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => RegisterUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => VerifyOtpUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => ResendOtpUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()))
    ..registerFactory(() => LoginCubit(getIt<LoginUseCase>()))
    ..registerFactory(() => SignupCubit(getIt<RegisterUseCase>()))
    ..registerFactory(() => OtpCubit(getIt<VerifyOtpUseCase>()))
    ..registerFactory(() => OtpResendCubit(getIt<ResendOtpUseCase>()));
}

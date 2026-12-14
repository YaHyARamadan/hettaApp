import 'package:get_it/get_it.dart';
import 'package:hetta/features/auth/domain/usecases/change_password_usecase.dart';
import 'package:hetta/features/auth/presentation/change_password/cubit/change_password_cubit.dart';
import 'package:hetta/core/auth/auth_session.dart';
import 'package:hetta/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:hetta/features/auth/domain/repositories/auth_repository.dart';
import 'package:hetta/features/auth/domain/usecases/login_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/logout_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/refresh_account_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/register_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/verify_otp_usecase.dart';
import 'package:hetta/features/auth/domain/usecases/password_reset_usecases.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_cubit.dart';
import 'package:hetta/features/auth/presentation/otp/cubit/otp_resend_cubit.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Auth: the Supabase repository (sign-in, sign-up, OTP and password reset).
void registerAuthFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt.registerLazySingleton<AuthRepository>(
    () => SupabaseAuthRepository(supabase, getIt<AuthSession>()),
  );
  getIt
    ..registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => RegisterUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => VerifyOtpUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => ResendOtpUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()))
    ..registerLazySingleton(
      () => RefreshAccountUseCase(getIt<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => ChangePasswordUseCase(getIt<AuthRepository>()),
    )
    ..registerLazySingleton(
      () => RequestPasswordResetUseCase(getIt<AuthRepository>()),
    )
    ..registerFactory(
      () => ForgotPasswordCubit(getIt<RequestPasswordResetUseCase>()),
    )
    ..registerFactory(() => ChangePasswordCubit(getIt<ChangePasswordUseCase>()))
    ..registerFactory(() => LoginCubit(getIt<LoginUseCase>()))
    ..registerFactory(() => SignupCubit(getIt<RegisterUseCase>()))
    ..registerFactory(() => OtpCubit(getIt<VerifyOtpUseCase>()))
    ..registerFactory(() => OtpResendCubit(getIt<ResendOtpUseCase>()));
}

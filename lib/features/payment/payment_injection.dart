import 'package:get_it/get_it.dart';
import 'package:hetta/features/payment/data/datasources/payment_mock_datasource.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/confirm_payment_usecase.dart';
import 'package:hetta/features/payment/domain/usecases/get_payment_methods_usecase.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerPaymentFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => const PaymentMockDataSource(),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(getIt<PaymentRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetPaymentMethodsUseCase(getIt<PaymentRepository>()),
    )
    ..registerLazySingleton(
      () => ConfirmPaymentUseCase(getIt<PaymentRepository>()),
    )
    ..registerFactory(
      () => PaymentCubit(
        getIt<GetPaymentMethodsUseCase>(),
        getIt<ConfirmPaymentUseCase>(),
      ),
    );
}

import 'package:get_it/get_it.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/payment/data/datasources/payment_mock_datasource.dart';
import 'package:hetta/features/payment/data/datasources/payment_remote_datasource.dart';
import 'package:hetta/features/payment/data/datasources/payment_supabase_datasource.dart';
import 'package:hetta/features/payment/data/repositories/payment_repository_impl.dart';
import 'package:hetta/features/payment/domain/repositories/payment_repository.dart';
import 'package:hetta/features/payment/domain/usecases/payment_usecases.dart';
import 'package:hetta/features/payment/presentation/payment/cubit/payment_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerPaymentFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => supabase == null
          ? const PaymentMockDataSource()
          : PaymentSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(
        getIt<PaymentRemoteDataSource>(),
        getIt<LocalStorage>(),
      ),
    )
    ..registerLazySingleton(
      () => GetPaymentMethodsUseCase(getIt<PaymentRepository>()),
    )
    ..registerLazySingleton(
      () => GetPreferredPaymentMethodUseCase(getIt<PaymentRepository>()),
    )
    ..registerLazySingleton(
      () => SetPreferredPaymentMethodUseCase(getIt<PaymentRepository>()),
    )
    ..registerFactory(
      () => PaymentCubit(
        getIt<GetPaymentMethodsUseCase>(),
        getIt<GetPreferredPaymentMethodUseCase>(),
        getIt<SetPreferredPaymentMethodUseCase>(),
      ),
    );
}

import 'package:get_it/get_it.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_mock_datasource.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_supabase_datasource.dart';
import 'package:hetta/features/orders/data/repositories/order_tracking_repository_impl.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerOrdersFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<OrderTrackingRemoteDataSource>(
      () => supabase == null
          ? const OrderTrackingMockDataSource()
          : OrderTrackingSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<OrderTrackingRepository>(
      () => OrderTrackingRepositoryImpl(getIt<OrderTrackingRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetOrderTrackingUseCase(getIt<OrderTrackingRepository>()),
    )
    ..registerFactory(
      () => OrderTrackingCubit(getIt<GetOrderTrackingUseCase>()),
    );
}

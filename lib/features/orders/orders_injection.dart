import 'package:get_it/get_it.dart';
import 'package:hetta/features/directions/domain/usecases/get_road_route_usecase.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/tracking_route_cubit.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_remote_datasource.dart';
import 'package:hetta/features/orders/data/datasources/order_tracking_supabase_datasource.dart';
import 'package:hetta/features/orders/data/datasources/orders_remote_datasource.dart';
import 'package:hetta/features/orders/data/repositories/order_tracking_repository_impl.dart';
import 'package:hetta/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:hetta/features/orders/domain/repositories/order_tracking_repository.dart';
import 'package:hetta/features/orders/domain/repositories/orders_repository.dart';
import 'package:hetta/features/orders/domain/usecases/get_order_tracking_usecase.dart';
import 'package:hetta/features/orders/domain/usecases/orders_usecases.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_tracking/cubit/order_tracking_cubit.dart';
import 'package:hetta/features/orders/presentation/orders/cubit/orders_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// Orders, their details and tracking. Reorder uses the catalog, so register
/// it as well.
void registerOrdersFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    // Tracking.
    ..registerLazySingleton<OrderTrackingRemoteDataSource>(
      () => OrderTrackingSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<OrderTrackingRepository>(
      () => OrderTrackingRepositoryImpl(getIt<OrderTrackingRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetOrderTrackingUseCase(getIt<OrderTrackingRepository>()),
    )
    ..registerLazySingleton(
      () => RespondToExtraFeeUseCase(getIt<OrderTrackingRepository>()),
    )
    ..registerFactory(
      () => OrderTrackingCubit(
        getIt<GetOrderTrackingUseCase>(),
        getIt<RespondToExtraFeeUseCase>(),
      ),
    )
    // The list and the details.
    ..registerLazySingleton<OrdersRemoteDataSource>(
      () => OrdersSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<OrdersRepository>(
      () => OrdersRepositoryImpl(getIt<OrdersRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetOrdersUseCase(getIt<OrdersRepository>()))
    ..registerLazySingleton(
      () => GetOrderDetailsUseCase(getIt<OrdersRepository>()),
    )
    ..registerLazySingleton(() => RateOrderUseCase(getIt<OrdersRepository>()))
    ..registerLazySingleton(() => CancelOrderUseCase(getIt<OrdersRepository>()))
    ..registerLazySingleton(() => ReorderUseCase(getIt<CatalogRepository>()))
    ..registerLazySingleton(
      () => ClearOrderHistoryUseCase(getIt<OrdersRepository>()),
    )
    ..registerFactory(
      () => OrdersCubit(
        getIt<GetOrdersUseCase>(),
        getIt<ClearOrderHistoryUseCase>(),
      ),
    )
    ..registerFactory(
      () => OrderDetailsCubit(
        getIt<GetOrderDetailsUseCase>(),
        getIt<RateOrderUseCase>(),
        getIt<CancelOrderUseCase>(),
        getIt<ReorderUseCase>(),
      ),
    )
    ..registerFactory(() => TrackingRouteCubit(getIt<GetRoadRouteUseCase>()));
}

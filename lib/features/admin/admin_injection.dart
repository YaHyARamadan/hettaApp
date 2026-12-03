import 'package:get_it/get_it.dart';
import 'package:hetta/features/admin/data/datasources/admin_remote_datasource.dart';
import 'package:hetta/features/admin/data/repositories/admin_repository_impl.dart';
import 'package:hetta/features/admin/domain/repositories/admin_repository.dart';
import 'package:hetta/features/admin/domain/usecases/admin_catalog_usecases.dart';
import 'package:hetta/features/admin/domain/usecases/admin_orders_usecases.dart';
import 'package:hetta/features/admin/domain/usecases/admin_team_usecases.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_activity_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_offers_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_orders_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_products_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_team_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/promos_cubit.dart';
import 'package:hetta/features/admin/presentation/product_editor/cubit/product_editor_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerAdminFeature(GetIt getIt, {required SupabaseClient supabase}) {
  AdminRepository repo() => getIt<AdminRepository>();
  getIt
    ..registerLazySingleton<AdminRemoteDataSource>(
      () => AdminSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<AdminRepository>(
      () => AdminRepositoryImpl(getIt<AdminRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetAllOrdersUseCase(repo()))
    ..registerLazySingleton(() => SetOrderStatusUseCase(repo()))
    ..registerLazySingleton(() => GetManagedProductsUseCase(repo()))
    ..registerLazySingleton(() => GetAdminCategoriesUseCase(repo()))
    ..registerLazySingleton(() => SaveProductUseCase(repo()))
    ..registerLazySingleton(() => DeleteProductUseCase(repo()))
    ..registerLazySingleton(() => UploadCatalogPictureUseCase(repo()))
    ..registerLazySingleton(() => GetManagedOffersUseCase(repo()))
    ..registerLazySingleton(() => SaveOfferUseCase(repo()))
    ..registerLazySingleton(() => DeleteOfferUseCase(repo()))
    ..registerLazySingleton(() => GetTeamUseCase(repo()))
    ..registerLazySingleton(() => SetRoleUseCase(repo()))
    ..registerLazySingleton(() => CreateStaffUseCase(repo()))
    ..registerLazySingleton(() => GetActivityUseCase(repo()))
    ..registerFactory(() => AdminActivityCubit(getIt<GetActivityUseCase>()))
    ..registerFactory(
      () => AdminOrdersCubit(
        getIt<GetAllOrdersUseCase>(),
        getIt<SetOrderStatusUseCase>(),
      ),
    )
    // param1: the store id, or null for Hetta's own catalog.
    ..registerFactoryParam<AdminProductsCubit, String?, void>(
      (storeId, _) => AdminProductsCubit(
        getIt<GetManagedProductsUseCase>(),
        getIt<DeleteProductUseCase>(),
        storeId: storeId,
      ),
    )
    ..registerFactoryParam<AdminOffersCubit, String?, void>(
      (storeId, _) => AdminOffersCubit(
        getIt<GetManagedOffersUseCase>(),
        getIt<SaveOfferUseCase>(),
        getIt<DeleteOfferUseCase>(),
        storeId: storeId,
      ),
    )
    ..registerLazySingleton(() => GetPromosUseCase(repo()))
    ..registerLazySingleton(() => SavePromoUseCase(repo()))
    ..registerLazySingleton(() => DeletePromoUseCase(repo()))
    ..registerLazySingleton(() => CreateStoreOwnerUseCase(repo()))
    ..registerFactoryParam<PromosCubit, String?, void>(
      (storeId, _) => PromosCubit(
        getIt<GetPromosUseCase>(),
        getIt<SavePromoUseCase>(),
        getIt<DeletePromoUseCase>(),
        storeId: storeId,
      ),
    )
    ..registerFactory(
      () => AdminTeamCubit(
        getIt<GetTeamUseCase>(),
        getIt<SetRoleUseCase>(),
        getIt<CreateStaffUseCase>(),
      ),
    )
    ..registerFactory(
      () => ProductEditorCubit(
        getIt<GetAdminCategoriesUseCase>(),
        getIt<UploadCatalogPictureUseCase>(),
        getIt<SaveProductUseCase>(),
      ),
    );
}

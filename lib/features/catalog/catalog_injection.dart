import 'package:get_it/get_it.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/catalog/domain/usecases/get_store_page_usecase.dart';
import 'package:hetta/features/catalog/presentation/store/cubit/store_cubit.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_supabase_datasource.dart';
import 'package:hetta/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/category_products/cubit/category_products_cubit.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void registerCatalogFeature(GetIt getIt, {required SupabaseClient supabase}) {
  getIt
    ..registerLazySingleton<CatalogRemoteDataSource>(
      () => CatalogSupabaseDataSource(supabase),
    )
    ..registerLazySingleton<CatalogRepository>(
      () => CatalogRepositoryImpl(getIt<CatalogRemoteDataSource>()),
    )
    ..registerLazySingleton(
      () => GetCategoryShelvesUseCase(getIt<CatalogRepository>()),
    )
    ..registerLazySingleton(
      () => GetCategoryProductsUseCase(getIt<CatalogRepository>()),
    )
    ..registerLazySingleton(
      () => GetProductDetailsUseCase(getIt<CatalogRepository>()),
    )
    // param1: languageCode.
    ..registerFactoryParam<CategoriesCubit, String, void>(
      (languageCode, _) => CategoriesCubit(
        getIt<GetCategoryShelvesUseCase>(),
        languageCode: languageCode,
      ),
    )
    // param1: categoryId, param2: languageCode.
    ..registerFactoryParam<CategoryProductsCubit, String, String>(
      (categoryId, languageCode) => CategoryProductsCubit(
        getIt<GetCategoryProductsUseCase>(),
        categoryId: categoryId,
        languageCode: languageCode,
      ),
    )
    ..registerFactory(
      () => ProductDetailsCubit(getIt<GetProductDetailsUseCase>()),
    )
    ..registerLazySingleton(
      () => GetStorePageUseCase(
        getIt<GetPlaceUseCase>(),
        getIt<CatalogRepository>(),
        getIt<GetAddressesUseCase>(),
      ),
    )
    ..registerFactoryParam<StoreCubit, String, String>(
      (storeId, languageCode) =>
          StoreCubit(getIt<GetStorePageUseCase>(), storeId, languageCode),
    );
}

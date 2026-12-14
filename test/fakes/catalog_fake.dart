import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_remote_datasource.dart';

import 'fake_product_details.dart';
import 'fake_catalog.dart';

import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';

/// Dev-only data source over [MockCatalog].
final class CatalogMockDataSource implements CatalogRemoteDataSource {
  const CatalogMockDataSource({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;

  @override
  Future<List<CategoryModel>> getCategories({
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    return MockCatalog.categories(languageCode);
  }

  @override
  Future<List<ProductModel>> getProducts({
    required String categoryId,
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    return [
      for (final ProductModel product in MockCatalog.products(languageCode))
        if (product.categoryId == categoryId) product,
    ];
  }

  @override
  Future<List<ProductModel>> getOwnProducts({
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    return [
      for (final ProductModel product in MockCatalog.products(languageCode))
        if (product.storeId == null) product,
    ];
  }

  @override
  Future<ProductDetailsModel> getProductDetails({
    required String productId,
    required String languageCode,
  }) async {
    await Future<void>.delayed(delay);
    final ProductDetailsModel? details = MockProductDetails.of(
      productId,
      languageCode,
    );
    if (details == null) {
      throw ServerException('Product $productId not found.', code: 404);
    }
    return details;
  }
}

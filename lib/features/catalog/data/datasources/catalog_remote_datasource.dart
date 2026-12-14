import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/features/catalog/data/models/product_details_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';

/// API contract (all with the `Accept-Language: ar|en` header):
/// - GET /categories → [{id, name, imageUrl}].
/// - GET /categories/{id}/products → [product].
/// - GET /products?own=1 → Hetta's own products (no restaurant), all
///   categories.
/// - GET /products/{id} → {product, sizes: [option], addOns: [option]},
///   where option is {id, name, priceDeltaInPiasters}.
abstract interface class CatalogRemoteDataSource {
  Future<List<CategoryModel>> getCategories({required String languageCode});

  Future<List<ProductModel>> getProducts({
    required String categoryId,
    required String languageCode,
  });

  Future<List<ProductModel>> getOwnProducts({required String languageCode});

  Future<ProductDetailsModel> getProductDetails({
    required String productId,
    required String languageCode,
  });
}

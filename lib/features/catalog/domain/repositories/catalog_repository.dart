import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';

abstract interface class CatalogRepository {
  Future<Either<Failure, List<Category>>> getCategories({
    required String languageCode,
  });

  /// Every category, each with Hetta's own products in it.
  Future<Either<Failure, List<CategoryShelf>>> getShelves({
    required String languageCode,
  });

  Future<Either<Failure, List<Product>>> getProducts({
    required String categoryId,
    required String languageCode,
  });

  Future<Either<Failure, ProductDetails>> getProductDetails({
    required String productId,
    required String languageCode,
  });
}

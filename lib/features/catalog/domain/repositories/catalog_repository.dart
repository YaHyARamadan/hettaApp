import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';

abstract interface class CatalogRepository {
  Future<Either<Failure, List<Category>>> getCategories({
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

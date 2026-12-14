import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';

/// The categories tab: every category with Hetta's own products in it.
class GetCategoryShelvesUseCase {
  const GetCategoryShelvesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<Failure, List<CategoryShelf>>> call({
    required String languageCode,
  }) => _repository.getShelves(languageCode: languageCode);
}

class GetCategoryProductsUseCase {
  const GetCategoryProductsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<Failure, List<Product>>> call({
    required String categoryId,
    required String languageCode,
  }) => _repository.getProducts(
    categoryId: categoryId,
    languageCode: languageCode,
  );
}

class GetProductDetailsUseCase {
  const GetProductDetailsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<Failure, ProductDetails>> call({
    required String productId,
    required String languageCode,
  }) => _repository.getProductDetails(
    productId: productId,
    languageCode: languageCode,
  );
}

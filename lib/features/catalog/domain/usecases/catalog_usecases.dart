import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';

class GetCategoriesUseCase {
  const GetCategoriesUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<Failure, List<Category>>> call({
    required String languageCode,
  }) => _repository.getCategories(languageCode: languageCode);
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

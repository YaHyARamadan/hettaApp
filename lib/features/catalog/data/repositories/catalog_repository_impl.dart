import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/catalog/data/datasources/catalog_remote_datasource.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';

final class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dataSource);

  final CatalogRemoteDataSource _dataSource;

  @override
  Future<Either<Failure, List<Category>>> getCategories({
    required String languageCode,
  }) => guardRequest(() async {
    final models = await _dataSource.getCategories(languageCode: languageCode);
    return [for (final model in models) model.toEntity()];
  });

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    required String categoryId,
    required String languageCode,
  }) => guardRequest(() async {
    final models = await _dataSource.getProducts(
      categoryId: categoryId,
      languageCode: languageCode,
    );
    return [for (final model in models) model.toEntity()];
  });

  @override
  Future<Either<Failure, ProductDetails>> getProductDetails({
    required String productId,
    required String languageCode,
  }) => guardRequest(() async {
    final model = await _dataSource.getProductDetails(
      productId: productId,
      languageCode: languageCode,
    );
    return model.toEntity();
  });
}

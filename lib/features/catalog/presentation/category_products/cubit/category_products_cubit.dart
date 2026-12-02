import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';

/// ViewModel for a category's product list.
final class CategoryProductsCubit extends LoadCubit<List<Product>> {
  CategoryProductsCubit(
    this._getProducts, {
    required this.categoryId,
    required this.languageCode,
  });

  final GetCategoryProductsUseCase _getProducts;
  final String categoryId;
  final String languageCode;

  @override
  Future<Either<Failure, List<Product>>> request() =>
      _getProducts(categoryId: categoryId, languageCode: languageCode);
}

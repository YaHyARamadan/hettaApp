import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/data/catalog_service.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// ViewModel for a category's product list.
final class CategoryProductsCubit extends LoadCubit<List<Product>> {
  CategoryProductsCubit({
    required this.categoryId,
    required this.languageCode,
  });

  final CatalogService _service = CatalogService();
  final String categoryId;
  final String languageCode;

  @override
  Future<List<Product>> request() => _service.getProducts(
    categoryId: categoryId,
    languageCode: languageCode,
  );
}

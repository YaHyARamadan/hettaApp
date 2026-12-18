import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/data/catalog_service.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';

/// ViewModel for the categories tab: the categories, each with its products.
final class CategoriesCubit extends LoadCubit<List<CategoryShelf>> {
  CategoriesCubit({required this.languageCode});

  final CatalogService _service = CatalogService();
  final String languageCode;

  @override
  Future<List<CategoryShelf>> request() =>
      _service.getShelves(languageCode: languageCode);
}

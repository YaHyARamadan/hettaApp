import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/data/catalog_service.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';

/// A restaurant's page: the place, its products and its distance.
final class StoreCubit extends LoadCubit<StorePage> {
  StoreCubit(this.storeId, this.languageCode);

  final CatalogService _service = CatalogService();
  final String storeId;
  final String languageCode;

  @override
  Future<StorePage> request() =>
      _service.getStorePage(storeId, languageCode: languageCode);
}

import 'package:hetta/features/search/domain/entities/search_sort.dart';
import 'package:hetta/shared/data/models/product_model.dart';

/// API contract (both with the `Accept-Language: ar|en` header):
/// - GET /search/suggestions → {popular: [String]}.
/// - GET /search?q={query} → a list of products {id, name, priceInPiasters,
///   imageUrl}. An empty query returns suggested products.
abstract interface class SearchRemoteDataSource {
  Future<List<String>> getPopularSearches({required String languageCode});

  Future<List<ProductModel>> searchProducts({
    required String query,
    required String languageCode,
    SearchSort sort = SearchSort.relevance,
  });
}

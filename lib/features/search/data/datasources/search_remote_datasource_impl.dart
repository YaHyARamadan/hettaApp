import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/catalog/data/models/product_model.dart';
import 'package:hetta/features/search/data/datasources/search_remote_datasource.dart';

final class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  const SearchRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<String>> getPopularSearches({
    required String languageCode,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.searchSuggestions,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? popular = response.data?['popular'];
    if (popular is! List) {
      throw const FormatException('Suggestions response has no list.');
    }
    return [for (final Object? term in popular) '$term'];
  }

  @override
  Future<List<ProductModel>> searchProducts({
    required String query,
    required String languageCode,
  }) async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.searchProducts,
      queryParameters: {'q': query},
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! List) {
      throw const FormatException('Search response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map) ProductModel.fromJson(Map<String, dynamic>.from(item)),
    ];
  }
}

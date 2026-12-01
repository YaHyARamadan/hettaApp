import 'package:hetta/core/network/api_client.dart';
import 'package:hetta/core/network/api_endpoints.dart';
import 'package:hetta/features/home/data/datasources/home_remote_datasource.dart';
import 'package:hetta/features/home/data/models/home_content_model.dart';

final class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<HomeContentModel> getHome({required String languageCode}) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.home,
      options: ApiClient.languageOptions(languageCode),
    );
    final Object? data = response.data;
    if (data is! Map) {
      throw const FormatException('Home response is not an object.');
    }
    return HomeContentModel.fromJson(Map<String, dynamic>.from(data));
  }
}

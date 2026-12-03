import 'package:dio/dio.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/addresses/data/datasources/geocoding_datasource.dart';
import 'package:hetta/features/addresses/data/models/place_model.dart';

/// Geocoding on OpenStreetMap's public Nominatim service. Its usage policy
/// allows light use (about one request a second, no bulk); move to a paid or
/// self-hosted geocoder (or Google's) before heavy traffic.
final class NominatimGeocodingDataSource implements GeocodingDataSource {
  NominatimGeocodingDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              // Nominatim refuses requests without an app-specific agent
              // (Dart's default one is blocked).
              headers: {'User-Agent': 'HettaApp/1.0 (com.hetta.app)'},
            ),
          );

  final Dio _dio;

  /// Results are limited to Egypt, where the app delivers.
  static const String _country = 'eg';

  @override
  Future<PlaceModel> reverse({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) async {
    final Object? data = await _get('/reverse', {
      'format': 'jsonv2',
      'lat': latitude,
      'lon': longitude,
      'zoom': 18,
      'addressdetails': 1,
    }, languageCode);
    if (data is! Map || data['error'] != null) {
      throw const ServerException('No address found here.', code: 404);
    }
    return PlaceModel.fromNominatim(Map<String, dynamic>.from(data));
  }

  @override
  Future<List<PlaceModel>> search({
    required String query,
    required String languageCode,
  }) async {
    final Object? data = await _get('/search', {
      'format': 'jsonv2',
      'q': query,
      'limit': 6,
      'addressdetails': 1,
      'countrycodes': _country,
    }, languageCode);
    if (data is! List) {
      throw const FormatException('Search response is not a list.');
    }
    return [
      for (final Object? item in data)
        if (item is Map)
          PlaceModel.fromNominatim(Map<String, dynamic>.from(item)),
    ];
  }

  Future<Object?> _get(
    String path,
    Map<String, Object> query,
    String languageCode,
  ) async {
    try {
      final Response<Object?> response = await _dio.get<Object?>(
        path,
        queryParameters: query,
        options: Options(
          headers: {
            'Accept-Language': languageCode.startsWith('ar') ? 'ar' : 'en',
          },
        ),
      );
      return response.data;
    } on DioException catch (error) {
      throw switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.connectionError => NetworkException(
          error.message ?? error.type.name,
        ),
        _ => ServerException(
          error.message ?? error.type.name,
          code: error.response?.statusCode,
        ),
      };
    }
  }
}

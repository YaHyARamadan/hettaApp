import 'package:dio/dio.dart';
import 'package:hetta/core/errors/exceptions.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

abstract interface class DirectionsDataSource {
  Future<RoadRoute> route(List<GeoPoint> stops);
}

/// Driving routes from the public OSRM server on OpenStreetMap data. Its
/// policy allows light use (about one request a second); the repository
/// only asks again when the stops really moved. Move to a paid or
/// self-hosted router before heavy traffic.
final class OsrmDirectionsDataSource implements DirectionsDataSource {
  OsrmDirectionsDataSource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://router.project-osrm.org',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: {'User-Agent': 'HettaApp/1.0 (com.hetta.app)'},
            ),
          );

  final Dio _dio;

  @override
  Future<RoadRoute> route(List<GeoPoint> stops) async {
    final String coordinates = stops
        .map((p) => '${p.longitude},${p.latitude}')
        .join(';');
    try {
      final Response<Object?> response = await _dio.get<Object?>(
        '/route/v1/driving/$coordinates',
        queryParameters: {'overview': 'full', 'geometries': 'geojson'},
      );
      final Object? data = response.data;
      final Object? routes = data is Map ? data['routes'] : null;
      if (routes is! List || routes.isEmpty || routes.first is! Map) {
        throw const ServerException('No route.');
      }
      final Map<dynamic, dynamic> best = routes.first as Map;
      final Object? geometry = best['geometry'];
      final Object? points = geometry is Map ? geometry['coordinates'] : null;
      return RoadRoute(
        path: [
          if (points is List)
            for (final Object? p in points)
              if (p is List && p.length >= 2)
                GeoPoint((p[1] as num).toDouble(), (p[0] as num).toDouble()),
        ],
        distanceMeters: (best['distance'] as num?)?.toDouble() ?? 0,
        durationSeconds: (best['duration'] as num?)?.toDouble() ?? 0,
      );
    } on DioException catch (error) {
      throw NetworkException(error.message ?? 'Route request failed.');
    }
  }
}

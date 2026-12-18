import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

class DirectionsService {
  DirectionsService._();
  static final DirectionsService instance = DirectionsService._();

  static const double _moveMeters = 100;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://router.project-osrm.org',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'User-Agent': 'HettaApp/1.0 (com.hetta.app)'},
    ),
  );

  List<GeoPoint>? _lastStops;
  RoadRoute? _lastRoute;

  Future<RoadRoute> route(List<GeoPoint> stops) async {
    final RoadRoute? cached = _lastRoute;
    if (cached != null && _near(_lastStops, stops)) return cached;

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
        throw const ServerFailure('No route.');
      }
      final Map<dynamic, dynamic> best = routes.first as Map;
      final Object? geometry = best['geometry'];
      final Object? points = geometry is Map ? geometry['coordinates'] : null;
      final RoadRoute result = RoadRoute(
        path: [
          if (points is List)
            for (final Object? p in points)
              if (p is List && p.length >= 2)
                GeoPoint((p[1] as num).toDouble(), (p[0] as num).toDouble()),
        ],
        distanceMeters: (best['distance'] as num?)?.toDouble() ?? 0,
        durationSeconds: (best['duration'] as num?)?.toDouble() ?? 0,
      );
      _lastStops = List.of(stops);
      _lastRoute = result;
      return result;
    } on DioException catch (error) {
      throw NetworkFailure(error.message ?? 'Route request failed.');
    }
  }

  static bool _near(List<GeoPoint>? a, List<GeoPoint> b) {
    if (a == null || a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (_meters(a[i], b[i]) > _moveMeters) return false;
    }
    return true;
  }

  static double _meters(GeoPoint a, GeoPoint b) {
    const double earth = 6371000;
    double rad(double d) => d * math.pi / 180;
    final double dLat = rad(b.latitude - a.latitude);
    final double dLng = rad(b.longitude - a.longitude);
    final double h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(a.latitude)) *
            math.cos(rad(b.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earth * math.asin(math.sqrt(h));
  }
}

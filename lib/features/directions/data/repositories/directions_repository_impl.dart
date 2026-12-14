import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/features/directions/data/datasources/osrm_directions_datasource.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/features/directions/domain/repositories/directions_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// Asks the router again only when a stop moved more than [_moveMeters]
/// (the rider drove on) or the stops changed; otherwise it answers with the
/// last route. Tracking re-reads the order every few seconds, and the
/// public router must not be asked that often.
final class DirectionsRepositoryImpl implements DirectionsRepository {
  DirectionsRepositoryImpl(this._source);

  final DirectionsDataSource _source;

  static const double _moveMeters = 100;

  List<GeoPoint>? _lastStops;
  RoadRoute? _lastRoute;

  @override
  Future<Either<Failure, RoadRoute>> route(List<GeoPoint> stops) async {
    final RoadRoute? cached = _lastRoute;
    if (cached != null && _near(_lastStops, stops)) return Right(cached);
    final Either<Failure, RoadRoute> result = await guardRequest(
      () => _source.route(stops),
    );
    result.fold((_) {}, (route) {
      _lastStops = List.of(stops);
      _lastRoute = route;
    });
    return result;
  }

  static bool _near(List<GeoPoint>? a, List<GeoPoint> b) {
    if (a == null || a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (_meters(a[i], b[i]) > _moveMeters) return false;
    }
    return true;
  }

  /// Distance on the earth's surface (haversine).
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

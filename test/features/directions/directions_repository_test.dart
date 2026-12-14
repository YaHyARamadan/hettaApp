import 'package:flutter_test/flutter_test.dart';
import 'package:hetta/features/directions/data/datasources/osrm_directions_datasource.dart';
import 'package:hetta/features/directions/data/repositories/directions_repository_impl.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

final class _Router implements DirectionsDataSource {
  int calls = 0;

  @override
  Future<RoadRoute> route(List<GeoPoint> stops) async {
    calls++;
    return RoadRoute(path: stops, distanceMeters: 1200, durationSeconds: 300);
  }
}

void main() {
  const GeoPoint door = GeoPoint(31.2001, 29.9187);

  test('asks again only when the rider really moved', () async {
    final _Router router = _Router();
    final repo = DirectionsRepositoryImpl(router);

    await repo.route(const [GeoPoint(31.2100, 29.9100), door]);
    // About 30 m further: the same route is reused.
    await repo.route(const [GeoPoint(31.2102, 29.9102), door]);
    expect(router.calls, 1);

    // About 1 km further: a new route.
    await repo.route(const [GeoPoint(31.2190, 29.9100), door]);
    expect(router.calls, 2);
  });

  test('a new stop asks again', () async {
    final _Router router = _Router();
    final repo = DirectionsRepositoryImpl(router);

    await repo.route(const [GeoPoint(31.21, 29.91), door]);
    await repo.route(const [
      GeoPoint(31.21, 29.91),
      GeoPoint(31.205, 29.915),
      door,
    ]);
    expect(router.calls, 2);
  });

  test('minutes round up', () {
    expect(const RoadRoute(path: [], durationSeconds: 61).minutes, 2);
  });
}

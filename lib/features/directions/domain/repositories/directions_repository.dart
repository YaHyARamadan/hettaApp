import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

abstract interface class DirectionsRepository {
  /// The driving route through [stops], in order (two or more).
  Future<Either<Failure, RoadRoute>> route(List<GeoPoint> stops);
}

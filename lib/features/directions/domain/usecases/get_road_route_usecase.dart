import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:hetta/features/directions/domain/repositories/directions_repository.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

class GetRoadRouteUseCase {
  const GetRoadRouteUseCase(this._repository);

  final DirectionsRepository _repository;

  Future<Either<Failure, RoadRoute>> call(List<GeoPoint> stops) {
    if (stops.length < 2) {
      return Future.value(const Left(ValidationFailure('Two stops needed.')));
    }
    return _repository.route(stops);
  }
}

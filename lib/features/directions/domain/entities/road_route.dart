import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// The way along the roads through some stops, like a navigation app draws
/// it: the line to follow, how far it is and how long it takes by car.
final class RoadRoute extends Equatable {
  const RoadRoute({
    required this.path,
    this.distanceMeters = 0,
    this.durationSeconds = 0,
    this.followsRoads = true,
  });

  /// A straight line through [stops], when no road route could be found.
  const RoadRoute.straight(this.path)
    : distanceMeters = 0,
      durationSeconds = 0,
      followsRoads = false;

  final List<GeoPoint> path;
  final double distanceMeters;
  final double durationSeconds;

  /// False for the straight-line fallback: there is no distance or time.
  final bool followsRoads;

  int get minutes => (durationSeconds / 60).ceil();

  @override
  List<Object?> get props => [
    path,
    distanceMeters,
    durationSeconds,
    followsRoads,
  ];
}

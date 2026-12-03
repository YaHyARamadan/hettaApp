import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// The points of one order on a map: where it goes, where it is bought (if
/// the customer chose a place) and where the rider is now.
final class TrackingMap extends Equatable {
  const TrackingMap({
    this.destination,
    this.pickup,
    this.pickupLabel = '',
    this.rider,
  });

  final GeoPoint? destination;
  final GeoPoint? pickup;
  final String pickupLabel;
  final GeoPoint? rider;

  bool get isEmpty => destination == null && pickup == null && rider == null;

  List<GeoPoint> get points => [?destination, ?pickup, ?rider];

  @override
  List<Object?> get props => [destination, pickup, pickupLabel, rider];
}

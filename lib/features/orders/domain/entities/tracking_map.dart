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

  factory TrackingMap.fromJson(Map<String, dynamic>? row) {
    GeoPoint? point(String lat, String lng) {
      final num? a = row?[lat] as num?;
      final num? b = row?[lng] as num?;
      return a == null || b == null
          ? null
          : GeoPoint(a.toDouble(), b.toDouble());
    }

    return TrackingMap(
      destination: point('dest_lat', 'dest_lng'),
      pickup: point('pickup_lat', 'pickup_lng'),
      pickupLabel: '${row?['pickup_label'] ?? ''}',
      rider: point('rider_lat', 'rider_lng'),
    );
  }

  @override
  List<Object?> get props => [destination, pickup, pickupLabel, rider];
}

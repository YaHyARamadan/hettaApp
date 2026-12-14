import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A latitude and longitude in degrees.
final class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// The straight-line distance to [other] over the earth's surface, in km
  /// (haversine).
  double distanceKmTo(GeoPoint other) {
    const double earthKm = 6371;
    double rad(double degrees) => degrees * math.pi / 180;
    final double dLat = rad(other.latitude - latitude);
    final double dLng = rad(other.longitude - longitude);
    final double a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) *
            math.cos(rad(other.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthKm * math.asin(math.min(1, math.sqrt(a)));
  }

  @override
  List<Object?> get props => [latitude, longitude];
}

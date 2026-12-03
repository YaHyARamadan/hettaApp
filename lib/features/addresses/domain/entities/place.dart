import 'package:equatable/equatable.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';

/// A named place on the map: what the reverse geocoder returns for a point,
/// or what a search suggests.
final class Place extends Equatable {
  const Place({required this.point, required this.street, required this.city});

  final GeoPoint point;
  final String street;
  final String city;

  @override
  List<Object?> get props => [point, street, city];
}

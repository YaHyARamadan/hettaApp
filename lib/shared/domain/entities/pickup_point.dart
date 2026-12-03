import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// A place the customer wants the order bought from, picked on the map.
final class PickupPoint extends Equatable {
  const PickupPoint({required this.point, required this.label});

  final GeoPoint point;
  final String label;

  @override
  List<Object?> get props => [point, label];
}

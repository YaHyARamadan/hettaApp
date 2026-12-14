import 'package:equatable/equatable.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';

/// A place and how far it is from the customer.
final class NearbyPlace extends Equatable {
  const NearbyPlace({required this.place, this.distanceKm});

  final PartnerPlace place;

  /// Null when the customer's location (or the place's) is unknown.
  final double? distanceKm;

  @override
  List<Object?> get props => [place, distanceKm];
}

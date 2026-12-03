import 'package:equatable/equatable.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/geo_point.dart';

/// An address the user is adding, before the backend gives it an id.
final class NewAddress extends Equatable {
  const NewAddress({
    required this.type,
    required this.label,
    required this.street,
    required this.city,
    required this.point,
  });

  final AddressType type;
  final String label;
  final String street;
  final String city;
  final GeoPoint point;

  @override
  List<Object?> get props => [type, label, street, city, point];
}

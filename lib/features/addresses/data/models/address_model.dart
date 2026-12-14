import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/entities/new_address.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

final class AddressModel {
  const AddressModel({
    required this.id,
    required this.type,
    required this.label,
    required this.street,
    required this.city,
    required this.isDefault,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String type;
  final String label;
  final String street;
  final String city;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
    id: '${json['id'] ?? ''}',
    type: '${json['type'] ?? ''}',
    label: '${json['label'] ?? ''}',
    street: '${json['street'] ?? ''}',
    city: '${json['city'] ?? ''}',
    isDefault: (json['isDefault'] ?? json['is_default']) == true,
    latitude: (json['lat'] as num?)?.toDouble(),
    longitude: (json['lng'] as num?)?.toDouble(),
  );

  Address toEntity() => Address(
    id: id,
    type: AddressType.values.asNameMap()[type] ?? AddressType.other,
    label: label,
    street: street,
    city: city,
    isDefault: isDefault,
    point: switch ((latitude, longitude)) {
      (final double lat, final double lng) when lat != 0 || lng != 0 =>
        GeoPoint(lat, lng),
      _ => null,
    },
  );
}

/// The body of "add address": what the backend stores.
final class NewAddressModel {
  const NewAddressModel({
    required this.type,
    required this.label,
    required this.street,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  factory NewAddressModel.fromEntity(NewAddress address) => NewAddressModel(
    type: address.type.name,
    label: address.label,
    street: address.street,
    city: address.city,
    latitude: address.point.latitude,
    longitude: address.point.longitude,
  );

  final String type;
  final String label;
  final String street;
  final String city;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    'type': type,
    'label': label,
    'street': street,
    'city': city,
    'lat': latitude,
    'lng': longitude,
  };
}

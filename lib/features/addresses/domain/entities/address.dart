import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

enum AddressType { home, work, other }

final class Address extends Equatable {
  const Address({
    required this.id,
    required this.type,
    required this.label,
    required this.street,
    required this.city,
    required this.isDefault,
    this.point,
  });

  final String id;
  final AddressType type;
  final String label;
  final String street;
  final String city;
  final bool isDefault;

  /// Where it is on the map; null for an address saved without a pin.
  final GeoPoint? point;

  factory Address.fromJson(Map<String, dynamic> json) {
    final double? lat = (json['lat'] as num?)?.toDouble();
    final double? lng = (json['lng'] as num?)?.toDouble();
    return Address(
      id: '${json['id'] ?? ''}',
      type: AddressType.values.asNameMap()['${json['type'] ?? ''}'] ??
          AddressType.other,
      label: '${json['label'] ?? ''}',
      street: '${json['street'] ?? ''}',
      city: '${json['city'] ?? ''}',
      isDefault: (json['isDefault'] ?? json['is_default']) == true,
      point: switch ((lat, lng)) {
        (final double la, final double ln) when la != 0 || ln != 0 =>
          GeoPoint(la, ln),
        _ => null,
      },
    );
  }

  /// Where the customer is, for distances: the default address's pin, else
  /// the newest pinned one ([addresses] as the app lists them: the default
  /// first, then oldest to newest). The home page reads it the same way.
  static GeoPoint? customerPoint(List<Address> addresses) =>
      addresses
          .where((a) => a.isDefault && a.point != null)
          .firstOrNull
          ?.point ??
      addresses.where((a) => a.point != null).lastOrNull?.point;

  @override
  List<Object?> get props => [id, type, label, street, city, isDefault, point];
}

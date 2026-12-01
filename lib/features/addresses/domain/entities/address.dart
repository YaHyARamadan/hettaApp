import 'package:equatable/equatable.dart';

enum AddressType { home, work, other }

final class Address extends Equatable {
  const Address({
    required this.id,
    required this.type,
    required this.label,
    required this.street,
    required this.city,
    required this.isDefault,
  });

  final String id;
  final AddressType type;
  final String label;
  final String street;
  final String city;
  final bool isDefault;

  @override
  List<Object?> get props => [id, type, label, street, city, isDefault];
}

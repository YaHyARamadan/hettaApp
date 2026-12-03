import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// A shop the business has an agreement with, on the map under a category.
final class PartnerPlace extends Equatable {
  const PartnerPlace({
    this.id = '',
    this.categoryId = '',
    this.nameEn = '',
    this.nameAr = '',
    this.address = '',
    this.point = const GeoPoint(0, 0),
    this.phone = '',
    this.email = '',
    this.active = true,
    this.descriptionEn = '',
    this.descriptionAr = '',
    this.opensAt = '',
    this.closesAt = '',
    this.acceptsOrders = true,
  });

  final String id;
  final String categoryId;
  final String nameEn;
  final String nameAr;
  final String address;
  final GeoPoint point;
  final String phone;
  final String email;
  final bool active;
  final String descriptionEn;
  final String descriptionAr;

  /// Opening hours as `HH:mm`; empty when not set.
  final String opensAt;
  final String closesAt;

  /// The store takes orders right now (the owner can pause it).
  final bool acceptsOrders;

  bool get isNew => id.isEmpty;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  @override
  List<Object?> get props => [
    id,
    categoryId,
    nameEn,
    nameAr,
    address,
    point,
    phone,
    email,
    active,
    descriptionEn,
    descriptionAr,
    opensAt,
    closesAt,
    acceptsOrders,
  ];
}

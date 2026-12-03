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
  ];
}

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
    this.logoUrl = '',
    this.coverUrl = '',
    this.rating,
    this.priceForTwoPiasters,
    this.discountPercent,
    this.menuImages = const [],
    this.galleryImages = const [],
    this.amenities = const [],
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

  /// Picture URLs; empty when not set.
  final String logoUrl;
  final String coverUrl;

  /// Stars out of 5, typed by the admin; null when not rated.
  final double? rating;

  /// The usual bill for two people; null when not set.
  final int? priceForTwoPiasters;

  /// The discount the place gives Hetta customers; null when none.
  final int? discountPercent;

  /// Pictures of the paper menu and of the place.
  final List<String> menuImages;
  final List<String> galleryImages;

  /// Keys such as `wifi` or `parking` (see [PlaceAmenity]).
  final List<String> amenities;

  bool get isNew => id.isEmpty;

  bool get hasPoint => point.latitude != 0 || point.longitude != 0;

  /// The picture for a card: the cover, else the logo; empty when neither.
  String get cardImage => coverUrl.isNotEmpty ? coverUrl : logoUrl;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  String description(String languageCode) =>
      languageCode == 'ar' ? descriptionAr : descriptionEn;

  /// A copy with the given fields replaced. The nullable numbers take a
  /// function so they can be cleared: `rating: () => null`.
  PartnerPlace copyWith({
    String? categoryId,
    String? nameEn,
    String? nameAr,
    String? address,
    GeoPoint? point,
    String? phone,
    String? email,
    bool? active,
    String? descriptionEn,
    String? descriptionAr,
    String? opensAt,
    String? closesAt,
    bool? acceptsOrders,
    String? logoUrl,
    String? coverUrl,
    double? Function()? rating,
    int? Function()? priceForTwoPiasters,
    int? Function()? discountPercent,
    List<String>? menuImages,
    List<String>? galleryImages,
    List<String>? amenities,
  }) => PartnerPlace(
    id: id,
    categoryId: categoryId ?? this.categoryId,
    nameEn: nameEn ?? this.nameEn,
    nameAr: nameAr ?? this.nameAr,
    address: address ?? this.address,
    point: point ?? this.point,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    active: active ?? this.active,
    descriptionEn: descriptionEn ?? this.descriptionEn,
    descriptionAr: descriptionAr ?? this.descriptionAr,
    opensAt: opensAt ?? this.opensAt,
    closesAt: closesAt ?? this.closesAt,
    acceptsOrders: acceptsOrders ?? this.acceptsOrders,
    logoUrl: logoUrl ?? this.logoUrl,
    coverUrl: coverUrl ?? this.coverUrl,
    rating: rating == null ? this.rating : rating(),
    priceForTwoPiasters: priceForTwoPiasters == null
        ? this.priceForTwoPiasters
        : priceForTwoPiasters(),
    discountPercent: discountPercent == null
        ? this.discountPercent
        : discountPercent(),
    menuImages: menuImages ?? this.menuImages,
    galleryImages: galleryImages ?? this.galleryImages,
    amenities: amenities ?? this.amenities,
  );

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
    logoUrl,
    coverUrl,
    rating,
    priceForTwoPiasters,
    discountPercent,
    menuImages,
    galleryImages,
    amenities,
  ];
}

/// The amenities a place page can show, by the key stored in the database.
enum PlaceAmenity {
  wifi,
  parking,
  outdoor,
  family,
  ac,
  accessible,
  smoking,
  kids;

  static PlaceAmenity? parse(String key) =>
      PlaceAmenity.values.asNameMap()[key];
}

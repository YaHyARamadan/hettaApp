import 'package:equatable/equatable.dart';

/// A product as the admin edits it, in both languages. An empty [id] is a
/// product that is not saved yet.
final class ManagedProduct extends Equatable {
  const ManagedProduct({
    this.id = '',
    this.categoryId = '',
    this.nameEn = '',
    this.nameAr = '',
    this.descriptionEn = '',
    this.descriptionAr = '',
    this.priceInPiasters = 0,
    this.originalPriceInPiasters,
    this.imageUrl = '',
    this.isPopular = false,
    this.storeId,
  });

  final String id;
  final String categoryId;
  final String nameEn;
  final String nameAr;
  final String descriptionEn;
  final String descriptionAr;
  final int priceInPiasters;

  /// The price before a discount, shown struck through. Null without one.
  final int? originalPriceInPiasters;
  final String imageUrl;
  final bool isPopular;

  /// The partner store it belongs to; null for Hetta's own catalog.
  final String? storeId;

  bool get isNew => id.isEmpty;

  ManagedProduct copyWith({String? imageUrl}) => ManagedProduct(
    id: id,
    categoryId: categoryId,
    nameEn: nameEn,
    nameAr: nameAr,
    descriptionEn: descriptionEn,
    descriptionAr: descriptionAr,
    priceInPiasters: priceInPiasters,
    originalPriceInPiasters: originalPriceInPiasters,
    imageUrl: imageUrl ?? this.imageUrl,
    isPopular: isPopular,
    storeId: storeId,
  );

  @override
  List<Object?> get props => [
    id,
    categoryId,
    nameEn,
    nameAr,
    descriptionEn,
    descriptionAr,
    priceInPiasters,
    originalPriceInPiasters,
    imageUrl,
    isPopular,
    storeId,
  ];
}

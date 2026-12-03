import 'package:equatable/equatable.dart';

final class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.priceInPiasters,
    required this.imageUrl,
    this.description = '',
    this.categoryId = '',
    this.originalPriceInPiasters,
    this.rating,
    this.storeId,
  });

  final String id;
  final String name;
  final int priceInPiasters;
  final String imageUrl;
  final String description;
  final String categoryId;

  /// The price before a discount, when the product is on sale.
  final int? originalPriceInPiasters;
  final double? rating;

  /// The partner store selling it; null for Hetta's own catalog.
  final String? storeId;

  /// The discount as a whole percentage, or null when not on sale.
  int? get discountPercent {
    final int? original = originalPriceInPiasters;
    if (original == null || original <= priceInPiasters) return null;
    return ((original - priceInPiasters) * 100 / original).round();
  }

  @override
  List<Object?> get props => [
    id,
    name,
    priceInPiasters,
    imageUrl,
    description,
    categoryId,
    originalPriceInPiasters,
    rating,
    storeId,
  ];
}

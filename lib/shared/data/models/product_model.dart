import 'package:hetta/shared/domain/entities/product.dart';

final class ProductModel {
  const ProductModel({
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
  final int? originalPriceInPiasters;
  final double? rating;
  final String? storeId;

  /// Reads the REST shape (camelCase) and the Supabase row shape
  /// (snake_case), so both backends share one model.
  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    priceInPiasters: _int(json['priceInPiasters'] ?? json['price_piasters']),
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
    description: '${json['description'] ?? ''}',
    categoryId: '${json['categoryId'] ?? json['category_id'] ?? ''}',
    originalPriceInPiasters: _intOrNull(
      json['originalPriceInPiasters'] ?? json['original_price_piasters'],
    ),
    rating: double.tryParse('${json['rating']}'),
    storeId: (json['storeId'] ?? json['store_id'])?.toString(),
  );

  Product toEntity() => Product(
    id: id,
    name: name,
    priceInPiasters: priceInPiasters,
    imageUrl: imageUrl,
    description: description,
    categoryId: categoryId,
    originalPriceInPiasters: originalPriceInPiasters,
    rating: rating,
    storeId: storeId,
  );

  static int _int(Object? value) => int.tryParse('${value ?? 0}') ?? 0;

  static int? _intOrNull(Object? value) =>
      value == null ? null : int.tryParse('$value');
}

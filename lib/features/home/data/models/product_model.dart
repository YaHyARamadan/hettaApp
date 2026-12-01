import 'package:hetta/features/home/domain/entities/product.dart';

final class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.priceInPiasters,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final int priceInPiasters;
  final String imageUrl;

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    priceInPiasters: int.tryParse('${json['priceInPiasters'] ?? 0}') ?? 0,
    imageUrl: '${json['imageUrl'] ?? ''}',
  );

  Product toEntity() => Product(
    id: id,
    name: name,
    priceInPiasters: priceInPiasters,
    imageUrl: imageUrl,
  );
}

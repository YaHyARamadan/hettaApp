import 'package:hetta/features/catalog/domain/entities/category.dart';

final class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String imageUrl;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
  );

  Category toEntity() => Category(id: id, name: name, imageUrl: imageUrl);
}

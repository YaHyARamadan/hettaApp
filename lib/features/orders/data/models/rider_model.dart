import 'package:hetta/features/orders/domain/entities/rider.dart';

final class RiderModel {
  const RiderModel({
    required this.name,
    required this.rating,
    required this.phone,
    required this.imageUrl,
  });

  final String name;
  final double rating;
  final String phone;
  final String imageUrl;

  factory RiderModel.fromJson(Map<String, dynamic> json) => RiderModel(
    name: '${json['name'] ?? ''}',
    rating: double.tryParse('${json['rating'] ?? 0}') ?? 0,
    phone: '${json['phone'] ?? ''}',
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
  );

  Rider toEntity() =>
      Rider(name: name, rating: rating, phone: phone, imageUrl: imageUrl);
}

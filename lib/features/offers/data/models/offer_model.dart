import 'package:hetta/features/offers/domain/entities/offer.dart';

final class OfferModel {
  const OfferModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;

  factory OfferModel.fromJson(Map<String, dynamic> json) => OfferModel(
    id: '${json['id'] ?? ''}',
    title: '${json['title'] ?? ''}',
    subtitle: '${json['subtitle'] ?? ''}',
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
  );

  Offer toEntity() =>
      Offer(id: id, title: title, subtitle: subtitle, imageUrl: imageUrl);
}

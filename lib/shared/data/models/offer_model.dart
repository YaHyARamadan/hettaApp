import 'package:hetta/shared/domain/entities/offer.dart';

final class OfferModel {
  const OfferModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.featured = false,
    this.theme = 'yellow',
    this.storeId,
    this.priority = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final bool featured;
  final String theme;
  final String? storeId;
  final int priority;

  factory OfferModel.fromJson(Map<String, dynamic> json) => OfferModel(
    id: '${json['id'] ?? ''}',
    title: '${json['title'] ?? ''}',
    subtitle: '${json['subtitle'] ?? ''}',
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
    featured: json['featured'] == true,
    theme: '${json['theme'] ?? 'yellow'}',
    storeId: json['store_id']?.toString(),
    priority: (json['priority'] as num?)?.toInt() ?? 0,
  );

  Offer toEntity() => Offer(
    id: id,
    title: title,
    subtitle: subtitle,
    imageUrl: imageUrl,
    featured: featured,
    theme: OfferTheme.parse(theme),
    storeId: storeId,
    priority: priority,
  );
}

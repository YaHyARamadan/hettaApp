import 'package:hetta/features/orders/domain/entities/order_item.dart';

final class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String imageUrl;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    imageUrl: '${json['imageUrl'] ?? json['image_url'] ?? ''}',
  );

  OrderItem toEntity() => OrderItem(id: id, name: name, imageUrl: imageUrl);
}

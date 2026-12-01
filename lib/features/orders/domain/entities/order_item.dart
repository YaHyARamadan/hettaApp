import 'package:equatable/equatable.dart';

final class OrderItem extends Equatable {
  const OrderItem({
    required this.id,
    required this.name,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String imageUrl;

  @override
  List<Object?> get props => [id, name, imageUrl];
}

import 'package:equatable/equatable.dart';

final class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.priceInPiasters,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final int priceInPiasters;
  final String imageUrl;

  @override
  List<Object?> get props => [id, name, priceInPiasters, imageUrl];
}

import 'package:equatable/equatable.dart';

final class Rider extends Equatable {
  const Rider({
    required this.name,
    required this.rating,
    required this.phone,
    required this.imageUrl,
  });

  final String name;
  final double rating;
  final String phone;
  final String imageUrl;

  @override
  List<Object?> get props => [name, rating, phone, imageUrl];
}

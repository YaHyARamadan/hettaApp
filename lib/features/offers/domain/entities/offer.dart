import 'package:equatable/equatable.dart';

final class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;

  @override
  List<Object?> get props => [id, title, subtitle, imageUrl];
}

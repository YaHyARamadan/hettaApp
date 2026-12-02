import 'package:equatable/equatable.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/offers/domain/entities/offer.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';

final class HomeContent extends Equatable {
  const HomeContent({
    required this.deliveryCity,
    required this.hasUnreadNotifications,
    required this.categories,
    required this.offers,
    required this.popularProducts,
  });

  final String deliveryCity;
  final bool hasUnreadNotifications;
  final List<Category> categories;
  final List<Offer> offers;
  final List<Product> popularProducts;

  @override
  List<Object?> get props => [
    deliveryCity,
    hasUnreadNotifications,
    categories,
    offers,
    popularProducts,
  ];
}

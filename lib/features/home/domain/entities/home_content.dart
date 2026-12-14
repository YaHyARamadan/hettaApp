import 'package:equatable/equatable.dart';
import 'package:hetta/features/home/domain/entities/home_voucher.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/domain/entities/product.dart';

final class HomeContent extends Equatable {
  const HomeContent({
    required this.deliveryCity,
    required this.hasUnreadNotifications,
    required this.categories,
    required this.offers,
    required this.popularProducts,
    this.discountedProducts = const [],
    this.vouchers = const [],
    this.userPoint,
  });

  final String deliveryCity;
  final bool hasUnreadNotifications;
  final List<Category> categories;

  /// The banners, highest priority first.
  final List<Offer> offers;

  /// Hetta's own products only; a restaurant's products show on its page.
  final List<Product> popularProducts;
  final List<Product> discountedProducts;
  final List<HomeVoucher> vouchers;

  /// Where the customer gets deliveries (their default address); null when
  /// they have no address with a map point.
  final GeoPoint? userPoint;

  HomeContent withOffers(List<Offer> offers) => HomeContent(
    deliveryCity: deliveryCity,
    hasUnreadNotifications: hasUnreadNotifications,
    categories: categories,
    offers: offers,
    popularProducts: popularProducts,
    discountedProducts: discountedProducts,
    vouchers: vouchers,
    userPoint: userPoint,
  );

  @override
  List<Object?> get props => [
    deliveryCity,
    hasUnreadNotifications,
    categories,
    offers,
    popularProducts,
    discountedProducts,
    vouchers,
    userPoint,
  ];
}

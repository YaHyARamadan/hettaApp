import 'package:hetta/features/home/data/models/home_voucher_model.dart';
import 'package:hetta/features/home/domain/entities/home_content.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/offer_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

final class HomeContentModel {
  const HomeContentModel({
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
  final List<CategoryModel> categories;
  final List<OfferModel> offers;
  final List<ProductModel> popularProducts;
  final List<ProductModel> discountedProducts;
  final List<HomeVoucherModel> vouchers;
  final GeoPoint? userPoint;

  factory HomeContentModel.fromJson(Map<String, dynamic> json) =>
      HomeContentModel(
        deliveryCity: '${json['deliveryCity'] ?? ''}',
        hasUnreadNotifications: json['hasUnreadNotifications'] == true,
        categories: _listOf(json['categories'], CategoryModel.fromJson),
        offers: _listOf(json['offers'], OfferModel.fromJson),
        popularProducts: _listOf(
          json['popularProducts'],
          ProductModel.fromJson,
        ),
        discountedProducts: _listOf(
          json['discountedProducts'],
          ProductModel.fromJson,
        ),
        vouchers: _listOf(json['vouchers'], HomeVoucherModel.fromJson),
      );

  HomeContent toEntity() => HomeContent(
    deliveryCity: deliveryCity,
    hasUnreadNotifications: hasUnreadNotifications,
    categories: categories.map((model) => model.toEntity()).toList(),
    offers: offers.map((model) => model.toEntity()).toList(),
    popularProducts: popularProducts.map((model) => model.toEntity()).toList(),
    discountedProducts: discountedProducts
        .map((model) => model.toEntity())
        .toList(),
    vouchers: vouchers.map((model) => model.toEntity()).toList(),
    userPoint: userPoint,
  );

  static List<T> _listOf<T>(
    Object? value,
    T Function(Map<String, dynamic>) fromJson,
  ) => value is List
      ? value
            .whereType<Map>()
            .map((item) => fromJson(Map<String, dynamic>.from(item)))
            .toList()
      : <T>[];
}

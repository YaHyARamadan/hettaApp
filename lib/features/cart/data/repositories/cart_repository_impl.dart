import 'package:hetta/features/cart/domain/entities/promo.dart';

import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/errors/guard_request.dart';
import 'package:hetta/core/storage/local_storage.dart';
import 'package:hetta/features/cart/data/datasources/pricing_remote_datasource.dart';
import 'package:hetta/features/cart/data/datasources/promo_remote_datasource.dart';
import 'package:hetta/features/cart/data/models/cart_item_model.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';
import 'package:hetta/features/cart/domain/repositories/cart_repository.dart';

final class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(
    this._localStorage,
    this._promoDataSource,
    this._pricingDataSource,
  );

  final LocalStorage _localStorage;
  final PromoRemoteDataSource _promoDataSource;
  final PricingRemoteDataSource _pricingDataSource;

  @override
  Future<List<CartItem>> loadCart() async {
    final String? json = _localStorage.getCart();
    if (json == null) return const [];
    try {
      return [
        for (final Object? item in jsonDecode(json) as List)
          if (item is Map)
            CartItemModel.fromJson(Map<String, dynamic>.from(item)),
      ];
    } on FormatException {
      // A cart saved by an older version that can't be read starts empty.
      return const [];
    }
  }

  @override
  Future<void> saveCart(List<CartItem> items) => _localStorage.setCart(
    jsonEncode([for (final item in items) CartItemModel.toJson(item)]),
  );

  @override
  Future<Either<Failure, Promo>> validatePromo(String code) =>
      guardRequest(() => _promoDataSource.lookup(code));

  @override
  Future<Either<Failure, Pricing>> loadPricing() =>
      guardRequest(_pricingDataSource.getPricing);
}

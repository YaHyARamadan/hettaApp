import 'package:hetta/features/cart/domain/entities/promo.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/features/cart/domain/entities/pricing.dart';

/// The cart lives on the device until the order is placed.
abstract interface class CartRepository {
  Future<List<CartItem>> loadCart();

  Future<void> saveCart(List<CartItem> items);

  /// The discount percentage for [code], or a failure when it isn't valid.
  Future<Either<Failure, Promo>> validatePromo(String code);

  /// The delivery rules and membership, from the database.
  Future<Either<Failure, Pricing>> loadPricing();
}

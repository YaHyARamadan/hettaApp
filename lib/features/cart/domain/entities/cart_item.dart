import 'package:equatable/equatable.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';
import 'package:hetta/features/catalog/domain/entities/product_option.dart';

/// One cart line: a product in one configuration (size and add-ons).
final class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
    this.size,
    this.addOns = const [],
  });

  final Product product;
  final ProductOption? size;
  final List<ProductOption> addOns;
  final int quantity;

  /// Identifies the configuration, so the same product with another size or
  /// other add-ons is a separate line.
  String get key {
    final List<String> addOnIds = [for (final addOn in addOns) addOn.id]
      ..sort();
    return [product.id, size?.id ?? '', ...addOnIds].join('|');
  }

  int get unitPriceInPiasters =>
      product.priceInPiasters +
      (size?.priceDeltaInPiasters ?? 0) +
      addOns.fold(0, (int sum, addOn) => sum + addOn.priceDeltaInPiasters);

  int get totalInPiasters => unitPriceInPiasters * quantity;

  CartItem withQuantity(int quantity) => CartItem(
    product: product,
    size: size,
    addOns: addOns,
    quantity: quantity,
  );

  @override
  List<Object?> get props => [product, size, addOns, quantity];
}

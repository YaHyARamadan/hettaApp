import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

/// One cart line: a product in one configuration (size and add-ons).
final class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
    this.size,
    this.addOns = const [],
    this.note = '',
  });

  final Product product;
  final ProductOption? size;
  final List<ProductOption> addOns;
  final int quantity;

  /// What the customer asked for this product ("no onions"); empty for none.
  final String note;

  /// Identifies the configuration, so the same product with another size,
  /// other add-ons or another note is a separate line.
  String get key {
    final List<String> addOnIds = [for (final addOn in addOns) addOn.id]
      ..sort();
    return [
      product.id,
      size?.id ?? '',
      ...addOnIds,
      if (note.isNotEmpty) 'note:${note.hashCode}',
    ].join('|');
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
    note: note,
  );

  @override
  List<Object?> get props => [product, size, addOns, quantity, note];
}

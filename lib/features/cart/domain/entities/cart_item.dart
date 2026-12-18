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

  Map<String, dynamic> toJson() => {
    'product': {
      'id': product.id,
      'name': product.name,
      'priceInPiasters': product.priceInPiasters,
      'imageUrl': product.imageUrl,
      'categoryId': product.categoryId,
      'storeId': product.storeId,
    },
    'size': size == null ? null : _optionToJson(size!),
    'addOns': [for (final addOn in addOns) _optionToJson(addOn)],
    'quantity': quantity,
    if (note.isNotEmpty) 'note': note,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> product = Map<String, dynamic>.from(
      json['product'] as Map,
    );
    final Object? size = json['size'];
    return CartItem(
      product: Product(
        id: '${product['id']}',
        name: '${product['name']}',
        priceInPiasters: product['priceInPiasters'] as int? ?? 0,
        imageUrl: '${product['imageUrl'] ?? ''}',
        categoryId: '${product['categoryId'] ?? ''}',
        storeId: product['storeId'] as String?,
      ),
      size: size is Map
          ? _optionFromJson(Map<String, dynamic>.from(size))
          : null,
      addOns: [
        for (final Object? addOn in json['addOns'] as List? ?? [])
          if (addOn is Map) _optionFromJson(Map<String, dynamic>.from(addOn)),
      ],
      quantity: json['quantity'] as int? ?? 1,
      note: '${json['note'] ?? ''}',
    );
  }

  static Map<String, dynamic> _optionToJson(ProductOption option) => {
    'id': option.id,
    'name': option.name,
    'priceDeltaInPiasters': option.priceDeltaInPiasters,
  };

  static ProductOption _optionFromJson(Map<String, dynamic> json) =>
      ProductOption(
        id: '${json['id']}',
        name: '${json['name']}',
        priceDeltaInPiasters: json['priceDeltaInPiasters'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [product, size, addOns, quantity, note];
}

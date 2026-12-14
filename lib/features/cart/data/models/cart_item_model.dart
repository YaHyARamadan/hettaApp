import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

/// Encodes cart lines for device storage. It keeps a snapshot of the product
/// so the cart shows without a network call; the server reprices the order
/// when it is placed.
abstract final class CartItemModel {
  static Map<String, dynamic> toJson(CartItem item) => {
    'product': {
      'id': item.product.id,
      'name': item.product.name,
      'priceInPiasters': item.product.priceInPiasters,
      'imageUrl': item.product.imageUrl,
      'categoryId': item.product.categoryId,
      'storeId': item.product.storeId,
    },
    'size': item.size == null ? null : _optionToJson(item.size!),
    'addOns': [for (final addOn in item.addOns) _optionToJson(addOn)],
    'quantity': item.quantity,
    if (item.note.isNotEmpty) 'note': item.note,
  };

  static CartItem fromJson(Map<String, dynamic> json) {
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
}

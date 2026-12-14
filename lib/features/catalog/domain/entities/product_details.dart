import 'package:equatable/equatable.dart';
import 'package:hetta/features/catalog/domain/entities/product_store.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

/// A product with the sizes and add-ons it can be ordered with.
final class ProductDetails extends Equatable {
  const ProductDetails({
    required this.product,
    this.sizes = const [],
    this.addOns = const [],
    this.store,
  });

  final Product product;
  final List<ProductOption> sizes;
  final List<ProductOption> addOns;

  /// Where it comes from; null for Hetta's own products.
  final ProductStore? store;

  @override
  List<Object?> get props => [product, sizes, addOns, store];
}

import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/entities/product_store.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

final class ProductOptionModel {
  const ProductOptionModel({
    required this.id,
    required this.name,
    required this.priceDeltaInPiasters,
  });

  final String id;
  final String name;
  final int priceDeltaInPiasters;

  factory ProductOptionModel.fromJson(
    Map<String, dynamic> json,
  ) => ProductOptionModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    priceDeltaInPiasters:
        int.tryParse(
          '${json['priceDeltaInPiasters'] ?? json['price_delta_piasters'] ?? 0}',
        ) ??
        0,
  );

  ProductOption toEntity() => ProductOption(
    id: id,
    name: name,
    priceDeltaInPiasters: priceDeltaInPiasters,
  );
}

final class ProductDetailsModel {
  const ProductDetailsModel({
    required this.product,
    this.sizes = const [],
    this.addOns = const [],
    this.store,
  });

  final ProductModel product;
  final List<ProductOptionModel> sizes;
  final List<ProductOptionModel> addOns;

  /// The embedded `partner_places` row ({id, name, logo_url}), if any.
  final Map<String, dynamic>? store;

  ProductDetails toEntity() => ProductDetails(
    product: product.toEntity(),
    sizes: [for (final size in sizes) size.toEntity()],
    addOns: [for (final addOn in addOns) addOn.toEntity()],
    store: switch (store) {
      final Map<String, dynamic> row when '${row['id'] ?? ''}'.isNotEmpty =>
        ProductStore(
          id: '${row['id']}',
          name: '${row['name'] ?? ''}',
          logoUrl: '${row['logo_url'] ?? ''}',
        ),
      _ => null,
    },
  );
}

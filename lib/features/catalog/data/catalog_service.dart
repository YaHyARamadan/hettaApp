import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/supabase/supabase_columns.dart';
import 'package:hetta/core/supabase/supabase_guard.dart';
import 'package:hetta/features/addresses/data/addresses_service.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/entities/product_store.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';
import 'package:hetta/features/places/data/places_service.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/data/models/category_model.dart';
import 'package:hetta/shared/data/models/product_model.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';

class CatalogService {
  static const int _ownProductsLimit = 300;

  Future<List<Category>> getCategories({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('categories')
            .select(
              'id,${SupabaseColumns.localized('name', languageCode)},image_url',
            )
            .order('sort', ascending: true);
        return [
          for (final row in rows) CategoryModel.fromJson(row).toEntity(),
        ];
      });

  Future<List<Product>> getOwnProducts({required String languageCode}) =>
      supabaseGuard(() async {
        final rows = await AppServices.supabase
            .from('products')
            .select(SupabaseColumns.product(languageCode))
            .isFilter('store_id', null)
            .order('sort', ascending: true)
            .limit(_ownProductsLimit);
        return [
          for (final row in rows) ProductModel.fromJson(row).toEntity(),
        ];
      });

  Future<List<CategoryShelf>> getShelves({required String languageCode}) async {
    final (categories, products) = await (
      getCategories(languageCode: languageCode),
      getOwnProducts(languageCode: languageCode),
    ).wait;
    return [
      for (final category in categories)
        CategoryShelf(
          category: category,
          products: [
            for (final product in products)
              if (product.categoryId == category.id) product,
          ],
        ),
    ];
  }

  Future<List<Product>> getProducts({
    required String categoryId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final bool ofStore = categoryId.startsWith('store:');
    var query = AppServices.supabase
        .from('products')
        .select(SupabaseColumns.product(languageCode));
    query = ofStore
        ? query.eq('store_id', categoryId.substring(6))
        : query.eq('category_id', categoryId).isFilter('store_id', null);
    final rows = await query.order('sort', ascending: true);
    return [for (final row in rows) ProductModel.fromJson(row).toEntity()];
  });

  Future<ProductDetails> getProductDetails({
    required String productId,
    required String languageCode,
  }) => supabaseGuard(() async {
    final Map<String, dynamic>? row = await AppServices.supabase
        .from('products')
        .select(
          '${SupabaseColumns.product(languageCode)},'
          'product_options(id,kind,sort,'
          '${SupabaseColumns.localized('name', languageCode)},'
          'price_delta_piasters),'
          'store:partner_places(id,'
          '${SupabaseColumns.localized('name', languageCode)},logo_url)',
        )
        .eq('id', productId)
        .maybeSingle();
    if (row == null) {
      throw ServerFailure('Product $productId not found.', code: 404);
    }
    final List<Map<String, dynamic>> options =
        [
          for (final Object? option in row['product_options'] as List? ?? [])
            if (option is Map) Map<String, dynamic>.from(option),
        ]..sort(
          (a, b) => (a['sort'] as int? ?? 0).compareTo(b['sort'] as int? ?? 0),
        );

    List<ProductOption> ofKind(String kind) => [
      for (final option in options)
        if (option['kind'] == kind)
          ProductOption(
            id: '${option['id'] ?? ''}',
            name: '${option['name'] ?? ''}',
            priceDeltaInPiasters:
                int.tryParse(
                  '${option['priceDeltaInPiasters'] ?? option['price_delta_piasters'] ?? 0}',
                ) ??
                0,
          ),
    ];
    final Object? store = row['store'];
    final Map<String, dynamic>? storeMap = store is Map
        ? Map<String, dynamic>.from(store)
        : null;
    return ProductDetails(
      product: ProductModel.fromJson(row).toEntity(),
      sizes: ofKind('size'),
      addOns: ofKind('addon'),
      store: storeMap != null && '${storeMap['id'] ?? ''}'.isNotEmpty
          ? ProductStore(
              id: '${storeMap['id']}',
              name: '${storeMap['name'] ?? ''}',
              logoUrl: '${storeMap['logo_url'] ?? ''}',
            )
          : null,
    );
  });

  Future<StorePage> getStorePage(
    String storeId, {
    required String languageCode,
  }) async {
    final (PartnerPlace store, List<Product> products) = await (
      PlacesService().byId(storeId),
      getProducts(categoryId: 'store:$storeId', languageCode: languageCode),
    ).wait;

    List<Address> addresses = const [];
    try {
      addresses = await AddressesService().getAddresses(
        languageCode: languageCode,
      );
    } catch (_) {}

    final GeoPoint? me = Address.customerPoint(addresses);
    return StorePage(
      store: store,
      products: products,
      distanceKm: me != null && store.hasPoint
          ? me.distanceKmTo(store.point)
          : null,
    );
  }
}

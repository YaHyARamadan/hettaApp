import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/domain/usecases/get_addresses_usecase.dart';
import 'package:hetta/features/catalog/domain/entities/store_page.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/features/places/domain/usecases/places_usecases.dart';
import 'package:hetta/shared/domain/entities/geo_point.dart';

/// Loads a restaurant's page: the place and its products together, plus the
/// distance from the customer's address. Without addresses the page still
/// opens, only without the distance.
class GetStorePageUseCase {
  const GetStorePageUseCase(this._getPlace, this._catalog, this._addresses);

  final GetPlaceUseCase _getPlace;
  final CatalogRepository _catalog;
  final GetAddressesUseCase _addresses;

  Future<Either<Failure, StorePage>> call(
    String storeId, {
    required String languageCode,
  }) async {
    final (place, products, addresses) = await (
      _getPlace(storeId),
      _catalog.getProducts(
        categoryId: 'store:$storeId',
        languageCode: languageCode,
      ),
      _addresses(languageCode: languageCode),
    ).wait;
    final GeoPoint? me = Address.customerPoint(
      addresses.getOrElse((_) => const []),
    );
    return place.flatMap(
      (PartnerPlace store) => products.map(
        (list) => StorePage(
          store: store,
          products: list,
          distanceKm: me != null && store.hasPoint
              ? me.distanceKmTo(store.point)
              : null,
        ),
      ),
    );
  }
}

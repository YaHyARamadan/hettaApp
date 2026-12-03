import 'package:fpdart/fpdart.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:hetta/features/places/places.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// A partner store and its products.
typedef StorePage = ({PartnerPlace store, List<Product> products});

final class StoreCubit extends LoadCubit<StorePage> {
  StoreCubit(this._getPlace, this._catalog, this.storeId, this.languageCode);

  final GetPlaceUseCase _getPlace;
  final CatalogRepository _catalog;
  final String storeId;
  final String languageCode;

  @override
  Future<Either<Failure, StorePage>> request() async {
    final results = await (
      _getPlace(storeId),
      _catalog.getProducts(
        categoryId: 'store:$storeId',
        languageCode: languageCode,
      ),
    ).wait;
    final (place, products) = results;
    return place.flatMap(
      (store) => products.map((list) => (store: store, products: list)),
    );
  }
}

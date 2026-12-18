import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/data/catalog_service.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';

/// ViewModel for a product page: the chosen size, add-ons and quantity, and
/// the price they add up to.
final class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit() : super(const ProductDetailsLoading());

  final CatalogService _service = CatalogService();

  Future<void> load({
    required String productId,
    required String languageCode,
  }) async {
    emit(const ProductDetailsLoading());
    try {
      final ProductDetails details = await _service.getProductDetails(
        productId: productId,
        languageCode: languageCode,
      );
      if (isClosed) return;
      emit(
        ProductDetailsLoaded(
          details: details,
          selectedSizeId: details.sizes.firstOrNull?.id,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      emit(ProductDetailsError(toFailure(error)));
    }
  }

  void selectSize(String sizeId) =>
      _update((state) => state.copyWith(selectedSizeId: sizeId));

  void toggleAddOn(String addOnId) => _update((state) {
    final Set<String> ids = {...state.selectedAddOnIds};
    if (!ids.remove(addOnId)) ids.add(addOnId);
    return state.copyWith(selectedAddOnIds: ids);
  });

  void setNote(String note) => _update((state) => state.copyWith(note: note));

  void increment() =>
      _update((state) => state.copyWith(quantity: state.quantity + 1));

  void decrement() => _update(
    (state) => state.quantity > 1
        ? state.copyWith(quantity: state.quantity - 1)
        : state,
  );

  void _update(
    ProductDetailsLoaded Function(ProductDetailsLoaded state) change,
  ) {
    if (state case final ProductDetailsLoaded loaded) emit(change(loaded));
  }
}

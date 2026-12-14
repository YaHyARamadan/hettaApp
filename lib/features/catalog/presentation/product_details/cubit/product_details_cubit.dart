import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/catalog/domain/usecases/catalog_usecases.dart';
import 'package:hetta/features/catalog/presentation/product_details/cubit/product_details_state.dart';

/// ViewModel for a product page: the chosen size, add-ons and quantity, and
/// the price they add up to.
final class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit(this._getDetails) : super(const ProductDetailsLoading());

  final GetProductDetailsUseCase _getDetails;

  Future<void> load({
    required String productId,
    required String languageCode,
  }) async {
    emit(const ProductDetailsLoading());
    final result = await _getDetails(
      productId: productId,
      languageCode: languageCode,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(ProductDetailsError(failure)),
      (details) => emit(
        ProductDetailsLoaded(
          details: details,
          selectedSizeId: details.sizes.firstOrNull?.id,
        ),
      ),
    );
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

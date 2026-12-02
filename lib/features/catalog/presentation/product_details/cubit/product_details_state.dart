import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/product_details.dart';
import 'package:hetta/features/catalog/domain/entities/product_option.dart';

sealed class ProductDetailsState extends Equatable {
  const ProductDetailsState();

  @override
  List<Object?> get props => [];
}

final class ProductDetailsLoading extends ProductDetailsState {
  const ProductDetailsLoading();
}

final class ProductDetailsError extends ProductDetailsState {
  const ProductDetailsError(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class ProductDetailsLoaded extends ProductDetailsState {
  const ProductDetailsLoaded({
    required this.details,
    required this.selectedSizeId,
    this.selectedAddOnIds = const {},
    this.quantity = 1,
  });

  final ProductDetails details;
  final String? selectedSizeId;
  final Set<String> selectedAddOnIds;
  final int quantity;

  ProductOption? get selectedSize =>
      details.sizes.where((s) => s.id == selectedSizeId).firstOrNull;

  List<ProductOption> get selectedAddOns => [
    for (final addOn in details.addOns)
      if (selectedAddOnIds.contains(addOn.id)) addOn,
  ];

  int get unitPriceInPiasters =>
      details.product.priceInPiasters +
      (selectedSize?.priceDeltaInPiasters ?? 0) +
      selectedAddOns.fold(0, (int sum, a) => sum + a.priceDeltaInPiasters);

  int get totalInPiasters => unitPriceInPiasters * quantity;

  ProductDetailsLoaded copyWith({
    String? selectedSizeId,
    Set<String>? selectedAddOnIds,
    int? quantity,
  }) => ProductDetailsLoaded(
    details: details,
    selectedSizeId: selectedSizeId ?? this.selectedSizeId,
    selectedAddOnIds: selectedAddOnIds ?? this.selectedAddOnIds,
    quantity: quantity ?? this.quantity,
  );

  @override
  List<Object?> get props => [
    details,
    selectedSizeId,
    selectedAddOnIds,
    quantity,
  ];
}

import 'package:equatable/equatable.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/features/catalog/domain/entities/product.dart';

enum FavoritesStatus { initial, loading, loaded, error }

final class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.products = const [],
    this.failure,
    this.toggleFailure,
  });

  final FavoritesStatus status;
  final List<Product> products;

  /// Why loading failed.
  final Failure? failure;

  /// Why the last heart tap couldn't be saved.
  final Failure? toggleFailure;

  bool isFavorite(String productId) =>
      products.any((product) => product.id == productId);

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<Product>? products,
    Failure? failure,
    Failure? toggleFailure,
  }) => FavoritesState(
    status: status ?? this.status,
    products: products ?? this.products,
    failure: failure,
    toggleFailure: toggleFailure,
  );

  @override
  List<Object?> get props => [status, products, failure, toggleFailure];
}

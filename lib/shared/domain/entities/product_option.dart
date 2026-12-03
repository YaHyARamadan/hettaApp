import 'package:equatable/equatable.dart';

/// A size or add-on a product can be ordered with, and what it adds to the
/// price.
final class ProductOption extends Equatable {
  const ProductOption({
    required this.id,
    required this.name,
    required this.priceDeltaInPiasters,
  });

  final String id;
  final String name;
  final int priceDeltaInPiasters;

  @override
  List<Object?> get props => [id, name, priceDeltaInPiasters];
}

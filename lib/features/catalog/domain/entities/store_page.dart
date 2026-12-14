import 'package:equatable/equatable.dart';
import 'package:hetta/features/places/domain/entities/partner_place.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// A restaurant's page: the place, what it sells in the app and how far it
/// is from the customer (null when either has no map point).
final class StorePage extends Equatable {
  const StorePage({
    required this.store,
    required this.products,
    this.distanceKm,
  });

  final PartnerPlace store;
  final List<Product> products;
  final double? distanceKm;

  @override
  List<Object?> get props => [store, products, distanceKm];
}

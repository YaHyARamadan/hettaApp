import 'package:equatable/equatable.dart';

/// The restaurant or shop a product comes from.
final class ProductStore extends Equatable {
  const ProductStore({required this.id, required this.name, this.logoUrl = ''});

  final String id;
  final String name;
  final String logoUrl;

  @override
  List<Object?> get props => [id, name, logoUrl];
}

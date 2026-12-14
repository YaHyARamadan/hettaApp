import 'package:equatable/equatable.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:hetta/shared/domain/entities/product.dart';

/// A category with Hetta's own products in it, for the categories tab.
final class CategoryShelf extends Equatable {
  const CategoryShelf({required this.category, this.products = const []});

  final Category category;
  final List<Product> products;

  @override
  List<Object?> get props => [category, products];
}

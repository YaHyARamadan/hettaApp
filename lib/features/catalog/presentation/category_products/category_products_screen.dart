import 'package:hetta/features/catalog/presentation/category_products/widgets/category_products_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/catalog/presentation/category_products/cubit/category_products_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// A category's products, with the "View cart" bar while the cart has items.
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    this.title,
  });

  final String categoryId;

  /// The category name, passed by the caller; deep links fall back to a
  /// generic title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoryProductsCubit>(
      create: (_) =>
          getIt<CategoryProductsCubit>(param1: categoryId, param2: lang)
            ..load(),
      child: CategoryProductsView(title: title, categoryId: categoryId),
    );
  }
}

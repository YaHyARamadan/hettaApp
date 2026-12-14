import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/cart/cart.dart';
import 'package:hetta/features/catalog/presentation/categories/cubit/categories_cubit.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_browser_view.dart';
import 'package:hetta/features/catalog/presentation/category_products/widgets/category_header.dart';
import 'package:material_ui/material_ui.dart';

/// A category opened from home or a link: the same tabs as the categories
/// page, opened on [categoryId], with the "View cart" bar while the cart
/// has items.
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    this.title,
  });

  final String categoryId;

  /// Kept for callers; the tabs show every category's name.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocProvider<CategoriesCubit>(
      create: (_) => getIt<CategoriesCubit>(param1: lang)..load(),
      child: CategoryBrowserView(
        header: CategoryHeader(
          title: AppLocalizations.of(context).categoriesTitle,
        ),
        headerPadding: const EdgeInsets.symmetric(horizontal: 4),
        initialCategoryId: categoryId,
        bottomBar: const ViewCartBar(),
      ),
    );
  }
}

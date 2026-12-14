import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_all_categories_tile.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_category_tile.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// The categories in one row under the search bar, with "See all" at the
/// end. No title: the pictures say what they are.
class HomeCategoriesRow extends StatelessWidget {
  const HomeCategoriesRow({super.key, required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: AppLocalizations.of(context).homeCategoriesLabel,
    child: SizedBox(
      height: HomeCategoryTile.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) => AppStaggerIn(
          index: index,
          child: index == categories.length
              ? const HomeAllCategoriesTile()
              : HomeCategoryTile(category: categories[index]),
        ),
      ),
    ),
  );
}

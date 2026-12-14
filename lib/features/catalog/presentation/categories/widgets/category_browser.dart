import 'package:hetta/core/widgets/app_tab_strip.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_tab_label.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_tab_page.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// Every category behind one strip of tabs: tap a tab or swipe the page to
/// move between them, without scrolling down a long page. Opens on
/// [initialCategoryId] when it is one of them, otherwise on the first.
class CategoryBrowser extends StatelessWidget {
  const CategoryBrowser({
    super.key,
    required this.categories,
    this.initialCategoryId,
  });

  final List<Category> categories;
  final String? initialCategoryId;

  @override
  Widget build(BuildContext context) {
    final int initial = categories.indexWhere(
      (category) => category.id == initialCategoryId,
    );
    return DefaultTabController(
      length: categories.length,
      initialIndex: initial < 0 ? 0 : initial,
      child: Column(
        children: [
          AppTabStrip(
            tabs: [
              for (final Category category in categories)
                CategoryTabLabel(category: category),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final Category category in categories)
                  CategoryTabPage(
                    key: PageStorageKey<String>('category-${category.id}'),
                    category: category,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_tab_strip.dart';
import 'package:hetta/features/catalog/domain/entities/category_shelf.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_shelf_row.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_tab_label.dart';
import 'package:material_ui/material_ui.dart';

/// The categories' products behind one strip of tabs: one category's row
/// at a time instead of a long page of rows, with "See all" for the whole
/// category.
class CategoryShelfTabs extends StatelessWidget {
  const CategoryShelfTabs({super.key, required this.shelves});

  final List<CategoryShelf> shelves;

  @override
  Widget build(BuildContext context) => shelves.isEmpty
      ? const SizedBox.shrink()
      : DefaultTabController(
          length: shelves.length,
          child: Builder(
            builder: (context) {
              final TabController tabs = DefaultTabController.of(context);
              return AnimatedBuilder(
                animation: tabs,
                builder: (context, _) {
                  final CategoryShelf shelf = shelves[tabs.index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTabStrip(
                        tabs: [
                          for (final CategoryShelf item in shelves)
                            CategoryTabLabel(category: item.category),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          16,
                          4,
                          8,
                          0,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                shelf.category.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.ink700,
                                minimumSize: const Size(48, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                textStyle: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () => context.pushNamed(
                                RouteNames.categoryProducts,
                                pathParameters: {
                                  'categoryId': shelf.category.id,
                                },
                                extra: shelf.category.name,
                              ),
                              child: Text(
                                AppLocalizations.of(context).homeSeeAll,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: CategoryShelfRow(
                          key: ValueKey<String>(shelf.category.id),
                          shelf: shelf,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
}

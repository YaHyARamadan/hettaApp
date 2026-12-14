import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_tab_strip.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_product_card.dart';
import 'package:hetta/shared/domain/entities/product.dart';
import 'package:material_ui/material_ui.dart';

/// The popular products and the ones on sale in one row, switched by a
/// strip of tabs instead of two sections one under the other.
class HomeProductTabs extends StatelessWidget {
  const HomeProductTabs({
    super.key,
    required this.popular,
    required this.discounted,
  });

  final List<Product> popular;
  final List<Product> discounted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(String, List<Product>, bool)> tabs = [
      if (popular.isNotEmpty) (l10n.homePopularNow, popular, true),
      if (discounted.isNotEmpty) (l10n.homeDiscountsTab, discounted, false),
    ];
    if (tabs.isEmpty) return const SizedBox.shrink();
    return DefaultTabController(
      length: tabs.length,
      child: Builder(
        builder: (context) {
          final TabController controller = DefaultTabController.of(context);
          return AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final (_, List<Product> products, bool fly) =
                  tabs[controller.index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppTabStrip(
                          tabs: [for (final (label, _, _) in tabs) Text(label)],
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.ink700,
                          textStyle: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => context.goNamed(RouteNames.categories),
                        child: Text(l10n.homeSeeAll),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  SizedBox(
                    height: 212,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final double cardWidth =
                            ((constraints.maxWidth - 36) / 3.5).clamp(
                              112.0,
                              158.0,
                            );
                        return ListView.separated(
                          key: ValueKey<int>(controller.index),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: products.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) => SizedBox(
                            width: cardWidth,
                            child: HomeProductCard(
                              product: products[index],
                              flyToPage: fly,
                            ),
                          ),
                        );
                      },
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
}

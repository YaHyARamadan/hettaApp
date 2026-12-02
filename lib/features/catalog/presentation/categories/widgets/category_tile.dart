import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// A category with its image, or an icon picked from its id when the
/// category has no image yet.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  static IconData _iconFor(String id) => switch (id) {
    'food' => Icons.fastfood_rounded,
    'groceries' => Icons.shopping_basket_rounded,
    'drinks' => Icons.local_drink_rounded,
    'essentials' => Icons.local_grocery_store_rounded,
    _ => Icons.category_rounded,
  };

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    onTap: onTap,
    borderRadius: 16,
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: category.imageUrl.isEmpty
              ? Icon(_iconFor(category.id), size: 40, color: AppColors.accent)
              : AppNetworkImage(source: category.imageUrl, fit: BoxFit.contain),
        ),
        const SizedBox(height: 4),
        Text(
          category.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
      ],
    ),
  );
}

import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/core/widgets/app_pressable.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// A category: its picture on a rounded tile, the name under it. With
/// no photo yet, an icon picked from its id stands in.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  static IconData _iconFor(String id) => switch (id) {
    'food' => AppIcons.restaurant,
    'groceries' => AppIcons.market,
    'drinks' => Icons.local_drink_rounded,
    'essentials' => AppIcons.bag,
    _ => AppIcons.categories,
  };

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: category.name,
    child: AppPressable(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ColoredBox(
                  color: AppColors.surfaceCream,
                  child: SizedBox.expand(
                    child: category.imageUrl.isEmpty
                        ? Icon(
                            _iconFor(category.id),
                            size: 28,
                            color: AppColors.onSurface,
                          )
                        : category.imageUrl.startsWith('assets/')
                        // A cutout sits whole with room around it; a photo
                        // fills the tile.
                        ? Padding(
                            padding: const EdgeInsets.all(8),
                            child: AppNetworkImage(
                              source: category.imageUrl,
                              fit: BoxFit.contain,
                            ),
                          )
                        : AppNetworkImage(source: category.imageUrl),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

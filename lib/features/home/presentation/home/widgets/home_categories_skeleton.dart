import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/home/presentation/home/widgets/home_category_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The categories row while it loads.
class HomeCategoriesSkeleton extends StatelessWidget {
  const HomeCategoriesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: HomeCategoryTile.height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, _) => const SkeletonBox(width: HomeCategoryTile.width),
    ),
  );
}

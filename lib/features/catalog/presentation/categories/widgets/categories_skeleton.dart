import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// The categories page while it loads: the tab strip, then product rows.
class CategoriesSkeleton extends StatelessWidget {
  const CategoriesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      spacing: 8,
      children: [
        const Row(
          spacing: 8,
          children: [
            SkeletonBox(width: 88, height: 36),
            SkeletonBox(width: 88, height: 36),
            SkeletonBox(width: 88, height: 36),
          ],
        ),
        const SizedBox(height: 8),
        for (int index = 0; index < 5; index++)
          const SkeletonBox(
            height: 92,
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
      ],
    ),
  );
}

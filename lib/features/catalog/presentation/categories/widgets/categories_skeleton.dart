import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesSkeleton extends StatelessWidget {
  const CategoriesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisSpacing: 8,
    mainAxisSpacing: 8,
    childAspectRatio: 0.94,
    children: [
      for (int index = 0; index < 6; index++)
        const SkeletonBox(borderRadius: BorderRadius.all(Radius.circular(16))),
    ],
  );
}

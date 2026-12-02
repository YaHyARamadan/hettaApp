import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholders shaped like the order page. A list that doesn't scroll, so
/// it clips on a short screen instead of overflowing.
class OrderDetailsSkeleton extends StatelessWidget {
  const OrderDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    children: const [
      SkeletonBox(
        height: 160,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      SizedBox(height: 12),
      SkeletonBox(
        height: 72,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      SizedBox(height: 12),
      SkeletonBox(
        height: 72,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      SizedBox(height: 12),
      SkeletonBox(
        height: 240,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
    ],
  );
}

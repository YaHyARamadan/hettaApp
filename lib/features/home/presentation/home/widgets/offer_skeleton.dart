import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class OfferSkeleton extends StatelessWidget {
  const OfferSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
    child: SkeletonBox(height: 150),
  );
}

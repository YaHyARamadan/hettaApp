import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class OfferSkeleton extends StatelessWidget {
  const OfferSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(18, 14, 18, 12),
    child: SkeletonBox(
      height: 164,
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  );
}

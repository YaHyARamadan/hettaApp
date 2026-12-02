import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const SkeletonBox(
    height: 96,
    borderRadius: BorderRadius.all(Radius.circular(24)),
  );
}

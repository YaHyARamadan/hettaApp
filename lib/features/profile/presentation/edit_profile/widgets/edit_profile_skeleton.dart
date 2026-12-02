import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileSkeleton extends StatelessWidget {
  const EditProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        SkeletonBox(
          width: 120,
          height: 120,
          borderRadius: BorderRadius.all(Radius.circular(60)),
        ),
        SizedBox(height: 16),
        SkeletonBox(
          height: 256,
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ],
    ),
  );
}

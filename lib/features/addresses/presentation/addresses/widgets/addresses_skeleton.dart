import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:material_ui/material_ui.dart';

class AddressesSkeleton extends StatelessWidget {
  const AddressesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int index = 0; index < 3; index++)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonBox(
            height: 88,
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
        ),
    ],
  );
}

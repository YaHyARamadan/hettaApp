import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/shared/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

/// A category in the tab strip: its small picture and name.
class CategoryTabLabel extends StatelessWidget {
  const CategoryTabLabel({super.key, required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (category.imageUrl.isNotEmpty) ...[
        AppNetworkImage(
          source: category.imageUrl,
          width: 22,
          height: 22,
          fit: BoxFit.contain,
          borderRadius: BorderRadius.circular(6),
        ),
        const SizedBox(width: 6),
      ],
      Text(category.name),
    ],
  );
}

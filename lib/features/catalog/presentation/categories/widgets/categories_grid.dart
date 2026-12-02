import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:hetta/features/catalog/presentation/categories/widgets/category_tile.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesGrid extends StatelessWidget {
  const CategoriesGrid({
    super.key,
    required this.categories,
    required this.onOpen,
  });

  final List<Category> categories;
  final ValueChanged<Category> onOpen;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: categories.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.94,
    ),
    itemBuilder: (BuildContext context, int index) => CategoryTile(
      category: categories[index],
      onTap: () => onOpen(categories[index]),
    ),
  );
}

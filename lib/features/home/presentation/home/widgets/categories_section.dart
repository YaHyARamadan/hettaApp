import 'package:hetta/features/home/presentation/home/widgets/category_card.dart';
import 'package:hetta/features/catalog/domain/entities/category.dart';
import 'package:material_ui/material_ui.dart';

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key, required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double cardWidth = ((constraints.maxWidth - 36) / 4).clamp(
        64.0,
        104.0,
      );
      return SizedBox(
        height: 112,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (BuildContext context, int index) => SizedBox(
            width: cardWidth,
            child: CategoryCard(category: categories[index]),
          ),
        ),
      );
    },
  );
}

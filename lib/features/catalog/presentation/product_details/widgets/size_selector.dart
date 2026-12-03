import 'package:hetta/features/catalog/presentation/product_details/widgets/size_option.dart';
import 'package:hetta/features/catalog/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

/// One choice per size; the selected one is filled yellow.
class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ProductOption> sizes;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (int index = 0; index < sizes.length; index++) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: SizeOption(
            option: sizes[index],
            selected: sizes[index].id == selectedId,
            onTap: () => onSelected(sizes[index].id),
          ),
        ),
      ],
    ],
  );
}

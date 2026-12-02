import 'package:hetta/features/catalog/domain/entities/product_option.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/add_on_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The add-ons as a row of tiles that each toggle on tap.
class AddOnSelector extends StatelessWidget {
  const AddOnSelector({
    super.key,
    required this.addOns,
    required this.selectedIds,
    required this.onToggle,
  });

  final List<ProductOption> addOns;
  final Set<String> selectedIds;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (int index = 0; index < addOns.length; index++) ...[
        if (index > 0) const SizedBox(width: 8),
        Expanded(
          child: AddOnTile(
            addOn: addOns[index],
            selected: selectedIds.contains(addOns[index].id),
            onTap: () => onToggle(addOns[index].id),
          ),
        ),
      ],
    ],
  );
}

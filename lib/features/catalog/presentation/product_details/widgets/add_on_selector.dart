import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/features/catalog/presentation/product_details/widgets/add_on_tile.dart';
import 'package:hetta/shared/domain/entities/product_option.dart';
import 'package:material_ui/material_ui.dart';

/// The add-ons as one card of rows that each toggle on tap, so any number
/// of them fits.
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
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadii.cardAll,
      side: BorderSide(color: AppColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (int index = 0; index < addOns.length; index++) ...[
          if (index > 0)
            Divider(
              height: 1,
              indent: 12,
              endIndent: 12,
              color: AppColors.line,
            ),
          AddOnTile(
            addOn: addOns[index],
            selected: selectedIds.contains(addOns[index].id),
            onTap: () => onToggle(addOns[index].id),
          ),
        ],
      ],
    ),
  );
}

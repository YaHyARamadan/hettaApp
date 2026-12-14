import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_radio_indicator.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_type_icon.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet listing the user's addresses, ending with a row that
/// opens the map ("Add a new address on the map" by default). [title] and
/// [addLabel] default to the checkout's delivery wording.
class AddressPickerSheet extends StatelessWidget {
  const AddressPickerSheet({
    super.key,
    required this.addresses,
    required this.selectedId,
    required this.onSelected,
    required this.onAdd,
    this.title,
    this.addLabel,
  });

  final List<Address> addresses;
  final String? selectedId;
  final ValueChanged<Address> onSelected;
  final VoidCallback onAdd;
  final String? title;
  final String? addLabel;

  static Future<void> show(
    BuildContext context, {
    required List<Address> addresses,
    required String? selectedId,
    required ValueChanged<Address> onSelected,
    required VoidCallback onAdd,
    String? title,
    String? addLabel,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceCream,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => AddressPickerSheet(
      addresses: addresses,
      selectedId: selectedId,
      onSelected: onSelected,
      onAdd: onAdd,
      title: title,
      addLabel: addLabel,
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title ?? AppLocalizations.of(context).checkoutDeliveryAddress,
              style: AppTextStyles.title.copyWith(color: AppColors.onSurface),
            ),
          ),
          for (final Address address in addresses)
            ListTile(
              onTap: () {
                onSelected(address);
                Navigator.of(context).pop();
              },
              leading: AddressTypeIcon(type: address.type),
              title: Text(address.label),
              subtitle: Text('${address.street}, ${address.city}'),
              trailing: AppRadioIndicator(selected: address.id == selectedId),
            ),
          ListTile(
            onTap: () {
              Navigator.of(context).pop();
              onAdd();
            },
            leading: Icon(AppIcons.addLocation, color: AppColors.onSurface),
            title: Text(
              addLabel ?? AppLocalizations.of(context).checkoutAddAddress,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

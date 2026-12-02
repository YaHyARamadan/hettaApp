import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_radio_indicator.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_type_icon.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet listing the user's addresses to deliver to.
class AddressPickerSheet extends StatelessWidget {
  const AddressPickerSheet({
    super.key,
    required this.addresses,
    required this.selectedId,
    required this.onSelected,
  });

  final List<Address> addresses;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  static Future<void> show(
    BuildContext context, {
    required List<Address> addresses,
    required String? selectedId,
    required ValueChanged<String> onSelected,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceCream,
    showDragHandle: true,
    builder: (_) => AddressPickerSheet(
      addresses: addresses,
      selectedId: selectedId,
      onSelected: onSelected,
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            AppLocalizations.of(context).checkoutDeliveryAddress,
            style: AppTextStyles.title.copyWith(color: AppColors.onSurface),
          ),
        ),
        for (final Address address in addresses)
          ListTile(
            onTap: () {
              onSelected(address.id);
              Navigator.of(context).pop();
            },
            leading: AddressTypeIcon(type: address.type),
            title: Text(address.label),
            subtitle: Text('${address.street}, ${address.city}'),
            trailing: AppRadioIndicator(selected: address.id == selectedId),
          ),
        const SizedBox(height: 8),
      ],
    ),
  );
}

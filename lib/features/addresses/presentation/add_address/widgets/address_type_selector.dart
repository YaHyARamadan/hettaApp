import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:material_ui/material_ui.dart';

/// Home, Work or Other.
class AddressTypeSelector extends StatelessWidget {
  const AddressTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AddressType selected;
  final ValueChanged<AddressType> onChanged;

  static String labelOf(AppLocalizations l10n, AddressType type) =>
      switch (type) {
        AddressType.home => l10n.addressTypeHome,
        AddressType.work => l10n.addressTypeWork,
        AddressType.other => l10n.addressTypeOther,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final AddressType type in AddressType.values) ...[
          AppFilterPill(
            label: labelOf(l10n, type),
            selected: type == selected,
            onTap: () => onChanged(type),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }
}

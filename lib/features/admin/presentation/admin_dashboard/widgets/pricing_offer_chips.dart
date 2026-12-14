import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Quick delivery offers and surcharges: -20% ... +10%.
class PricingOfferChips extends StatelessWidget {
  const PricingOfferChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int> onSelected;

  static const List<int> _choices = [-30, -20, -10, 0, 5, 10];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final int value in _choices)
          ChoiceChip(
            label: Text(
              value == 0
                  ? l10n.adminPricingNoOffer
                  : value > 0
                  ? '+$value%'
                  : '$value%',
            ),
            selected: selected == value,
            onSelected: (_) => onSelected(value),
          ),
      ],
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

/// How many, then "Add · EGP 240", pinned at the bottom.
class AddToCartBar extends StatelessWidget {
  const AddToCartBar({
    super.key,
    required this.totalInPiasters,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onPressed,
  });

  final int totalInPiasters;
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final String lang = Localizations.localeOf(context).languageCode;
    return AppBottomActionBar(
      child: Row(
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.cardAll,
              border: Border.all(color: AppColors.line),
            ),
            child: AppQuantityStepper(
              quantity: quantity,
              onIncrement: onIncrement,
              onDecrement: onDecrement,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              label:
                  '${AppLocalizations.of(context).productAddToCart} · '
                  '${Formatters.formatPiasters(totalInPiasters, lang)}',
              onPressed: onPressed,
            ),
          ),
        ],
      ),
    );
  }
}

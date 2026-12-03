import 'package:hetta/core/widgets/app_step_button.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// − quantity + controls, used on the product page and in the cart.
class AppQuantityStepper extends StatelessWidget {
  const AppQuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.filled = false,
  });

  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback? onDecrement;

  /// Yellow buttons (product page) instead of plain ones (cart).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppStepButton(
          icon: Icons.remove_rounded,
          tooltip: l10n.commonDecrease,
          filled: filled,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(
              color: AppColors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        AppStepButton(
          icon: AppIcons.add,
          tooltip: l10n.commonIncrease,
          filled: filled,
          onPressed: onIncrement,
        ),
      ],
    );
  }
}

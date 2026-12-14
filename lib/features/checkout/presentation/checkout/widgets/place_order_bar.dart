import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

class PlaceOrderBar extends StatelessWidget {
  const PlaceOrderBar({
    super.key,
    required this.isLoading,
    required this.onPressed,
    this.hint,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  /// Why the order cannot be placed yet, shown above the button.
  final String? hint;

  @override
  Widget build(BuildContext context) => AppBottomActionBar(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hint case final String text) ...[
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
        ],
        AppButton(
          label: AppLocalizations.of(context).checkoutPlaceOrder,
          trailingIcon: AppIcons.lock,
          isLoading: isLoading,
          onPressed: onPressed,
        ),
      ],
    ),
  );
}

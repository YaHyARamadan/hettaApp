import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/promo_code_sheet.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:material_ui/material_ui.dart';

/// "Have a promo code?" — opens a sheet to enter one, and shows the result.
class PromoCodeTile extends StatelessWidget {
  const PromoCodeTile({
    super.key,
    required this.status,
    required this.appliedCode,
    required this.onApply,
  });

  final PromoStatus status;
  final String? appliedCode;
  final ValueChanged<String> onApply;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String label = switch (status) {
      PromoStatus.applied => l10n.cartPromoApplied(appliedCode ?? ''),
      PromoStatus.invalid => l10n.cartPromoInvalid,
      _ => l10n.cartPromoHint,
    };
    return AppSurfaceCard(
      onTap: () => PromoCodeSheet.show(context, onApply: onApply),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Icon(
            status == PromoStatus.applied ? AppIcons.check : AppIcons.promo,
            size: 20,
            color: status == PromoStatus.invalid
                ? AppColors.error
                : AppColors.onSurface,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: status == PromoStatus.invalid
                    ? AppColors.error
                    : AppColors.onSurface,
              ),
            ),
          ),
          if (status == PromoStatus.checking)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(AppIcons.chevronForward, size: 20, color: AppColors.ink500),
        ],
      ),
    );
  }
}

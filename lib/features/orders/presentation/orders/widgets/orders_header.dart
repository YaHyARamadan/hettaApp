import 'package:hetta/features/cart/cart.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/orders/presentation/orders/widgets/clear_history_button.dart';
import 'package:material_ui/material_ui.dart';

/// Logo and cart on top, then the tab title and subtitle.
class OrdersHeader extends StatelessWidget {
  const OrdersHeader({super.key, this.onClear});

  /// Shown as a trash button when there is history to clear.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const HettaLogo(width: 62, height: 48, excludeFromSemantics: true),
            const Spacer(),
            if (onClear != null) ClearHistoryButton(onConfirmed: onClear!),
            const CartIconButton(),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l10n.ordersTitle,
          style: AppTextStyles.display.copyWith(color: AppColors.onSurface),
        ),
        Text(
          l10n.ordersSubtitle,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

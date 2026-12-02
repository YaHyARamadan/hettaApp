import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:material_ui/material_ui.dart';

/// Logo and cart on top, then the tab title and subtitle.
class OrdersHeader extends StatelessWidget {
  const OrdersHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            HettaLogo(width: 62, height: 48, excludeFromSemantics: true),
            Spacer(),
            CartIconButton(),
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

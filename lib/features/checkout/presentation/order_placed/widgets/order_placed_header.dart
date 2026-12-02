import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A green check that scales in, then "Order placed!" and the order number.
class OrderPlacedHeader extends StatelessWidget {
  const OrderPlacedHeader({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
          builder: (_, double scale, Widget? child) =>
              Transform.scale(scale: scale, child: child),
          child: const Icon(
            AppIcons.successCheck,
            size: 96,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.orderPlacedTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.headline.copyWith(color: AppColors.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.orderPlacedSubtitle(orderId),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: AppColors.onSurface.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

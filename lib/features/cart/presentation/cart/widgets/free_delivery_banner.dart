import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// How far the cart is from free delivery, as one line and a thin bar;
/// nothing for members or when there is no such offer.
class FreeDeliveryBanner extends StatelessWidget {
  const FreeDeliveryBanner({
    super.key,
    required this.subtotalInPiasters,
    required this.freeFromInPiasters,
    required this.isMember,
  });

  final int subtotalInPiasters;
  final int freeFromInPiasters;
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    if (freeFromInPiasters <= 0 || isMember) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final int left = freeFromInPiasters - subtotalInPiasters;
    final bool reached = left <= 0;
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                reached ? AppIcons.successCheck : AppIcons.delivery,
                size: 20,
                color: reached ? AppColors.success : AppColors.onSurface,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reached
                      ? l10n.cartFreeDeliveryReached
                      : l10n.cartFreeDeliveryLeft(
                          Formatters.formatPiasters(left, lang),
                        ),
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (subtotalInPiasters / freeFromInPiasters).clamp(0, 1),
              minHeight: 4,
              color: reached ? AppColors.success : AppColors.primary,
              backgroundColor: AppColors.line,
            ),
          ),
        ],
      ),
    );
  }
}

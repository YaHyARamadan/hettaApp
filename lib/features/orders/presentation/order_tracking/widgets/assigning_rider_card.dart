import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Shown until the shop assigns a rider to the order.
class AssigningRiderCard extends StatelessWidget {
  const AssigningRiderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      child: Row(
        children: [
          const AppIconCircle(icon: AppIcons.delivery, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.trackingAssigningRider,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

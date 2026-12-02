import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// "Estimated delivery time — 25 min".
class EtaCard extends StatelessWidget {
  const EtaCard({super.key, required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      child: Column(
        children: [
          Text(
            l10n.trackingEtaLabel,
            style: AppTextStyles.body.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(AppIcons.timer, size: 28, color: AppColors.onSurface),
              const SizedBox(width: 8),
              Text(
                l10n.trackingEtaMinutes(minutes),
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

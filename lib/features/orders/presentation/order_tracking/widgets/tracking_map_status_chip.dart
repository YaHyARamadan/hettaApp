import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_radii.dart';
import 'package:hetta/core/theme/app_shadows.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/directions/domain/entities/road_route.dart';
import 'package:material_ui/material_ui.dart';

/// "Live · 2.4 km · 9 min" floating on the map, with a green live dot.
class TrackingMapStatusChip extends StatelessWidget {
  const TrackingMapStatusChip({super.key, required this.live, this.route});

  final bool live;
  final RoadRoute? route;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.pill,
        boxShadow: AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: live ? AppColors.success : AppColors.ink300,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              [
                if (live) l10n.trackingMapLive else l10n.trackingMapWaiting,
                if (route case final RoadRoute r when r.followsRoads)
                  l10n.trackRouteSummary(
                    (r.distanceMeters / 1000).toStringAsFixed(1),
                    r.minutes,
                  ),
              ].join(' · '),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.ink900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/places/places.dart';
import 'package:material_ui/material_ui.dart';

/// Address, hours, open or closed, and buttons to call or get directions.
class StoreInfoCard extends StatelessWidget {
  const StoreInfoCard({super.key, required this.store});

  final PartnerPlace store;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ar = Localizations.localeOf(context).languageCode == 'ar';
    final String description = ar ? store.descriptionAr : store.descriptionEn;
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description.isNotEmpty) ...[
            Text(description, style: AppTextStyles.body),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              const Icon(AppIcons.location, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(store.address)),
            ],
          ),
          if (store.opensAt.isNotEmpty && store.closesAt.isNotEmpty)
            Row(
              children: [
                const Icon(AppIcons.timer, size: 18),
                const SizedBox(width: 6),
                Text(l10n.storeHours(store.opensAt, store.closesAt)),
              ],
            ),
          const SizedBox(height: 6),
          Text(
            store.acceptsOrders ? l10n.storeOpen : l10n.storeClosed,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w800,
              color: store.acceptsOrders ? AppColors.success : AppColors.error,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (store.phone.isNotEmpty)
                IconButton(
                  tooltip: l10n.adminCallMember,
                  onPressed: () => ExternalLinks.call(store.phone),
                  icon: const Icon(AppIcons.call),
                ),
              IconButton(
                tooltip: l10n.riderDirections,
                onPressed: () => ExternalLinks.directions(
                  latitude: store.point.latitude,
                  longitude: store.point.longitude,
                ),
                icon: const Icon(Icons.directions_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/requests/presentation/new_request/widgets/request_route_row.dart';
import 'package:material_ui/material_ui.dart';

/// The trip: where it is bought or picked up, then where it
/// goes. Each line opens its own picker.
class RequestRouteCard extends StatelessWidget {
  const RequestRouteCard({
    super.key,
    required this.from,
    required this.to,
    required this.onPickFrom,
    required this.onPickTo,
  });

  final String? from;
  final String? to;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            RequestRouteRow(
              icon: AppIcons.pickupPin,
              caption: l10n.requestFrom,
              value: from,
              placeholder: l10n.requestFromPlaceholder,
              onTap: onPickFrom,
            ),
            Divider(height: 1, color: AppColors.line),
            RequestRouteRow(
              icon: AppIcons.location,
              caption: l10n.requestTo,
              value: to,
              placeholder: l10n.requestToPlaceholder,
              onTap: onPickTo,
            ),
          ],
        ),
      ),
    );
  }
}

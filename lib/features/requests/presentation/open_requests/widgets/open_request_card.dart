import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:hetta/features/requests/presentation/open_requests/cubit/open_requests_cubit.dart';
import 'package:hetta/features/requests/presentation/open_requests/widgets/make_offer_sheet.dart';
import 'package:material_ui/material_ui.dart';

class OpenRequestCard extends StatelessWidget {
  const OpenRequestCard({super.key, required this.request});

  final CustomRequest request;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              request.description,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('${l10n.requestFrom}: ${request.pickupLabel}'),
            if (request.dropLabel.isNotEmpty)
              Text('${l10n.requestTo}: ${request.dropLabel}'),
            if (request.myOfferInPiasters case final int mine)
              Text(
                l10n.requestMyOffer(Formatters.formatPiasters(mine, lang)),
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => ExternalLinks.directions(
                      latitude: request.pickup.latitude,
                      longitude: request.pickup.longitude,
                    ),
                    icon: const Icon(AppIcons.location),
                    label: Text(l10n.riderDirections),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => MakeOfferSheet.show(
                      context,
                      cubit: context.read<OpenRequestsCubit>(),
                      requestId: request.id,
                    ),
                    child: Text(
                      request.myOfferInPiasters == null
                          ? l10n.requestMakeOffer
                          : l10n.requestChangeOffer,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

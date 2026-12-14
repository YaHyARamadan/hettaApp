import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/requests/domain/entities/custom_request.dart';
import 'package:material_ui/material_ui.dart';

/// One rider's price: who, the parts of the total (the rider's raise
/// marked), their note, and accept. Accepting approves the raise.
class RequestOfferCard extends StatelessWidget {
  const RequestOfferCard({
    super.key,
    required this.offer,
    required this.onAccept,
  });

  final RequestOffer offer;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    final TextStyle muted = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.ink900,
                  child: const Icon(AppIcons.delivery, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    offer.riderName.isEmpty ? '—' : offer.riderName,
                    style: AppTextStyles.title,
                  ),
                ),
                Text(
                  money(offer.totalInPiasters),
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.requestItemsPrice}: ${money(offer.itemsInPiasters)} · '
              '${l10n.requestCompanyDelivery}: ${money(offer.deliveryInPiasters)}',
              style: muted,
            ),
            if (offer.extraInPiasters > 0)
              Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.requestRaiseNotice(money(offer.extraInPiasters)),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink900,
                  ),
                ),
              ),
            if (offer.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('“${offer.note}”', style: AppTextStyles.body),
            ],
            const SizedBox(height: 10),
            AppButton(
              label: l10n.requestAcceptOffer,
              trailingIcon: AppIcons.check,
              onPressed: onAccept,
            ),
          ],
        ),
      ),
    );
  }
}

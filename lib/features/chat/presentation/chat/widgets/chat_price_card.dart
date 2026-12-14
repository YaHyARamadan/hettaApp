import 'package:hetta/shared/presentation/price_reason_text.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_answer_row.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_card_frame.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's new price: the old total crossed out, the new one, the
/// reason and the customer's answer (or the buttons to give it).
class ChatPriceCard extends StatelessWidget {
  const ChatPriceCard({
    super.key,
    required this.price,
    required this.sentAt,
    this.onAnswer,
  });

  final PriceChange price;
  final DateTime sentAt;

  /// Set for the customer while the price waits for them.
  final ValueChanged<bool>? onAnswer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final (String status, Color color) = switch (price.status) {
      PriceChangeStatus.pending => (l10n.chatPriceWaiting, AppColors.accent),
      PriceChangeStatus.accepted => (l10n.chatPriceAccepted, AppColors.success),
      PriceChangeStatus.declined => (l10n.chatPriceDeclined, AppColors.error),
    };
    final ValueChanged<bool>? answer = onAnswer;
    return ChatCardFrame(
      icon: AppIcons.trending,
      title: l10n.chatPriceTitle,
      sentAt: sentAt,
      actions: price.isPending && answer != null
          ? ChatAnswerRow(
              yes: l10n.trackingExtraFeeAccept,
              no: l10n.trackingExtraFeeDecline,
              onAnswer: answer,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(
                Formatters.formatPiasters(price.oldTotalInPiasters, lang),
                style: AppTextStyles.body.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: AppColors.ink500,
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_back_rounded
                    : AppIcons.arrowForward,
                size: 18,
              ),
              Text(
                Formatters.formatPiasters(price.newTotalInPiasters, lang),
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (price.reason.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              priceReasonText(AppLocalizations.of(context), price.reason),
              style: AppTextStyles.body,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            status,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

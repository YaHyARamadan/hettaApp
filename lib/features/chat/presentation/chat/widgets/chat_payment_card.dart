import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_answer_row.dart';
import 'package:hetta/features/chat/presentation/chat/widgets/chat_card_frame.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// Money the rider recorded: method, amount, reference and whether the
/// customer confirmed it. The customer can confirm or say "not me".
class ChatPaymentCard extends StatelessWidget {
  const ChatPaymentCard({
    super.key,
    required this.payment,
    required this.sentAt,
    this.onAnswer,
  });

  final PaymentRecord payment;
  final DateTime sentAt;

  /// Set for the customer while they can still answer.
  final ValueChanged<bool>? onAnswer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final Color statusColor = switch (payment.status) {
      PaymentRecordStatus.pending => AppColors.accent,
      PaymentRecordStatus.confirmed => AppColors.success,
      PaymentRecordStatus.disputed => AppColors.error,
    };
    final ValueChanged<bool>? answer = onAnswer;
    return ChatCardFrame(
      icon: PaymentMethodText.icon(payment.method),
      title: l10n.chatPaymentTitle,
      sentAt: sentAt,
      accent: payment.status == PaymentRecordStatus.disputed
          ? AppColors.error.withValues(alpha: 0.25)
          : AppColors.success.withValues(alpha: 0.25),
      actions: payment.status != PaymentRecordStatus.disputed && answer != null
          ? ChatAnswerRow(
              yes: l10n.chatPaymentMine,
              no: l10n.chatPaymentNotMe,
              onAnswer: answer,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  PaymentMethodText.name(l10n, payment.method),
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                Formatters.formatPiasters(payment.amountInPiasters, lang),
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (payment.reference.isNotEmpty) ...[
            const SizedBox(height: 4),
            SelectableText(
              l10n.chatPaymentRef(payment.reference),
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            PaymentMethodText.status(l10n, payment.status),
            style: AppTextStyles.caption.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_image_viewer.dart';
import 'package:hetta/core/widgets/app_network_image.dart';
import 'package:hetta/features/admin/domain/entities/order_chat_line.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/domain/entities/price_change.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the order's chat for the admin: who wrote it and when, then
/// the text, the step, the price question, the payment or the photo.
class OrderChatLineTile extends StatelessWidget {
  const OrderChatLineTile({super.key, required this.line});

  final OrderChatLine line;

  String _who(AppLocalizations l10n) => switch (line.side) {
    ChatSide.customer => l10n.adminOrderCustomer,
    ChatSide.rider => l10n.adminOrderRider,
    ChatSide.staff => l10n.adminOrderStaff,
  };

  String _price(AppLocalizations l10n, PriceChange price, String lang) => [
    l10n.adminOrderPriceLine(
      Formatters.formatPiasters(price.oldTotalInPiasters, lang),
      Formatters.formatPiasters(price.newTotalInPiasters, lang),
    ),
    switch (price.status) {
      PriceChangeStatus.pending => l10n.chatPriceWaiting,
      PriceChangeStatus.accepted => l10n.chatPriceAccepted,
      PriceChangeStatus.declined => l10n.chatPriceDeclined,
    },
    if (price.reason.isNotEmpty) price.reason,
  ].join(' · ');

  String _payment(AppLocalizations l10n, PaymentRecord pay, String lang) => [
    PaymentMethodText.name(l10n, pay.method),
    Formatters.formatPiasters(pay.amountInPiasters, lang),
    PaymentMethodText.status(l10n, pay.status),
    if (pay.reference.isNotEmpty) l10n.chatPaymentRef(pay.reference),
  ].join(' · ');

  Widget _content(BuildContext context, AppLocalizations l10n, String lang) {
    if (line.photoUrl case final String photo) {
      return GestureDetector(
        onTap: () => AppImageViewer.show(context, images: [photo]),
        child: AppNetworkImage(
          source: photo,
          width: 120,
          height: 90,
          borderRadius: BorderRadius.circular(10),
        ),
      );
    }
    final (IconData? icon, String text) = switch (line) {
      OrderChatLine(:final step?) => (step.icon, step.done(l10n)),
      OrderChatLine(:final price?) => (
        AppIcons.edit,
        _price(l10n, price, lang),
      ),
      OrderChatLine(:final payment?) => (
        PaymentMethodText.icon(payment.method),
        _payment(l10n, payment, lang),
      ),
      _ => (null, line.body),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
        ],
        Expanded(child: Text(text, style: AppTextStyles.body)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final bool rider = line.side == ChatSide.rider;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              _who(l10n),
              if (line.senderName.isNotEmpty) line.senderName,
              Formatters.formatDateTime(line.sentAt),
            ].join(' · '),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: rider
                  ? AppColors.readableOn(AppColors.surface, AppColors.accent)
                  : AppColors.ink500,
            ),
          ),
          const SizedBox(height: 2),
          _content(context, l10n, lang),
        ],
      ),
    );
  }
}

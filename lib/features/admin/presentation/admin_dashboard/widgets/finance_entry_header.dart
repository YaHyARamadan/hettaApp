import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// The money record's first line: method icon, rider and kind, order and
/// time, and the amount.
class FinanceEntryHeader extends StatelessWidget {
  const FinanceEntryHeader({
    super.key,
    required this.entry,
    required this.kind,
  });

  final FinanceEntry entry;
  final String kind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String? orderId = entry.orderId;
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.adminSurface,
          foregroundColor: AppColors.adminInk,
          child: Icon(PaymentMethodText.icon(entry.method), size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.riderName} · $kind',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.adminInk,
                ),
              ),
              Text(
                [
                  if (orderId != null)
                    l10n.adminFinanceOrderLine(orderId, entry.customerName),
                  Formatters.formatDateTime(entry.createdAt),
                ].join(' · '),
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
        Text(
          Formatters.formatPiasters(entry.amountInPiasters, lang),
          style: AppTextStyles.title.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.adminInk,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

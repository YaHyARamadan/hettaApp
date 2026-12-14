import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/shared/domain/entities/payment_record.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:material_ui/material_ui.dart';

/// Chips that ask the admin to look closer: the payment reference, an
/// unconfirmed status, or an amount that differs from the order.
class FinanceEntryFlags extends StatelessWidget {
  const FinanceEntryFlags({super.key, required this.entry});

  final FinanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final int? orderTotal = entry.orderTotalInPiasters;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        if (entry.reference.isNotEmpty)
          Chip(
            visualDensity: VisualDensity.compact,
            label: Text(l10n.chatPaymentRef(entry.reference)),
          ),
        if (entry.status != PaymentRecordStatus.confirmed)
          Chip(
            visualDensity: VisualDensity.compact,
            backgroundColor: AppColors.error.withValues(alpha: 0.1),
            label: Text(PaymentMethodText.status(l10n, entry.status)),
          ),
        if (entry.amountDiffers && orderTotal != null)
          Chip(
            visualDensity: VisualDensity.compact,
            backgroundColor: AppColors.error.withValues(alpha: 0.1),
            label: Text(
              l10n.adminFinanceMismatch(
                Formatters.formatPiasters(orderTotal, lang),
              ),
            ),
          ),
      ],
    );
  }
}

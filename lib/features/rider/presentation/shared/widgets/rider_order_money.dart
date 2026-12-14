import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/payment_method_text.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_money_box.dart';
import 'package:material_ui/material_ui.dart';

/// The money of an order for the rider: what to collect and how, and what
/// they earn after the app fee.
class RiderOrderMoney extends StatelessWidget {
  const RiderOrderMoney({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int v) => Formatters.formatPiasters(v, lang);
    final TextStyle figure = AppTextStyles.title.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        Expanded(
          child: RiderMoneyBox(
            label: l10n.riderToCollect,
            value: money(order.totalInPiasters),
            note: PaymentMethodText.name(l10n, order.paymentMethod),
            style: figure,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RiderMoneyBox(
            label: l10n.riderYouEarn,
            value: money(order.riderNetInPiasters),
            note: l10n.riderAfterAppFee,
            style: figure,
            highlight: true,
          ),
        ),
      ],
    );
  }
}

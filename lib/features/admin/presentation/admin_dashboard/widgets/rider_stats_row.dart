import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:material_ui/material_ui.dart';

/// One rider in the period: orders and km, what they earned and what the
/// company kept from their deliveries.
class RiderStatsRow extends StatelessWidget {
  const RiderStatsRow({super.key, required this.row});

  final RiderDeliveryStats row;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final String name = row.riderName.isEmpty ? '—' : row.riderName;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.primarySoft,
        foregroundColor: AppColors.ink900,
        child: Text(name.characters.first),
      ),
      title: Text(name, style: AppTextStyles.body),
      subtitle: Text(
        '${l10n.adminStatsOrdersCount(row.orders)} · '
        '${l10n.checkoutDistance(row.km.toStringAsFixed(1))}',
        style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            Formatters.formatPiasters(row.riderEarningsInPiasters, lang),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            l10n.adminStatsKept(
              Formatters.formatPiasters(row.companyMarginInPiasters, lang),
            ),
            style: AppTextStyles.caption.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

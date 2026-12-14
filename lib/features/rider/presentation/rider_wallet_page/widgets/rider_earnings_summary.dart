import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_change_badge.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_summary_metric.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard's headline: what the rider earned in the period, how it
/// compares with the period before, orders, the average order and the
/// best day, then everything since their first order.
class RiderEarningsSummary extends StatelessWidget {
  const RiderEarningsSummary({super.key, required this.stats});

  final RiderWalletStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    String money(int piasters) => Formatters.formatPiasters(piasters, lang);
    final Color soft = AppColors.onSecondary.withValues(alpha: 0.7);
    final bool still = MediaQuery.of(context).disableAnimations;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.riderInk,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.walletPeriodEarnings,
            style: AppTextStyles.caption.copyWith(color: soft),
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: stats.earningsInPiasters.toDouble()),
            duration: Duration(milliseconds: still ? 0 : 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => Text(
              money(value.round()),
              style: AppTextStyles.display.copyWith(
                color: AppColors.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 8),
          RiderChangeBadge(stats: stats),
          const SizedBox(height: 16),
          Row(
            spacing: 8,
            children: [
              RiderSummaryMetric(
                value: '${stats.orders}',
                label: l10n.walletOrders,
              ),
              RiderSummaryMetric(
                value: money(stats.averagePerOrderInPiasters),
                label: l10n.walletStatAverage,
              ),
              RiderSummaryMetric(
                value: money(stats.bestDay?.earningsInPiasters ?? 0),
                label: l10n.walletStatBestDay,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.walletLifetime(
              money(stats.lifetimeEarningsInPiasters),
              '${stats.lifetimeOrders}',
            ),
            style: AppTextStyles.caption.copyWith(color: soft),
          ),
        ],
      ),
    );
  }
}

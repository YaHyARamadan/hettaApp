import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:hetta/features/rider/presentation/rider_wallet_page/widgets/rider_earnings_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The period's earnings as bars, by day (or by week for 90 days). A tap
/// on a bar tells its date, amount and orders. A Row of bars, so it
/// mirrors itself in Arabic: the newest bar sits at the reading end.
class RiderEarningsChart extends StatefulWidget {
  const RiderEarningsChart({super.key, required this.stats});

  final RiderWalletStats stats;

  @override
  State<RiderEarningsChart> createState() => _RiderEarningsChartState();
}

class _RiderEarningsChartState extends State<RiderEarningsChart> {
  int? _selected;

  @override
  void didUpdateWidget(RiderEarningsChart old) {
    super.didUpdateWidget(old);
    if (old.stats.period != widget.stats.period) _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final List<EarningsBar> bars = widget.stats.bars;
    final bool weekly = widget.stats.period.days > 31;
    final int top = bars.fold(
      0,
      (best, bar) =>
          bar.earningsInPiasters > best ? bar.earningsInPiasters : best,
    );
    String date(DateTime day) =>
        Formatters.latinDigits(material.formatShortMonthDay(day));
    String describe(EarningsBar bar) => l10n.walletBarDetail(
      weekly ? l10n.walletBarWeek(date(bar.start)) : date(bar.start),
      Formatters.formatPiasters(bar.earningsInPiasters, lang),
      '${bar.orders}',
    );
    final TextStyle small = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    final int? selected = _selected;
    return AppSurfaceCard(
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            weekly ? l10n.walletChartWeekly : l10n.walletChartDaily,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink900,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              selected == null || selected >= bars.length
                  ? l10n.walletChartHint
                  : describe(bars[selected]),
              key: ValueKey<int?>(selected),
              style: AppTextStyles.caption.copyWith(
                color: selected == null ? AppColors.ink500 : AppColors.ink900,
                fontWeight: selected == null
                    ? FontWeight.w400
                    : FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: bars.length <= 7 ? 12 : (bars.length <= 14 ? 6 : 3),
              children: [
                for (int i = 0; i < bars.length; i++)
                  Expanded(
                    child: RiderEarningsBar(
                      fraction: top == 0 ? 0 : bars[i].earningsInPiasters / top,
                      selected: i == selected,
                      label: describe(bars[i]),
                      onTap: () =>
                          setState(() => _selected = i == _selected ? null : i),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (bars.length <= 7)
            Row(
              spacing: 12,
              children: [
                for (final EarningsBar bar in bars)
                  Expanded(
                    child: Text(
                      material.narrowWeekdays[bar.start.weekday % 7],
                      textAlign: TextAlign.center,
                      style: small,
                    ),
                  ),
              ],
            )
          else if (bars.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date(bars.first.start), style: small),
                Text(date(bars[bars.length ~/ 2].start), style: small),
                Text(date(bars.last.start), style: small),
              ],
            ),
        ],
      ),
    );
  }
}

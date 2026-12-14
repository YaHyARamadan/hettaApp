import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_motion.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet_stats.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard's period: 7, 30 or 90 days, as one segmented pill.
class RiderPeriodSelector extends StatelessWidget {
  const RiderPeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String label(StatsPeriod period) => switch (period) {
      StatsPeriod.week => l10n.walletPeriodWeek,
      StatsPeriod.month => l10n.walletPeriodMonth,
      StatsPeriod.quarter => l10n.walletPeriodQuarter,
    };
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          for (final StatsPeriod period in StatsPeriod.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: period == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onChanged(period),
                  child: AnimatedContainer(
                    duration: AppMotion.medium,
                    curve: AppMotion.emphasized,
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: period == selected
                          ? AppColors.action
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      label(period),
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: period == selected
                            ? AppColors.onAction
                            : AppColors.ink700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

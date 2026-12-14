import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/admin/domain/entities/delivery_stats.dart';
import 'package:material_ui/material_ui.dart';

/// Today, this week, this month, this year.
class StatsPeriodChips extends StatelessWidget {
  const StatsPeriodChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final StatsPeriod period in StatsPeriod.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(switch (period) {
                  StatsPeriod.today => l10n.adminStatsToday,
                  StatsPeriod.week => l10n.adminStatsWeek,
                  StatsPeriod.month => l10n.adminStatsMonth,
                  StatsPeriod.year => l10n.adminStatsYear,
                }),
                selected: period == selected,
                onSelected: (_) => onSelected(period),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/utils/search_text.dart';
import 'package:hetta/core/widgets/app_filter_pill.dart';
import 'package:hetta/core/widgets/app_search_field.dart';
import 'package:hetta/features/reports/domain/entities/report.dart';
import 'package:hetta/features/reports/presentation/reports/widgets/report_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The reports with a search over everything they carry (subject, report
/// and order number, customer name and email, rider name and phone) and a
/// filter for money reports.
class ReportsSearchList extends StatefulWidget {
  const ReportsSearchList({
    super.key,
    required this.reports,
    required this.onOpen,
  });

  final List<Report> reports;
  final ValueChanged<Report> onOpen;

  @override
  State<ReportsSearchList> createState() => _ReportsSearchListState();
}

class _ReportsSearchListState extends State<ReportsSearchList> {
  String _query = '';
  bool _moneyOnly = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Report> shown = [
      for (final Report report in widget.reports)
        if ((!_moneyOnly || report.isMoney) &&
            SearchText.matches(_query, [
              report.id,
              report.subject,
              report.orderId ?? '',
              report.customerName,
              report.customerEmail,
              report.riderName,
              report.riderPhone,
            ]))
          report,
    ];
    final bool anyMoney = widget.reports.any((report) => report.isMoney);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.reports.length > 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppSearchField(
              hint: l10n.reportsSearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        if (anyMoney)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppFilterPill(
                label: l10n.reportsMoneyOnly,
                selected: _moneyOnly,
                onTap: () => setState(() => _moneyOnly = !_moneyOnly),
              ),
            ),
          ),
        for (final Report report in shown)
          ReportTile(report: report, onTap: () => widget.onOpen(report)),
      ],
    );
  }
}

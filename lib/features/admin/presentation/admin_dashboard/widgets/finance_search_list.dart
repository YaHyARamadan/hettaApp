import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/utils/search_text.dart';
import 'package:hetta/core/widgets/app_search_field.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/finance_entry_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The ledger with a search over rider, customer, order number, transfer
/// reference and amount, so one payment is found in seconds.
class FinanceSearchList extends StatefulWidget {
  const FinanceSearchList({super.key, required this.entries});

  final List<FinanceEntry> entries;

  @override
  State<FinanceSearchList> createState() => _FinanceSearchListState();
}

class _FinanceSearchListState extends State<FinanceSearchList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<FinanceEntry> shown = [
      for (final FinanceEntry entry in widget.entries)
        if (SearchText.matches(_query, [
          entry.riderName,
          entry.customerName,
          entry.orderId ?? '',
          entry.reference,
          '${entry.amountInPiasters ~/ 100}',
        ]))
          entry,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.entries.length > 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppSearchField(
              hint: l10n.adminFinanceSearchHint,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        for (final (int i, FinanceEntry entry) in shown.indexed)
          AppStaggerIn(
            index: i,
            child: FinanceEntryTile(entry: entry),
          ),
      ],
    );
  }
}

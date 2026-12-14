import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/ledger_entry_tile.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's latest statement lines, newest first.
class RiderStatementSheet extends StatelessWidget {
  const RiderStatementSheet({super.key, required this.entries});

  final List<LedgerEntry> entries;

  static Future<void> show(BuildContext context, List<LedgerEntry> entries) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => RiderStatementSheet(entries: entries),
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Text(l10n.walletStatement, style: AppTextStyles.title),
          const SizedBox(height: 8),
          Expanded(
            child: entries.isEmpty
                ? AppEmptyView(icon: AppIcons.wallet, message: l10n.walletEmpty)
                : ListView.separated(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) =>
                        LedgerEntryTile(entry: entries[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

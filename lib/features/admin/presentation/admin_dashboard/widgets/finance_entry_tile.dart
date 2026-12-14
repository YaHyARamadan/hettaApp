import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_finance_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/finance_entry_flags.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/finance_entry_header.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/settlement_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// A money record for review: rider, order and customer, amount and method,
/// status, and the way to its chat or to record what the rider handed in.
class FinanceEntryTile extends StatelessWidget {
  const FinanceEntryTile({super.key, required this.entry});

  final FinanceEntry entry;

  Future<void> _settle(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminFinanceCubit cubit = context.read<AdminFinanceCubit>();
    final (int, String)? money = await SettlementSheet.show(
      context,
      entry.riderName,
    );
    if (money == null || !context.mounted) return;
    final failure = await cubit.settle(
      entry.riderId,
      amountInPiasters: money.$1,
      note: money.$2,
    );
    if (!context.mounted) return;
    if (failure != null) {
      AppSnackBar.error(context, failureMessage(l10n, failure));
    } else {
      AppSnackBar.success(context, l10n.adminFinanceSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String kind = switch (entry.kind) {
      'transfer' => l10n.ledgerTransfer,
      'earning' => l10n.ledgerEarning,
      'settlement' => l10n.ledgerSettlement,
      'penalty' => l10n.ledgerPenalty,
      'withdrawal' => l10n.ledgerWithdrawal,
      _ => l10n.ledgerCollected,
    };
    final String? orderId = entry.orderId;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: entry.flagged ? AppColors.error : AppColors.adminLine,
          width: entry.flagged ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FinanceEntryHeader(entry: entry, kind: kind),
          if (entry.reference.isNotEmpty || entry.flagged) ...[
            const SizedBox(height: 8),
            FinanceEntryFlags(entry: entry),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              if (orderId != null)
                TextButton.icon(
                  onPressed: () => context.pushNamed(
                    RouteNames.orderChat,
                    pathParameters: {'orderId': orderId},
                    queryParameters: const {'review': '1'},
                  ),
                  icon: const Icon(AppIcons.chat, size: 18),
                  label: Text(l10n.adminFinanceOpenChat),
                ),
              const Spacer(),
              if (entry.riderId.isNotEmpty)
                TextButton.icon(
                  onPressed: () => _settle(context),
                  icon: const Icon(AppIcons.cash, size: 18),
                  label: Text(l10n.adminFinanceSettle),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

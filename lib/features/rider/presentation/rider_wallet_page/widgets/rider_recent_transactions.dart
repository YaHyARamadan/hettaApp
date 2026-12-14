import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/domain/entities/ledger_entry.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/ledger_entry_tile.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/widgets/rider_statement_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's five latest statement lines, with the whole statement a
/// tap away. Nothing until the wallet has lines.
class RiderRecentTransactions extends StatelessWidget {
  const RiderRecentTransactions({super.key});

  static const int _shown = 5;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RiderWalletCubit, LoadState<RiderWalletData>>(
        builder: (context, state) {
          final List<LedgerEntry> entries = switch (state) {
            Loaded<RiderWalletData>(:final data) => data.entries,
            _ => const [],
          };
          if (entries.isEmpty) return const SizedBox.shrink();
          final AppLocalizations l10n = AppLocalizations.of(context);
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: AppSurfaceCard(
              borderRadius: 20,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.walletRecentTitle,
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink900,
                          ),
                        ),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryInk,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () =>
                            RiderStatementSheet.show(context, entries),
                        child: Text(l10n.walletSeeAll),
                      ),
                    ],
                  ),
                  for (final (int i, LedgerEntry entry)
                      in entries.take(_shown).indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    LedgerEntryTile(entry: entry),
                  ],
                ],
              ),
            ),
          );
        },
      );
}

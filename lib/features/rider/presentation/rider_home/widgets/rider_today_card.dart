import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/domain/entities/rider_wallet.dart';
import 'package:hetta/features/rider/presentation/rider_stats/widgets/rider_stat_tile.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Today at a glance: what the rider earned, how many orders they
/// delivered, and their wallet.
class RiderTodayCard extends StatelessWidget {
  const RiderTodayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return BlocBuilder<RiderWalletCubit, LoadState<RiderWalletData>>(
      builder: (context, state) {
        final RiderWallet? wallet = switch (state) {
          Loaded<RiderWalletData>(:final data) => data.wallet,
          _ => null,
        };
        String money(int? v) =>
            v == null ? '—' : Formatters.formatPiasters(v, lang);
        return Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            children: [
              Text(
                l10n.riderToday,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                spacing: 8,
                children: [
                  RiderStatTile(
                    value: money(wallet?.todayEarningsInPiasters),
                    label: l10n.riderTodayEarned,
                  ),
                  RiderStatTile(
                    value: wallet == null ? '—' : '${wallet.todayOrders}',
                    label: l10n.riderTodayOrders,
                  ),
                  RiderStatTile(
                    value: money(wallet?.balanceInPiasters),
                    label: l10n.riderWallet,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

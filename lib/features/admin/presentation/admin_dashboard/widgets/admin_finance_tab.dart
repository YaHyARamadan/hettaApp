import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/delivery_stats_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/wallet_settings_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/withdrawals_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/withdrawals_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/delivery_stats_section.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/delivery_pricing_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/wallet_settings_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/admin/domain/entities/finance_entry.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_finance_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/finance_search_list.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// The money review: riders' withdrawal requests first, the pricing and
/// wallet rules, then every payment riders recorded (each one is also in
/// its order chat), with the ones to check marked in red.
class AdminFinanceTab extends StatelessWidget {
  const AdminFinanceTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminFinanceCubit cubit = context.read<AdminFinanceCubit>();
    return RefreshIndicator(
      onRefresh: () async {
        await (
          cubit.load(silent: true),
          context.read<DeliveryStatsCubit>().load(silent: true),
          context.read<WalletSettingsCubit>().load(silent: true),
          context.read<WithdrawalsCubit>().load(silent: true),
        ).wait;
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const WithdrawalsCard(),
          const DeliveryPricingCard(),
          const SizedBox(height: 8),
          const WalletSettingsCard(),
          const SizedBox(height: 8),
          const DeliveryStatsSection(),
          const SizedBox(height: 8),
          BlocBuilder<AdminFinanceCubit, LoadState<List<FinanceEntry>>>(
            builder: (context, _) => SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.error,
              secondary: const Icon(AppIcons.warning, color: AppColors.error),
              title: Text(l10n.adminFinanceFlagged),
              value: cubit.flaggedOnly,
              onChanged: cubit.showFlaggedOnly,
            ),
          ),
          BlocBuilder<AdminFinanceCubit, LoadState<List<FinanceEntry>>>(
            builder: (context, state) => AppLoadStateView<List<FinanceEntry>>(
              state: state,
              loading: const StaffListSkeleton(),
              onRetry: cubit.load,
              isEmpty: (items) => items.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.wallet,
                message: l10n.adminFinanceEmpty,
              ),
              builder: (items) => FinanceSearchList(entries: items),
            ),
          ),
        ],
      ),
    );
  }
}

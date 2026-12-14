import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/admin/domain/entities/withdrawal_request.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/withdrawals_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/withdrawal_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Riders waiting to be paid from their wallets, at the top of the money
/// tab. Hidden while none are waiting; a failed read offers a retry.
class WithdrawalsCard extends StatelessWidget {
  const WithdrawalsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<WithdrawalsCubit, LoadState<List<WithdrawalRequest>>>(
      builder: (context, state) => switch (state) {
        Loaded(:final data) when data.isNotEmpty => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(AppIcons.cash, color: AppColors.ink900),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.adminWithdrawalsTitle(data.length),
                        style: AppTextStyles.title,
                      ),
                    ),
                  ],
                ),
                for (final WithdrawalRequest request in data) ...[
                  const Divider(height: 20),
                  WithdrawalTile(request: request),
                ],
              ],
            ),
          ),
        ),
        LoadFailed() => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppSurfaceCard(
            onTap: context.read<WithdrawalsCubit>().load,
            child: Row(
              children: [
                Icon(AppIcons.warning, color: AppColors.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.adminWithdrawalsFailed,
                    style: AppTextStyles.body,
                  ),
                ),
                Icon(AppIcons.refresh, color: AppColors.ink500),
              ],
            ),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

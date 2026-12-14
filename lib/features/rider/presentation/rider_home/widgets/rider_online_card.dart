import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_shell/cubit/rider_online_state.dart';
import 'package:hetta/features/rider/presentation/rider_wallet/cubit/rider_wallet_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_failure_text.dart';
import 'package:material_ui/material_ui.dart';

/// Go online / Go offline: a big switch at the top of the rider's Home.
/// Online, new orders appear here and their notifications arrive.
class RiderOnlineCard extends StatelessWidget {
  const RiderOnlineCard({super.key});

  Future<void> _set(BuildContext context, bool online) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit orders = context.read<RiderOrdersCubit>();
    final Failure? failure = await context.read<RiderOnlineCubit>().set(online);
    if (failure == null) {
      await orders.load(silent: true);
    } else if (context.mounted) {
      AppSnackBar.error(context, RiderFailureText.of(l10n, failure));
      // Refused for the wallet: read it again so Home shows why.
      if (failure.message.contains('wallet below limit')) {
        await context.read<RiderWalletCubit>().load(silent: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<RiderOnlineCubit, RiderOnlineState>(
      builder: (context, state) {
        final bool on = state.online;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: on ? AppColors.success : AppColors.line,
              width: on ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? AppColors.success : AppColors.line,
                ),
                child: Icon(
                  AppIcons.online,
                  color: on ? AppColors.onPrimary : AppColors.ink700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      on ? l10n.riderOnline : l10n.riderOffline,
                      style: AppTextStyles.title.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink900,
                      ),
                    ),
                    Text(
                      on ? l10n.riderOnlineHint : l10n.riderOfflineHint,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink700,
                      ),
                    ),
                  ],
                ),
              ),
              if (state.busy)
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                Semantics(
                  label: on ? l10n.riderGoOffline : l10n.riderGoOnline,
                  child: Switch(
                    value: on,
                    activeThumbColor: AppColors.onPrimary,
                    activeTrackColor: AppColors.primary,
                    onChanged: state.known ? (v) => _set(context, v) : null,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/rider_mode/cubit/rider_mode_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:material_ui/material_ui.dart';

/// On a rider's account page: "use Hetta as a customer" (it goes offline
/// first) or, while shopping, "back to delivering".
class RiderModeCard extends StatelessWidget {
  const RiderModeCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RiderModeCubit>(),
    child: BlocBuilder<RiderModeCubit, bool>(
      builder: (context, busy) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        final RiderModeCubit cubit = context.read<RiderModeCubit>();
        final bool shopping = cubit.isShopping;
        Future<void> onTap() async {
          if (shopping) {
            cubit.ride();
            context.goNamed(RouteNames.rider);
            return;
          }
          if (await RiderActionRunner.run(context, cubit.shop) &&
              context.mounted) {
            context.goNamed(RouteNames.home);
          }
        }

        return AppSurfaceCard(
          borderRadius: 16,
          onTap: busy ? null : onTap,
          child: Row(
            children: [
              Icon(
                shopping ? AppIcons.delivery : AppIcons.switchMode,
                color: AppColors.primaryInk,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shopping ? l10n.riderModeBack : l10n.riderModeShop,
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.ink900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      shopping
                          ? l10n.riderModeBackHint
                          : l10n.riderModeShopHint,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink700,
                      ),
                    ),
                  ],
                ),
              ),
              if (busy)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryInk,
                  ),
                )
              else
                Icon(AppIcons.chevronForward, color: AppColors.primaryInk),
            ],
          ),
        );
      },
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_countdown.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The rider asked a higher price for [order]: what they asked, the time
/// the customer has left to answer, and a way to take the price back.
class RiderOfferWaiting extends StatelessWidget {
  const RiderOfferWaiting({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    final DateTime? until = order.priceExpiresAt;
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: AppColors.riderTile,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.timer, color: AppColors.onPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.riderOfferWaiting(
                    Formatters.formatPiasters(
                      order.totalInPiasters + order.extraFeeInPiasters,
                      lang,
                    ),
                  ),
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onPrimary,
                  ),
                ),
                if (until != null)
                  RiderCountdown(
                    until: until,
                    style: AppTextStyles.title.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimary,
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
            onPressed: () => RiderActionRunner.run(
              context,
              () => cubit.withdrawPrice(order),
            ),
            child: Text(l10n.riderWithdraw),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/utils/time_ago.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_order_text.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:hetta/shared/presentation/widgets/order_status_chip.dart';
import 'package:hetta/shared/presentation/widgets/work_kind_badge.dart';
import 'package:material_ui/material_ui.dart';

/// One of the rider's own orders: what it is, where it stands and what
/// they earn. Opens the order with its chat and step buttons.
class RiderMyOrderTile extends StatelessWidget {
  const RiderMyOrderTile({super.key, required this.order});

  final StaffOrder order;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String lang = Localizations.localeOf(context).languageCode;
    return AppSurfaceCard(
      padding: const EdgeInsets.all(12),
      onTap: () async {
        final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
        await context.pushNamed(
          RouteNames.riderActive,
          pathParameters: {'orderId': order.id},
        );
        // The steps marked on the order's page show here on the way back.
        if (!cubit.isClosed) await cubit.load(silent: true);
      },
      child: Row(
        children: [
          WorkKindBadge(kind: order.kind, imageUrl: order.storeImageUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${order.id} · ${RiderOrderText.title(l10n, order, lang)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                if (order.status.isActive)
                  Text(
                    order.riderStep.done(l10n),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.ink700,
                    ),
                  )
                else
                  OrderStatusChip(status: order.status),
                Text(
                  timeAgo(l10n, order.createdAt),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.ink500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Formatters.formatPiasters(order.riderNetInPiasters, lang),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Icon(AppIcons.chevronForward, color: AppColors.ink500),
        ],
      ),
    );
  }
}

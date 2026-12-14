import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_role_background.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_bar.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_details.dart';
import 'package:hetta/features/rider/presentation/rider_order/widgets/rider_order_gone.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The order page: details that scroll, the take action pinned below.
/// An order someone else took meanwhile turns into "no longer available".
class RiderOrderView extends StatelessWidget {
  const RiderOrderView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    return BlocBuilder<RiderOrdersCubit, LoadState<RiderBoard>>(
      builder: (context, state) {
        final StaffOrder? order = switch (state) {
          Loaded<RiderBoard>(:final data) => data.byId(orderId),
          _ => null,
        };
        return Scaffold(
          backgroundColor: AppColors.page,
          bottomNavigationBar: order == null
              ? null
              : RiderOrderBar(order: order),
          body: AppRoleBackground(
            child: Column(
              children: [
                AppBackHeader(title: l10n.riderOrderTitle(orderId)),
                Expanded(
                  child: AppLoadStateView<RiderBoard>(
                    state: state,
                    onRetry: cubit.load,
                    loading: const Padding(
                      padding: EdgeInsets.all(16),
                      child: SkeletonBox(
                        height: 240,
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ),
                    builder: (board) => order == null
                        ? const RiderOrderGone()
                        : RiderOrderDetails(
                            order: order,
                            kmToPickup: board.kmToPickup(order),
                            here: board.here,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

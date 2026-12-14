import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_orders_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/admin_order_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Every order, newest first, each with a status menu.
class AdminOrdersTab extends StatelessWidget {
  const AdminOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminOrdersCubit cubit = context.read<AdminOrdersCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          BlocBuilder<AdminOrdersCubit, LoadState<List<StaffOrder>>>(
            builder: (context, state) => AppLoadStateView<List<StaffOrder>>(
              state: state,
              loading: const StaffListSkeleton(),
              onRetry: cubit.load,
              isEmpty: (orders) => orders.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.receipt,
                message: l10n.adminNoOrders,
              ),
              builder: (orders) => Column(
                children: [
                  for (final StaffOrder order in orders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AdminOrderCard(
                        order: order,
                        onTap: () async {
                          await context.pushNamed(
                            RouteNames.adminOrder,
                            pathParameters: {'orderId': order.id},
                          );
                          // It may have been cancelled or moved there.
                          await cubit.load(silent: true);
                        },
                        onStatus: (status) async {
                          final failure = await cubit.setStatus(
                            order.id,
                            status,
                          );
                          if (failure != null && context.mounted) {
                            AppSnackBar.error(
                              context,
                              failureMessage(l10n, failure),
                            );
                          }
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_orders_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/store_order_card.dart';
import 'package:material_ui/material_ui.dart';

class StoreOrdersTab extends StatelessWidget {
  const StoreOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final StoreOrdersCubit cubit = context.read<StoreOrdersCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          BlocBuilder<StoreOrdersCubit, LoadState<List<StoreOrder>>>(
            builder: (context, state) => AppLoadStateView<List<StoreOrder>>(
              state: state,
              loading: const SkeletonBox(height: 200),
              onRetry: cubit.load,
              isEmpty: (orders) => orders.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.receipt,
                message: l10n.adminNoOrders,
              ),
              builder: (orders) => Column(
                children: [
                  for (final StoreOrder order in orders)
                    StoreOrderCard(
                      order: order,
                      onAnswer: (accept) async {
                        final failure = await cubit.answer(
                          order.id,
                          accept: accept,
                        );
                        if (failure != null && context.mounted) {
                          AppSnackBar.error(
                            context,
                            failureMessage(l10n, failure),
                          );
                        }
                      },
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

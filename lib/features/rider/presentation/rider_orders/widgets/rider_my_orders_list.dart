import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_stagger_in.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/rider/domain/entities/rider_board.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/rider_orders/widgets/rider_my_order_tile.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_note.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// The orders the rider carries now, or ([history]) the ones they
/// finished, newest first.
class RiderMyOrdersList extends StatelessWidget {
  const RiderMyOrdersList({super.key, required this.history});

  final bool history;

  List<StaffOrder> _pick(RiderBoard board) =>
      history ? board.history : board.active;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          BlocBuilder<RiderOrdersCubit, LoadState<RiderBoard>>(
            builder: (context, state) => AppLoadStateView<RiderBoard>(
              state: state,
              loading: const SkeletonBox(
                height: 96,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              onRetry: cubit.load,
              isEmpty: (board) => _pick(board).isEmpty,
              empty: RiderNote(
                icon: history ? AppIcons.history : AppIcons.delivery,
                text: history ? l10n.riderNoHistory : l10n.riderNoMine,
              ),
              builder: (board) => Column(
                children: [
                  for (final (int i, StaffOrder order) in _pick(board).indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppStaggerIn(
                        index: i,
                        child: RiderMyOrderTile(order: order),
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

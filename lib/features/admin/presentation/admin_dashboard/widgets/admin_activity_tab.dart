import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/admin/domain/entities/activity_entry.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_activity_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/activity_tile.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that happened to orders, newest first.
class AdminActivityTab extends StatelessWidget {
  const AdminActivityTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminActivityCubit cubit = context.read<AdminActivityCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          BlocBuilder<AdminActivityCubit, LoadState<List<ActivityEntry>>>(
            builder: (context, state) => AppLoadStateView<List<ActivityEntry>>(
              state: state,
              loading: const StaffListSkeleton(),
              onRetry: cubit.load,
              isEmpty: (items) => items.isEmpty,
              empty: AppEmptyView(
                icon: Icons.history_rounded,
                message: l10n.adminNoActivity,
              ),
              builder: (items) => Column(
                children: [
                  for (final ActivityEntry entry in items)
                    ActivityTile(entry: entry),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

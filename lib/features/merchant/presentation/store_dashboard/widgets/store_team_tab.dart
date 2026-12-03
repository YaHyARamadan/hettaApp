import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/skeleton_box.dart';
import 'package:hetta/features/merchant/domain/entities/merchant_entities.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/cubit/store_team_cubit.dart';
import 'package:hetta/features/merchant/presentation/store_dashboard/widgets/add_store_staff_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The owner's team: add staff accounts, remove staff.
class StoreTeamTab extends StatelessWidget {
  const StoreTeamTab({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final StoreTeamCubit cubit = context.read<StoreTeamCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-staff',
        onPressed: () => AddStoreStaffSheet.show(context),
        icon: const Icon(AppIcons.add),
        label: Text(l10n.adminCreateAccount),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          BlocBuilder<StoreTeamCubit, LoadState<List<StoreMember>>>(
            builder: (context, state) => AppLoadStateView<List<StoreMember>>(
              state: state,
              loading: const SkeletonBox(height: 120),
              onRetry: cubit.load,
              builder: (team) => Column(
                children: [
                  for (final StoreMember member in team)
                    Card(
                      child: ListTile(
                        leading: Icon(
                          member.isOwner ? AppIcons.shield : AppIcons.person,
                        ),
                        title: Text(
                          member.name.isEmpty ? member.email : member.name,
                        ),
                        subtitle: Text(member.email),
                        trailing: member.isOwner
                            ? null
                            : IconButton(
                                tooltip: l10n.adminRemoveFromTeam,
                                icon: const Icon(AppIcons.delete),
                                onPressed: () async {
                                  final Failure? failure = await cubit.remove(
                                    member.userId,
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

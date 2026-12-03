import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_empty_view.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/admin/domain/entities/team_member.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/cubit/admin_team_cubit.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/add_team_member_card.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/create_staff_sheet.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/staff_list_skeleton.dart';
import 'package:hetta/features/admin/presentation/admin_dashboard/widgets/team_member_tile.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// Admins and riders, and a form to add someone by email.
class AdminTeamTab extends StatelessWidget {
  const AdminTeamTab({super.key});

  Future<bool> _setRole(
    BuildContext context,
    String email,
    UserRole role,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Failure? failure = await context.read<AdminTeamCubit>().setRole(
      email,
      role,
    );
    if (!context.mounted) return false;
    if (failure == null) {
      AppSnackBar.success(context, l10n.adminRoleUpdated);
      return true;
    }
    AppSnackBar.error(
      context,
      failure is ValidationFailure
          ? l10n.adminInvalidEmail
          : failure is ServerFailure && failure.message.contains('account')
          ? l10n.adminInvalidEmail
          : failureMessage(l10n, failure),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AdminTeamCubit cubit = context.read<AdminTeamCubit>();
    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          FilledButton.icon(
            onPressed: () => CreateStaffSheet.show(context),
            icon: const Icon(AppIcons.add),
            label: Text(l10n.adminCreateAccount),
          ),
          const SizedBox(height: 12),
          AddTeamMemberCard(
            onAdd: (email, role) => _setRole(context, email, role),
          ),
          const SizedBox(height: 16),
          BlocBuilder<AdminTeamCubit, LoadState<List<TeamMember>>>(
            builder: (context, state) => AppLoadStateView<List<TeamMember>>(
              state: state,
              loading: const StaffListSkeleton(),
              onRetry: cubit.load,
              isEmpty: (team) => team.isEmpty,
              empty: AppEmptyView(
                icon: AppIcons.person,
                message: l10n.adminNoTeam,
              ),
              builder: (team) => Column(
                children: [
                  for (final TeamMember member in team)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TeamMemberTile(
                        member: member,
                        onRole: (role) => _setRole(context, member.email, role),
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

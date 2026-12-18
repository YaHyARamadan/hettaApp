import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/app_services.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_back_header.dart';
import 'package:hetta/features/accounts/presentation/credit/widgets/credit_balance_card.dart';
import 'package:hetta/features/rider/presentation/rider_mode/widgets/rider_mode_card.dart';
import 'package:hetta/features/rider/presentation/rider_ratings/widgets/rider_ratings_card.dart';
import 'package:hetta/features/rider/presentation/rider_stats/widgets/rider_stats_card.dart';
import 'package:hetta/core/presentation/load_state.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/core/widgets/app_load_state_view.dart';
import 'package:hetta/features/profile/domain/entities/user_profile.dart';
import 'package:hetta/features/profile/presentation/profile/cubit/profile_cubit.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_banner.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_card.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_header.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_member_card.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_menu.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/profile_skeleton.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/staff_dashboard_card.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// The account, role by role: customers get their shopping shortcuts, staff
/// their dashboard, riders their wallet, ratings and the switch to shopping,
/// and everyone their settings.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key, this.standalone = false});

  final bool standalone;

  @override
  Widget build(BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      // The banner at the bottom carries the skyline: one, not two.
      body: AppGradientBackground(
        skyline: false,
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (standalone)
                AppBackHeader(title: l10n.accountSettings)
              else
                const ProfileHeader(),
              const SizedBox(height: 8),
              BlocBuilder<ProfileCubit, LoadState<UserProfile>>(
                builder: (context, state) => AppLoadStateView<UserProfile>(
                  state: state,
                  loading: const ProfileSkeleton(),
                  onRetry: cubit.load,
                  builder: (profile) => Column(
                    children: [
                      ProfileCard(
                        profile: profile,
                        // Reload after editing, so the card shows the new name.
                        onEditFinished: () => cubit.load(silent: true),
                      ),
                      if (profile.role == UserRole.customer)
                        const CreditBalanceCard(),
                      if (profile.role == UserRole.rider) ...[
                        const SizedBox(height: 12),
                        const RiderModeCard(),
                        const SizedBox(height: 12),
                        const RiderStatsCard(),
                        const SizedBox(height: 12),
                        const RiderRatingsCard(),
                      ],
                      if (profile.role != UserRole.customer &&
                          profile.role != UserRole.rider &&
                          !(standalone && profile.role.isFieldStaff)) ...[
                        const SizedBox(height: 12),
                        StaffDashboardCard(role: profile.role),
                      ],
                      if (profile.isPlus) ...[
                        const SizedBox(height: 12),
                        const ProfileMemberCard(),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              BlocBuilder<ProfileCubit, LoadState<UserProfile>>(
                builder: (context, state) => ProfileMenu(
                  role: switch (state) {
                    Loaded<UserProfile>(:final data) => data.role,
                    _ => UserRole.parse(AppServices.session.role),
                  },
                  onLogOut: cubit.logOut,
                ),
              ),
              const SizedBox(height: 8),
              const ProfileBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

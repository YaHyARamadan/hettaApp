import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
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
import 'package:material_ui/material_ui.dart';

/// The profile tab: the account, the shortcuts and logging out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ProfileCubit>(
    create: (_) => getIt<ProfileCubit>()..load(),
    child: const _ProfileView(),
  );
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppGradientBackground(
        child: RefreshIndicator(
          onRefresh: () => cubit.load(silent: true),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              const ProfileHeader(),
              const SizedBox(height: 8),
              BlocBuilder<ProfileCubit, LoadState<UserProfile>>(
                builder: (context, state) => AppLoadStateView<UserProfile>(
                  state: state,
                  loading: const ProfileSkeleton(),
                  onRetry: cubit.load,
                  builder: (profile) => ProfileCard(
                    profile: profile,
                    // Reload after editing, so the card shows the new name.
                    onEditFinished: () => cubit.load(silent: true),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const ProfileMemberCard(),
              const SizedBox(height: 12),
              ProfileMenu(onLogOut: cubit.logOut),
              const SizedBox(height: 8),
              const ProfileBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

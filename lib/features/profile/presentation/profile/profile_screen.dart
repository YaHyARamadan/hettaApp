import 'package:hetta/features/profile/presentation/profile/widgets/profile_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/profile/presentation/profile/cubit/profile_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The profile tab: the account, the shortcuts and logging out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ProfileCubit>(
    create: (_) => getIt<ProfileCubit>()..load(),
    child: const ProfileView(),
  );
}

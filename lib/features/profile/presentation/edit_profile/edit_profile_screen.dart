import 'package:hetta/features/profile/presentation/edit_profile/widgets/edit_profile_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/profile/presentation/edit_profile/cubit/edit_profile_cubit.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<EditProfileCubit>(
    create: (_) => getIt<EditProfileCubit>()..load(),
    child: const EditProfileView(),
  );
}

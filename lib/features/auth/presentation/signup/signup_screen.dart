import 'package:hetta/features/auth/presentation/signup/widgets/signup_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SignupCubit>(
    create: (BuildContext context) => getIt<SignupCubit>(),
    child: const SignupView(),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:hetta/features/auth/presentation/forgot_password/widgets/forgot_password_view.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ForgotPasswordCubit>(
    create: (BuildContext context) => getIt<ForgotPasswordCubit>(),
    child: const ForgotPasswordView(),
  );
}

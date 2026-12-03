import 'package:hetta/features/auth/presentation/login/widgets/login_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<LoginCubit>(
    create: (BuildContext context) => getIt<LoginCubit>(),
    child: const LoginView(),
  );
}

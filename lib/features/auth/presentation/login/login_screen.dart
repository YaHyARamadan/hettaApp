import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/login/cubit/login_state.dart';
import 'package:hetta/features/auth/presentation/login/widgets/login_actions.dart';
import 'package:hetta/features/auth/presentation/login/widgets/login_form_fields.dart';
import 'package:hetta/features/auth/presentation/login/widgets/login_header.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<LoginCubit>(
    create: (BuildContext context) => getIt<LoginCubit>(),
    child: const _LoginView(),
  );
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context.read<LoginCubit>().login(
      email: Validators.normalizeEmail(_emailController.text),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (BuildContext context, LoginState state) {
        if (state is LoginSuccess) {
          context.goNamed(RouteNames.otp, extra: state.user.email);
        } else if (state is LoginFailureState) {
          AppSnackBar.error(context, loginFailureMessage(l10n, state.failure));
        }
      },
      builder: (BuildContext context, LoginState state) => AuthScaffold(
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 16),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LoginHeader(),
                LoginFormFields(
                  emailController: _emailController,
                  passwordController: _passwordController,
                  onSubmit: _submit,
                ),
                LoginActions(
                  isLoading: state is LoginLoading,
                  onSubmit: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

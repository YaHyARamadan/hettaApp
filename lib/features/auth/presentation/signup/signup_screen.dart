import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_cubit.dart';
import 'package:hetta/features/auth/presentation/signup/cubit/signup_state.dart';
import 'package:hetta/features/auth/presentation/signup/widgets/signup_footer.dart';
import 'package:hetta/features/auth/presentation/signup/widgets/signup_form_fields.dart';
import 'package:hetta/features/auth/presentation/signup/widgets/signup_header.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:material_ui/material_ui.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<SignupCubit>(
    create: (BuildContext context) => getIt<SignupCubit>(),
    child: const _SignupView(),
  );
}

class _SignupView extends StatefulWidget {
  const _SignupView();

  @override
  State<_SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<_SignupView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<SignupCubit>().register(
      name: _nameController.text.trim(),
      email: Validators.normalizeEmail(_emailController.text),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocConsumer<SignupCubit, SignupState>(
      listener: (BuildContext context, SignupState state) {
        if (state is SignupSuccess) {
          context.goNamed(RouteNames.otp, extra: state.email);
        } else if (state is SignupFailureState) {
          AppSnackBar.error(context, loginFailureMessage(l10n, state.failure));
        }
      },
      builder: (BuildContext context, SignupState state) {
        final bool isLoading = state is SignupLoading;
        return AuthScaffold(
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  SignupHeader(isLoading: isLoading),
                  SignupFormFields(
                    nameController: _nameController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    confirmController: _confirmController,
                    onSubmit: _submit,
                  ),
                  SignupFooter(isLoading: isLoading, onSubmit: _submit),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/validators.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/presentation/cubit/login_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/login_state.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:material_ui/material_ui.dart';

const String _mascotAsset = 'assets/images/login/login_mascot.png';
const double _authMascotHeight = 205;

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

  String? _emailValidator(String? value, AppLocalizations l10n) {
    return switch (Validators.validateEmail(value ?? '')) {
      null => null,
      ValidationError.requiredField => l10n.emailRequired,
      ValidationError.tooLong ||
      ValidationError.invalidEmail => l10n.emailInvalid,
      ValidationError.invalidPhone => l10n.emailInvalid,
    };
  }

  String? _passwordValidator(String? value, AppLocalizations l10n) {
    return Validators.validateRequired(value ?? '') == null
        ? null
        : l10n.passwordRequired;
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
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(loginFailureMessage(l10n, state.failure))),
            );
        }
      },
      builder: (BuildContext context, LoginState state) {
        final bool isLoading = state is LoginLoading;
        return Scaffold(
          backgroundColor: AppColors.primary,
          body: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 28, 16),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: const Offset(18, 0),
                            child: const HettaLogo(
                              width: 100,
                              height: 74,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.loginTitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.display.copyWith(
                              fontSize: 28,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.loginSubtitle,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              fontSize: 14,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: _authMascotHeight,
                            width: double.infinity,
                            child: Image.asset(
                              _mascotAsset,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                              excludeFromSemantics: true,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AppTextField(
                            label: l10n.emailLabel,
                            hint: l10n.emailHint,
                            controller: _emailController,
                            prefixIcon: Icons.email_outlined,
                            validator: (String? value) =>
                                _emailValidator(value, l10n),
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            autocorrect: false,
                            enableSuggestions: false,
                          ),
                          const SizedBox(height: 8),
                          AppTextField(
                            label: l10n.passwordLabel,
                            hint: l10n.passwordHint,
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline,
                            validator: (String? value) =>
                                _passwordValidator(value, l10n),
                            textInputAction: TextInputAction.done,
                            obscureText: true,
                            autofillHints: const [AutofillHints.password],
                            autocorrect: false,
                            enableSuggestions: false,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: () {
                                // TODO(auth): implement forgot password.
                              },
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(l10n.forgotPassword),
                            ),
                          ),
                          const SizedBox(height: 3),
                          SizedBox(
                            width: double.infinity,
                            child: AppButton(
                              label: l10n.loginButton,
                              onPressed: _submit,
                              isLoading: isLoading,
                              trailingIcon: Icons.arrow_forward_rounded,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(color: AppColors.primaryDeep),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Text(l10n.loginOr),
                              ),
                              Expanded(
                                child: Divider(color: AppColors.primaryDeep),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                // TODO(auth): implement Google sign-in.
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.onPrimary,
                                side: const BorderSide(
                                  color: AppColors.onPrimary,
                                ),
                                minimumSize: const Size.fromHeight(48),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(l10n.continueWithGoogle),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(l10n.noAccount),
                              TextButton(
                                onPressed: () =>
                                    context.goNamed(RouteNames.signup),
                                style: TextButton.styleFrom(
                                  minimumSize: Size.zero,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                child: Text(
                                  l10n.createAccount,
                                  style: AppTextStyles.body.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

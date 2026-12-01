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
import 'package:hetta/features/auth/presentation/cubit/signup_cubit.dart';
import 'package:hetta/features/auth/presentation/cubit/signup_state.dart';
import 'package:hetta/features/auth/presentation/login_failure_message.dart';
import 'package:material_ui/material_ui.dart';

const String _signupMascotAsset = 'assets/images/auth/signup_mascot.png';
const double _authMascotHeight = 205;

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

  String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocConsumer<SignupCubit, SignupState>(
      listener: (BuildContext context, SignupState state) {
        if (state is SignupSuccess) {
          context.goNamed(RouteNames.otp, extra: state.email);
        } else if (state is SignupFailureState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(loginFailureMessage(l10n, state.failure))),
            );
        }
      },
      builder: (BuildContext context, SignupState state) {
        final bool isLoading = state is SignupLoading;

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
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: IconButton(
                            onPressed: isLoading
                                ? null
                                : () => context.goNamed(RouteNames.login),
                            icon: const Icon(Icons.arrow_back_rounded),
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const HettaLogo(
                          width: 92,
                          height: 68,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.signupTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.display.copyWith(
                            fontSize: 28,
                            color: AppColors.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.signupSubtitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 14,
                            color: AppColors.onPrimary,
                          ),
                        ),
                        SizedBox(
                          height: _authMascotHeight,
                          width: double.infinity,
                          child: Image.asset(
                            _signupMascotAsset,
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                            excludeFromSemantics: true,
                          ),
                        ),
                        AppTextField(
                          label: l10n.fullNameLabel,
                          hint: l10n.fullNameHint,
                          controller: _nameController,
                          prefixIcon: Icons.person_outline,
                          validator: (String? value) =>
                              _required(value, l10n.nameRequired),
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.name],
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          label: l10n.emailLabel,
                          hint: l10n.emailHint,
                          controller: _emailController,
                          prefixIcon: Icons.email_outlined,
                          validator: (String? value) {
                            return switch (Validators.validateEmail(
                              value ?? '',
                            )) {
                              null => null,
                              ValidationError.requiredField =>
                                l10n.emailRequired,
                              _ => l10n.emailInvalid,
                            };
                          },
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          enableSuggestions: false,
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          label: l10n.passwordLabel,
                          hint: l10n.passwordHint,
                          controller: _passwordController,
                          prefixIcon: Icons.lock_outline,
                          validator: (String? value) =>
                              _required(value, l10n.passwordRequired),
                          textInputAction: TextInputAction.next,
                          obscureText: true,
                          autofillHints: const [AutofillHints.newPassword],
                          autocorrect: false,
                          enableSuggestions: false,
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          label: l10n.confirmPasswordLabel,
                          hint: l10n.confirmPasswordHint,
                          controller: _confirmController,
                          prefixIcon: Icons.lock_outline,
                          validator: (String? value) {
                            if (value == null || value.isEmpty) {
                              return l10n.confirmPasswordRequired;
                            }
                            return value == _passwordController.text
                                ? null
                                : l10n.passwordMismatch;
                          },
                          textInputAction: TextInputAction.done,
                          obscureText: true,
                          autofillHints: const [AutofillHints.newPassword],
                          autocorrect: false,
                          enableSuggestions: false,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            label: l10n.signupButton,
                            onPressed: _submit,
                            isLoading: isLoading,
                            trailingIcon: Icons.arrow_forward_rounded,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.alreadyHaveAccount),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => context.goNamed(RouteNames.login),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                l10n.loginLink,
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
        );
      },
    );
  }
}

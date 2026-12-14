import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// The sign-up button and the link back to login.
class SignupFooter extends StatelessWidget {
  const SignupFooter({
    super.key,
    required this.isLoading,
    required this.onSubmit,
  });

  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: AppButton(
            label: l10n.signupButton,
            onPressed: onSubmit,
            isLoading: isLoading,
            trailingIcon: AppIcons.arrowForward,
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
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l10n.loginLink,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

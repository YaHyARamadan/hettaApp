import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_mascot.dart';
import 'package:material_ui/material_ui.dart';

const String _mascotAsset = 'assets/images/auth/signup_mascot.png';

/// Back, the logo, the sign-up text and the mascot above the form.
class SignupHeader extends StatelessWidget {
  const SignupHeader({super.key, required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AuthBackButton(
          onPressed: isLoading ? null : () => context.goNamed(RouteNames.login),
        ),
        const HettaLogo(width: 92, height: 68, excludeFromSemantics: true),
        const SizedBox(height: 2),
        AuthHeading(title: l10n.signupTitle, subtitle: l10n.signupSubtitle),
        const AuthMascot(asset: _mascotAsset),
      ],
    );
  }
}

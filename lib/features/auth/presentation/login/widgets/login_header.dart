import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_mascot.dart';
import 'package:material_ui/material_ui.dart';

const String _mascotAsset = 'assets/images/login/login_mascot.png';

/// The logo, the welcome text and the mascot above the login form.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        // The logo art has marks on its right, so nudge it to look centered.
        Transform.translate(
          offset: const Offset(18, 0),
          child: const HettaLogo(
            width: 100,
            height: 74,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(height: 2),
        AuthHeading(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        const SizedBox(height: 4),
        const AuthMascot(asset: _mascotAsset),
        const SizedBox(height: 2),
      ],
    );
  }
}

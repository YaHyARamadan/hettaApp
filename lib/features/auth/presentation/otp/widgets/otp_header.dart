import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_mascot.dart';
import 'package:material_ui/material_ui.dart';

const String _mascotAsset = 'assets/images/auth/otp_mascot.png';

/// Back, the logo, the mascot and the "enter the code" text above the pin.
class OtpHeader extends StatelessWidget {
  const OtpHeader({super.key, required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AuthBackButton(onPressed: isLoading ? null : () => context.pop()),
        const HettaLogo(width: 112, height: 82, excludeFromSemantics: true),
        const SizedBox(height: 18),
        const AuthMascot(
          asset: _mascotAsset,
          height: 220,
          alignment: Alignment.center,
        ),
        const SizedBox(height: 18),
        AuthHeading(
          title: l10n.otpTitle,
          subtitle: l10n.otpSubtitle,
          subtitleSize: 15,
          gap: 8,
        ),
        const SizedBox(height: 26),
      ],
    );
  }
}

import 'package:hetta/core/widgets/hetta_brand_tile.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:material_ui/material_ui.dart';

/// The brand tile and the welcome text above the login form.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const HettaBrandTile(size: 84, heroTag: HettaBrandTile.defaultHeroTag),
        const SizedBox(height: 24),
        AuthHeading(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        const SizedBox(height: 32),
      ],
    );
  }
}

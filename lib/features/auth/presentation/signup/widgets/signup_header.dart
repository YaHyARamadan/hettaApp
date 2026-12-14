import 'package:hetta/core/widgets/hetta_brand_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:material_ui/material_ui.dart';

/// Back, the brand tile and the sign-up text above the form.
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
        const HettaBrandTile(size: 72),
        const SizedBox(height: 20),
        AuthHeading(title: l10n.signupTitle, subtitle: l10n.signupSubtitle),
        const SizedBox(height: 28),
      ],
    );
  }
}

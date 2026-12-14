import 'package:hetta/core/widgets/hetta_brand_tile.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:hetta/features/auth/presentation/widgets/auth_heading.dart';
import 'package:material_ui/material_ui.dart';

/// Back, the brand tile and the "enter the code" text above the pin.
class OtpHeader extends StatelessWidget {
  const OtpHeader({super.key, required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        AuthBackButton(onPressed: isLoading ? null : () => context.pop()),
        const HettaBrandTile(size: 72),
        const SizedBox(height: 28),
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

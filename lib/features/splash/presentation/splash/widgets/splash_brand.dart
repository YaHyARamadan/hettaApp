import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';

/// The logo, the name and the tagline, arriving one after the other: the
/// logo settles in with a soft spring, then the words rise and fade in.
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const HettaLogo(width: 96, height: 96, onBrand: true)
            .animate()
            .fadeIn(duration: 300.ms)
            .scale(
              begin: const Offset(0.6, 0.6),
              end: const Offset(1, 1),
              duration: 650.ms,
              curve: Curves.easeOutBack,
            ),
        const SizedBox(height: 24),
        Text(
              l10n.appName,
              style: AppTextStyles.display.copyWith(
                letterSpacing: 4,
                color: AppColors.inkSolid,
              ),
            )
            .animate(delay: 450.ms)
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
        const SizedBox(height: 8),
        Text(
              l10n.appSlogan,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.inkSolid.withValues(alpha: 0.75),
              ),
            )
            .animate(delay: 650.ms)
            .fadeIn(duration: 400.ms)
            .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
      ],
    );
  }
}

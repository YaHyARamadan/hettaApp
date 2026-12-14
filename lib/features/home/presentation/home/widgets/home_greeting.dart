import 'package:flutter_animate/flutter_animate.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The two-line promise at the top of home, the second line in the accent.
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${l10n.homeHeroLine1}\n'),
            TextSpan(
              text: l10n.homeHeroLine2,
              style: TextStyle(color: AppColors.ink500),
            ),
          ],
        ),
        style: AppTextStyles.headline.copyWith(
          fontSize: 20,
          color: AppColors.ink900,
        ),
      ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.2, end: 0),
    );
  }
}

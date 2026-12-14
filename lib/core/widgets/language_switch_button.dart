import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A small pill that switches between Arabic and English, for screens shown
/// before sign-in. It names the other language in that language, so a
/// reader of either can find it.
class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final String other = arabic ? l10n.languageEnglish : l10n.languageArabic;
    return Semantics(
      button: true,
      label: other,
      child: TextButton.icon(
        onPressed: () {
          HapticFeedback.selectionClick();
          context.read<LocaleCubit>().choose(arabic ? 'en' : 'ar');
        },
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink900,
          backgroundColor: AppColors.surface.withValues(alpha: 0.85),
          minimumSize: const Size(48, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
        icon: const Icon(AppIcons.language, size: 18),
        label: Text(other),
      ),
    );
  }
}

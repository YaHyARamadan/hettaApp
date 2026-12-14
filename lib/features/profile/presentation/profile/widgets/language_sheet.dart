import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/presentation/locale_cubit.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/appearance_option.dart';
import 'package:material_ui/material_ui.dart';

/// Arabic, English or like the phone. Saved on the device; every screen
/// switches at once, with the right reading direction.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<LocaleCubit>(),
      child: const LanguageSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? selected = context.watch<LocaleCubit>().state?.languageCode;
    final LocaleCubit cubit = context.read<LocaleCubit>();
    final List<(String?, IconData, String)> options = [
      (null, Icons.phone_iphone_rounded, l10n.languagePhone),
      ('ar', AppIcons.language, l10n.languageArabic),
      ('en', AppIcons.language, l10n.languageEnglish),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.profileLanguage, style: AppTextStyles.headline),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (code, icon, label) in options)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppearanceOption(
                      icon: icon,
                      label: label,
                      selected: code == selected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                        if (code == null) {
                          cubit.followPhone();
                        } else {
                          cubit.choose(code);
                        }
                      },
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

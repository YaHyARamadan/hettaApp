import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/theme/theme_mode_cubit.dart';
import 'package:hetta/features/profile/presentation/profile/widgets/appearance_option.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or like the phone. The choice applies at once, everywhere.
class AppearanceSheet extends StatelessWidget {
  const AppearanceSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => BlocProvider.value(
      value: context.read<ThemeModeCubit>(),
      child: const AppearanceSheet(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeMode selected = context.watch<ThemeModeCubit>().state;
    final List<(ThemeMode, IconData, String)> options = [
      (ThemeMode.system, Icons.brightness_auto_rounded, l10n.appearanceSystem),
      (ThemeMode.light, Icons.light_mode_rounded, l10n.appearanceLight),
      (ThemeMode.dark, Icons.dark_mode_rounded, l10n.appearanceDark),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.profileAppearance, style: AppTextStyles.headline),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (mode, icon, label) in options)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: AppearanceOption(
                      icon: icon,
                      label: label,
                      selected: mode == selected,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop();
                        context.read<ThemeModeCubit>().choose(mode);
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

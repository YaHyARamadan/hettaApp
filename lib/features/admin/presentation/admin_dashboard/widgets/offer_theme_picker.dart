import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/shared/domain/entities/offer.dart';
import 'package:hetta/shared/presentation/offer_theme_style.dart';
import 'package:material_ui/material_ui.dart';

/// The color styles an offer banner can take, as round swatches.
class OfferThemePicker extends StatelessWidget {
  const OfferThemePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final OfferTheme selected;
  final ValueChanged<OfferTheme> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.adminOfferStyle,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          children: [
            for (final OfferTheme theme in OfferTheme.values)
              Semantics(
                selected: theme == selected,
                button: true,
                label: theme.name,
                child: InkResponse(
                  onTap: () => onChanged(theme),
                  radius: 28,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: OfferThemeStyle.of(theme).gradient,
                      border: Border.all(
                        color: theme == selected
                            ? AppColors.onSurface
                            : AppColors.line,
                        width: theme == selected ? 3 : 1,
                      ),
                    ),
                    child: theme == selected
                        ? Icon(
                            AppIcons.check,
                            color: OfferThemeStyle.of(theme).foreground,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

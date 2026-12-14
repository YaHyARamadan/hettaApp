import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The top of "order anything": what it is in one quiet line, and a link
/// to how it works.
class RequestHero extends StatelessWidget {
  const RequestHero({super.key, required this.onHowItWorks});

  final VoidCallback onHowItWorks;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.requestIntro,
              style: AppTextStyles.caption.copyWith(color: AppColors.ink500),
            ),
          ),
          TextButton.icon(
            onPressed: onHowItWorks,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              visualDensity: VisualDensity.compact,
              textStyle: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(AppIcons.info, size: 16),
            label: Text(l10n.requestHowItWorks),
          ),
        ],
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/app_layout.dart';
import 'package:material_ui/material_ui.dart';

const String _pizzaAsset = 'assets/images/home/offer_pizza.png';

/// "Still craving? Find more delicious items!" under the favorites.
class CravingBanner extends StatelessWidget {
  const CravingBanner({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      // Grows with its content (larger text, a longer translation) instead
      // of overflowing a fixed height.
      constraints: const BoxConstraints(minHeight: 120),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 128, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.favoritesCravingTitle,
                  style: AppTextStyles.title.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                Text(
                  l10n.favoritesCravingSubtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onBrowse,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(AppIcons.arrowForward, size: 16),
                  label: Text(l10n.favoritesBrowseNow),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.action,
                    foregroundColor: AppColors.onAction,
                    minimumSize: const Size(0, 48),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            end: -32,
            top: 8,
            bottom: -24,
            child: Image.asset(
              _pizzaAsset,
              width: context.scaled(160),
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ],
      ),
    );
  }
}

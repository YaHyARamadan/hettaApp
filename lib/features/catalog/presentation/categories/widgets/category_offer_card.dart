import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

const String _pizzaAsset = 'assets/images/home/offer_pizza.png';

/// The "Special offers — up to 50% off" banner that opens the offers page.
class CategoryOfferCard extends StatelessWidget {
  const CategoryOfferCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.primaryDeep,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 104,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 152, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.categoriesOfferTitle,
                      style: AppTextStyles.title.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSecondary,
                      ),
                    ),
                    Text(
                      l10n.categoriesOfferSubtitle,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                end: -24,
                top: -8,
                bottom: -16,
                child: Image.asset(
                  _pizzaAsset,
                  width: 180,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

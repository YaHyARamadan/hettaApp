import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A red pill with "{percent}% off", for a product or a place on sale.
/// [compact] is the small one that sits on a picture's corner.
class AppDiscountBadge extends StatelessWidget {
  const AppDiscountBadge({
    super.key,
    required this.percent,
    this.compact = false,
  });

  final int percent;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: compact ? 8 : 12,
      vertical: compact ? 2 : 4,
    ),
    decoration: const ShapeDecoration(
      color: AppColors.error,
      shape: StadiumBorder(),
    ),
    child: Text(
      AppLocalizations.of(context).productDiscount(percent),
      style: AppTextStyles.caption.copyWith(
        fontSize: compact ? 11 : null,
        fontWeight: FontWeight.w700,
        color: AppColors.onError,
      ),
    ),
  );
}

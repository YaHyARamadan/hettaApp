import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Who the delivery is for and how riders rated them, or "new customer".
class WorkCustomerLine extends StatelessWidget {
  const WorkCustomerLine({
    super.key,
    required this.name,
    required this.rating,
    required this.ratings,
  });

  final String name;
  final double? rating;
  final int ratings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double? stars = rating;
    final TextStyle style = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return Row(
      children: [
        if (name.isNotEmpty)
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        if (name.isNotEmpty) const SizedBox(width: 6),
        if (stars != null && ratings > 0) ...[
          Icon(AppIcons.star, size: 14, color: AppColors.star),
          const SizedBox(width: 2),
          Text(
            l10n.workCustomerRating(stars.toStringAsFixed(1), ratings),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ] else
          Text(l10n.workNewCustomer, style: style),
      ],
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The stars the user gave this order.
class OrderRatingNote extends StatelessWidget {
  const OrderRatingNote({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(AppIcons.star, color: AppColors.primaryDeep),
      const SizedBox(width: 8),
      Text(
        AppLocalizations.of(context).orderRatedAs(stars),
        style: AppTextStyles.body.copyWith(color: AppColors.onSurface),
      ),
    ],
  );
}

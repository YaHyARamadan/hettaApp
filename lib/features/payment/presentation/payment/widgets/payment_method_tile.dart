import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_radio_indicator.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// One payment row. Pass [selected] to show the radio indicator; leave it null
/// for an action row such as "Add new card".
class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.selected,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: selected != null,
    checked: selected,
    child: AppSurfaceCard(
      onTap: onTap,
      selected: selected ?? false,
      child: Row(
        children: [
          leading,
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          if (selected != null) ...[
            const SizedBox(width: 8),
            AppRadioIndicator(selected: selected!),
          ],
        ],
      ),
    ),
  );
}

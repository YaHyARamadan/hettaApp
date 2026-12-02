import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// A bottom sheet with five stars to rate an order.
class RateOrderSheet extends StatefulWidget {
  const RateOrderSheet({super.key, required this.onSubmit});

  final ValueChanged<int> onSubmit;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<int> onSubmit,
  }) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surfaceCream,
    showDragHandle: true,
    builder: (_) => RateOrderSheet(onSubmit: onSubmit),
  );

  @override
  State<RateOrderSheet> createState() => _RateOrderSheetState();
}

class _RateOrderSheetState extends State<RateOrderSheet> {
  int _stars = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.orderRateTitle,
              style: AppTextStyles.title.copyWith(color: AppColors.onSurface),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: l10n.orderRateStar(star),
                    onPressed: () => setState(() => _stars = star),
                    icon: Icon(
                      star <= _stars ? AppIcons.star : AppIcons.rate,
                      size: 36,
                      color: AppColors.primaryDeep,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.orderRateSubmit,
              onPressed: _stars == 0
                  ? null
                  : () {
                      widget.onSubmit(_stars);
                      Navigator.of(context).pop();
                    },
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The trust note under the methods: a shield and a one-line reassurance.
class PaymentSecurityNote extends StatelessWidget {
  const PaymentSecurityNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surfaceCream.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(AppIcons.shield, color: AppColors.onSurface),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            AppLocalizations.of(context).paymentSecurityNote,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    ),
  );
}

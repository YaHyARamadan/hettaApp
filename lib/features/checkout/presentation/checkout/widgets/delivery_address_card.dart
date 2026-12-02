import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:material_ui/material_ui.dart';

/// The address the order goes to, with its label and "Change address".
/// Without an address it asks the user to add one.
class DeliveryAddressCard extends StatelessWidget {
  const DeliveryAddressCard({
    super.key,
    required this.address,
    required this.onChange,
  });

  final Address? address;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Address? current = address;
    return AppSurfaceCard(
      onTap: onChange,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(AppIcons.location, color: AppColors.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.checkoutDeliveryAddress,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (current != null) _LabelChip(label: current.label),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  current == null
                      ? l10n.checkoutNoAddress
                      : '${current.street}, ${current.city}',
                  style: AppTextStyles.body.copyWith(
                    color: current == null
                        ? AppColors.error
                        : AppColors.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.checkoutChangeAddress,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ],
            ),
          ),
          const Icon(AppIcons.chevronForward, color: AppColors.onSurface),
        ],
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: const ShapeDecoration(
      color: AppColors.primary,
      shape: StadiumBorder(),
    ),
    child: Text(
      label,
      style: AppTextStyles.caption.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.onSurface,
      ),
    ),
  );
}

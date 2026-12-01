import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/addresses/domain/entities/address.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/address_type_icon.dart';
import 'package:hetta/features/addresses/presentation/addresses/widgets/default_badge.dart';
import 'package:material_ui/material_ui.dart';

class AddressCard extends StatelessWidget {
  const AddressCard({super.key, required this.address, required this.onTap});

  final Address address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppSurfaceCard(
    onTap: onTap,
    child: Row(
      children: [
        AddressTypeIcon(type: address.type),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                address.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${address.street}\n${address.city}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (address.isDefault) ...[
              const DefaultBadge(),
              const SizedBox(height: 8),
            ],
            const Icon(AppIcons.chevronForward, color: AppColors.onSurface),
          ],
        ),
      ],
    ),
  );
}

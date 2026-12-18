import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// Delivery is as soon as possible; scheduled delivery isn't offered yet.
class DeliveryTimeCard extends StatelessWidget {
  const DeliveryTimeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The shop's own estimate, from the database.
    final int minutes = context.select(
      (CartCubit cubit) => cubit.state.pricing.etaMinutes,
    );
    return AppSurfaceCard(
      child: Row(
        children: [
          Icon(AppIcons.timer, color: AppColors.onSurface),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.checkoutDeliveryTime,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
          ),
          if (minutes > 0)
            Text(
              l10n.checkoutAsap(minutes),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
        ],
      ),
    );
  }
}

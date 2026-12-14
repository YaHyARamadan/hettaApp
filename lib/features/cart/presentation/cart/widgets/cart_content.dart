import 'package:hetta/core/theme/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_price_summary.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/core/widgets/app_swipe_to_delete.dart';
import 'package:hetta/features/cart/domain/entities/cart_item.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/cart_item_tile.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/free_delivery_banner.dart';
import 'package:hetta/features/cart/presentation/cart/widgets/promo_code_tile.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:material_ui/material_ui.dart';

/// The cart's lines, promo code and price summary.
class CartContent extends StatelessWidget {
  const CartContent({super.key, required this.state});

  final CartState state;

  /// Removes the line and offers to undo it.
  void _remove(BuildContext context, CartItem item) {
    final CartCubit cubit = context.read<CartCubit>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int index = state.items.indexOf(item);
    cubit.remove(item.key);
    AppSnackBar.show(
      context,
      l10n.cartRemoved,
      actionLabel: l10n.commonUndo,
      onAction: () => cubit.restore(item, index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final CartCubit cubit = context.read<CartCubit>();
    final CartSummary summary = state.summary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        FreeDeliveryBanner(
          subtotalInPiasters: summary.subtotalInPiasters,
          freeFromInPiasters: state.pricing.freeDeliveryFromInPiasters,
          isMember: state.pricing.isMember,
        ),
        const SizedBox(height: 8),
        AppSurfaceCard(
          child: Column(
            children: [
              for (final item in state.items)
                AppSwipeToDelete(
                  key: ValueKey(item.key),
                  itemKey: ValueKey('swipe-${item.key}'),
                  onDelete: () => _remove(context, item),
                  child: CartItemTile(
                    item: item,
                    onIncrement: () => cubit.increment(item.key),
                    onDecrement: () => cubit.decrement(item.key),
                    onRemove: () => _remove(context, item),
                  ),
                ),
              Divider(height: 20, color: AppColors.line),
              AppPriceSummary(
                subtotalInPiasters: summary.subtotalInPiasters,
                deliveryFeeInPiasters: summary.deliveryFeeInPiasters,
                discountInPiasters: summary.discountInPiasters,
                totalInPiasters: summary.totalInPiasters,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        PromoCodeTile(
          status: state.promoStatus,
          appliedCode: state.promoCode,
          onApply: cubit.applyPromo,
        ),
      ],
    );
  }
}

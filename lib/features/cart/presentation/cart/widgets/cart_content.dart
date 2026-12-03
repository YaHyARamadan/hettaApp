import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/widgets/app_price_summary.dart';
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

  @override
  Widget build(BuildContext context) {
    final CartCubit cubit = context.read<CartCubit>();
    final CartSummary summary = state.summary;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        FreeDeliveryBanner(
          freeFromInPiasters: state.pricing.freeDeliveryFromInPiasters,
        ),
        const SizedBox(height: 16),
        AppSurfaceCard(
          child: Column(
            children: [
              for (final item in state.items)
                CartItemTile(
                  key: ValueKey(item.key),
                  item: item,
                  onIncrement: () => cubit.increment(item.key),
                  onDecrement: () => cubit.decrement(item.key),
                  onRemove: () => cubit.remove(item.key),
                ),
              const Divider(height: 24),
              AppPriceSummary(
                subtotalInPiasters: summary.subtotalInPiasters,
                deliveryFeeInPiasters: summary.deliveryFeeInPiasters,
                discountInPiasters: summary.discountInPiasters,
                totalInPiasters: summary.totalInPiasters,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PromoCodeTile(
          status: state.promoStatus,
          appliedCode: state.promoCode,
          onApply: cubit.applyPromo,
        ),
      ],
    );
  }
}

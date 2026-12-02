import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_price_summary.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:material_ui/material_ui.dart';

/// The cart's totals, read from the app-wide CartCubit.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CartCubit, CartState, CartSummary>(
        selector: (state) => state.summary,
        builder: (BuildContext context, CartSummary summary) => AppSurfaceCard(
          child: Column(
            children: [
              AppSectionHeader(
                title: AppLocalizations.of(context).checkoutOrderSummary,
              ),
              AppPriceSummary(
                subtotalInPiasters: summary.subtotalInPiasters,
                deliveryFeeInPiasters: summary.deliveryFeeInPiasters,
                discountInPiasters: summary.discountInPiasters,
                totalInPiasters: summary.totalInPiasters,
              ),
            ],
          ),
        ),
      );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_price_summary.dart';
import 'package:hetta/core/widgets/app_section_header.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/domain/entities/cart_summary.dart';
import 'package:hetta/features/checkout/domain/entities/delivery_quote.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_state.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/credit_summary_lines.dart';
import 'package:hetta/features/checkout/presentation/checkout/widgets/delivery_quote_note.dart';
import 'package:material_ui/material_ui.dart';

/// The order's totals with the server's delivery price for the chosen
/// address: the same numbers place_order charges.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final DeliveryQuote? quote = context.select<CheckoutCubit, DeliveryQuote?>(
      (cubit) => switch (cubit.state) {
        CheckoutReady(:final quote) => quote,
        _ => null,
      },
    );
    final bool quoting = context.select<CheckoutCubit, bool>(
      (cubit) =>
          cubit.state is CheckoutReady &&
          (cubit.state as CheckoutReady).isQuoting,
    );
    final bool useCredit = context.select<CheckoutCubit, bool>(
      (cubit) => switch (cubit.state) {
        CheckoutReady(:final useCredit) => useCredit,
        _ => false,
      },
    );
    final CartSummary summary = context.select<CartCubit, CartSummary>(
      (cubit) => cubit.state.summaryWith(quote?.feeInPiasters),
    );
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(
            title: AppLocalizations.of(context).checkoutOrderSummary,
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: quoting ? 0.5 : 1,
            child: AppPriceSummary(
              subtotalInPiasters: summary.subtotalInPiasters,
              deliveryFeeInPiasters: summary.deliveryFeeInPiasters,
              discountInPiasters: summary.discountInPiasters,
              totalInPiasters: summary.totalInPiasters,
            ),
          ),
          if (useCredit)
            CreditSummaryLines(totalInPiasters: summary.totalInPiasters),
          if (quote != null) DeliveryQuoteNote(quote: quote),
        ],
      ),
    );
  }
}

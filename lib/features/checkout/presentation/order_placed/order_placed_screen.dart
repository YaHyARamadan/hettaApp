import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_bottom_action_bar.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_gradient_background.dart';
import 'package:hetta/features/checkout/presentation/order_placed/widgets/back_home_button.dart';
import 'package:hetta/features/checkout/presentation/order_placed/widgets/eta_card.dart';
import 'package:hetta/features/checkout/presentation/order_placed/widgets/order_placed_header.dart';
import 'package:material_ui/material_ui.dart';

const String _riderAsset = 'assets/images/delivery_mann.png';

/// The confirmation after placing an order: the peak moment of the flow.
class OrderPlacedScreen extends StatelessWidget {
  const OrderPlacedScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    bottomNavigationBar: AppBottomActionBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            label: AppLocalizations.of(context).orderPlacedTrack,
            trailingIcon: AppIcons.arrowForward,
            onPressed: () => context.goNamed(
              RouteNames.orderDetails,
              pathParameters: {'orderId': orderId},
            ),
          ),
          const SizedBox(height: 12),
          const BackHomeButton(),
        ],
      ),
    ),
    body: AppGradientBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        children: [
          OrderPlacedHeader(orderId: orderId),
          const SizedBox(height: 24),
          Image.asset(_riderAsset, height: 200, excludeFromSemantics: true),
          const SizedBox(height: 16),
          EtaCard(
            minutes: context.select(
              (CartCubit cubit) => cubit.state.pricing.etaMinutes,
            ),
          ),
        ],
      ),
    ),
  );
}

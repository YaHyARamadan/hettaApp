import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_state.dart';
import 'package:hetta/features/checkout/presentation/checkout/cubit/checkout_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Tells checkout what is in the cart (subtotal and store), now and after
/// every change, so the delivery is priced for this very order.
class CheckoutCartSync extends StatefulWidget {
  const CheckoutCartSync({super.key, required this.child});

  final Widget child;

  @override
  State<CheckoutCartSync> createState() => _CheckoutCartSyncState();
}

class _CheckoutCartSyncState extends State<CheckoutCartSync> {
  @override
  void initState() {
    super.initState();
    _sync(context.read<CartCubit>().state);
  }

  void _sync(CartState cart) {
    context.read<CheckoutCubit>().setCart(
      subtotalInPiasters: cart.summary.subtotalInPiasters,
      storeId: cart.items.firstOrNull?.product.storeId,
    );
  }

  @override
  Widget build(BuildContext context) => BlocListener<CartCubit, CartState>(
    listener: (context, cart) => _sync(cart),
    child: widget.child,
  );
}

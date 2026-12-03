import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the delivery rules and the user's membership again when the screen
/// around it opens, so the prices shown are the ones the server will charge.
class PricingRefresher extends StatefulWidget {
  const PricingRefresher({super.key, required this.child});

  final Widget child;

  @override
  State<PricingRefresher> createState() => _PricingRefresherState();
}

class _PricingRefresherState extends State<PricingRefresher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CartCubit>().refreshPricing();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

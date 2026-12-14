import 'package:hetta/features/rider/presentation/rider_orders/widgets/rider_orders_view.dart';
import 'package:material_ui/material_ui.dart';

/// The rider's Orders tab: the ones they carry and the ones they finished.
/// The orders come from the rider's shell.
class RiderOrdersScreen extends StatelessWidget {
  const RiderOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) => const RiderOrdersView();
}

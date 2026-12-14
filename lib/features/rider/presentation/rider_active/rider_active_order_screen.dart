import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/di/injection_container.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/features/chat/chat.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_active_header.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_quick_actions.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The order the rider carries: the chat with the customer, the order and
/// its way at the top, and the next step's button above the input bar
/// (at the restaurant, picked up with a photo, at the door, delivered
/// with a photo), then a rating for the customer.
class RiderActiveOrderScreen extends StatelessWidget {
  const RiderActiveOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RiderOrdersCubit>()..load(),
    child: ChatScreen(
      orderId: orderId,
      title: AppLocalizations.of(context).riderOrderTitle(orderId),
      header: RiderActiveHeader(orderId: orderId),
      footer: RiderQuickActions(orderId: orderId),
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_state.dart';
import 'package:hetta/features/orders/presentation/order_details/widgets/rate_order_sheet.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:material_ui/material_ui.dart';

/// Opened from the "rate your rider" notification: once the order is
/// loaded, and if it is delivered and not rated yet, the stars come up.
class RatePromptListener extends StatefulWidget {
  const RatePromptListener({super.key, required this.child});

  final Widget child;

  @override
  State<RatePromptListener> createState() => _RatePromptListenerState();
}

class _RatePromptListenerState extends State<RatePromptListener> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) =>
      BlocListener<OrderDetailsCubit, OrderDetailsState>(
        listenWhen: (_, state) => !_asked && state is OrderDetailsLoaded,
        listener: (context, state) {
          _asked = true;
          final details = (state as OrderDetailsLoaded).details;
          if (details.status != OrderStatus.delivered ||
              details.rating != null) {
            return;
          }
          RateOrderSheet.show(
            context,
            onSubmit: context.read<OrderDetailsCubit>().rate,
          );
        },
        child: widget.child,
      );
}

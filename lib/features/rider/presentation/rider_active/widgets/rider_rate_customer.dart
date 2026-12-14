import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// After delivering, the rider gives the customer 1 to 5 stars. Other
/// riders see the average on the customer's next orders.
class RiderRateCustomer extends StatefulWidget {
  const RiderRateCustomer({super.key, required this.order});

  final StaffOrder order;

  @override
  State<RiderRateCustomer> createState() => _RiderRateCustomerState();
}

class _RiderRateCustomerState extends State<RiderRateCustomer> {
  int _stars = 0;
  bool _saved = false;

  Future<void> _rate(int stars) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    setState(() => _stars = stars);
    final bool saved = await RiderActionRunner.run(
      context,
      () => cubit.rateCustomer(widget.order, stars),
    );
    if (mounted) setState(() => _saved = saved);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _saved ? l10n.riderRateThanks : l10n.riderRateCustomer,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int star = 1; star <= 5; star++)
              IconButton(
                tooltip: l10n.riderRateStars(star),
                onPressed: () => _rate(star),
                icon: Icon(
                  star <= _stars ? AppIcons.star : AppIcons.starOutline,
                  size: 32,
                  color: star <= _stars ? AppColors.star : AppColors.ink500,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

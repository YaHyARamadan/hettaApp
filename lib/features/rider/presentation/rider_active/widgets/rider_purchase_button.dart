import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/rider/presentation/rider_active/widgets/rider_purchase_sheet.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// At the shop with a private order: the rider adds what they paid and
/// the receipt before they can leave with it.
class RiderPurchaseButton extends StatelessWidget {
  const RiderPurchaseButton({super.key, required this.order});

  final StaffOrder order;

  Future<void> _add(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    final purchase = await RiderPurchaseSheet.show(context, order);
    if (purchase == null || !context.mounted) return;
    await RiderActionRunner.run(
      context,
      () => cubit.setPurchase(order, purchase.amount, purchase.receipt),
    );
  }

  @override
  Widget build(BuildContext context) => AppButton(
    label: AppLocalizations.of(context).riderPurchaseAction,
    trailingIcon: AppIcons.receipt,
    onPressed: () => _add(context),
  );
}

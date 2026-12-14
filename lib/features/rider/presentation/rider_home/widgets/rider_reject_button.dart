import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/widgets/app_confirm_dialog.dart';
import 'package:hetta/core/widgets/app_snack_bar.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:material_ui/material_ui.dart';

/// Turns down an open private order after a confirmation. It leaves this
/// rider's board only: the order stays open for the other riders and the
/// customer's order is untouched (rider_reject_order).
class RiderRejectButton extends StatelessWidget {
  const RiderRejectButton({super.key, required this.order});

  final StaffOrder order;

  Future<void> _reject(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    final bool sure = await AppConfirmDialog.show(
      context,
      title: l10n.riderRejectPrivateTitle,
      message: l10n.riderRejectPrivateBody,
      confirmLabel: l10n.riderRejectPrivate,
      icon: AppIcons.close,
      destructive: true,
    );
    if (!sure || !context.mounted) return;
    if (await RiderActionRunner.run(context, () => cubit.reject(order.id)) &&
        context.mounted) {
      AppSnackBar.success(context, l10n.riderRejected);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.readableOn(AppColors.surface, AppColors.error),
      minimumSize: const Size.fromHeight(44),
    ),
    onPressed: () => _reject(context),
    icon: const Icon(AppIcons.close, size: 18),
    label: Text(AppLocalizations.of(context).riderRejectPrivate),
  );
}

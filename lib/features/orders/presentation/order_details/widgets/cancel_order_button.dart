import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/orders/presentation/order_details/cubit/order_details_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Asks to confirm, then cancels the order while the shop hasn't sent it out.
class CancelOrderButton extends StatelessWidget {
  const CancelOrderButton({super.key, required this.enabled});

  final bool enabled;

  Future<void> _confirm(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderDetailsCubit cubit = context.read<OrderDetailsCubit>();
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        title: Text(l10n.orderCancelTitle),
        content: Text(l10n.orderCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.orderCancelKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              l10n.orderCancelConfirm,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes == true) await cubit.cancel();
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: enabled ? () => _confirm(context) : null,
    child: Text(
      AppLocalizations.of(context).orderCancel,
      style: AppTextStyles.body.copyWith(
        fontWeight: FontWeight.w700,
        color: enabled ? AppColors.error : AppColors.onSurface,
      ),
    ),
  );
}

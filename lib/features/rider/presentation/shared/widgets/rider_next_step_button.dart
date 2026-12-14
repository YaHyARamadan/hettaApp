import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/features/rider/presentation/rider_home/cubit/rider_orders_cubit.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/pickup_photo_sheet.dart';
import 'package:hetta/features/rider/presentation/shared/rider_action_runner.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/domain/entities/staff_order.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:material_ui/material_ui.dart';

/// The button for the order's next step. Picking up and delivering first
/// ask for a photo of the order.
class RiderNextStepButton extends StatelessWidget {
  const RiderNextStepButton({super.key, required this.order});

  final StaffOrder order;

  Future<void> _advance(BuildContext context) async {
    final RiderOrdersCubit cubit = context.read<RiderOrdersCubit>();
    Uint8List? photo;
    final RiderStep? next = order.riderStep.next;
    if (next == RiderStep.pickedUp || next == RiderStep.delivered) {
      photo = await PickupPhotoSheet.show(
        context,
        delivery: next == RiderStep.delivered,
      );
      if (photo == null || !context.mounted) return;
    }
    await RiderActionRunner.run(
      context,
      () => cubit.advance(order, photo: photo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final RiderStep next = order.riderStep.next!;
    return AppButton(
      label: next.action(AppLocalizations.of(context)),
      trailingIcon: next.icon,
      onPressed: () => _advance(context),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/orders/domain/entities/order_tracking.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/progress_step_row.dart';
import 'package:hetta/shared/domain/entities/order_status.dart';
import 'package:hetta/shared/domain/entities/rider_step.dart';
import 'package:hetta/shared/presentation/rider_step_text.dart';
import 'package:material_ui/material_ui.dart';

/// The order step by step, as the rider marks each one: received, a rider
/// took it, at the restaurant, on the way, at your door, delivered. The
/// screen re-reads the order every few seconds, so it moves on its own.
class TrackingProgressCard extends StatelessWidget {
  const TrackingProgressCard({super.key, required this.tracking});

  final OrderTracking tracking;

  /// How many steps are finished, counting "order received" as the first.
  int get _doneCount {
    if (tracking.status == OrderStatus.delivered) {
      return RiderStep.values.length + 1;
    }
    final RiderStep? step = tracking.riderStep;
    return step == null ? 1 : step.index + 2;
  }

  ProgressStepState _stateOf(int index) {
    final int done = _doneCount;
    if (index < done) return ProgressStepState.done;
    return index == done && tracking.status != OrderStatus.cancelled
        ? ProgressStepState.current
        : ProgressStepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(String, IconData)> steps = [
      (l10n.trackPlaced, AppIcons.receipt),
      for (final RiderStep step in RiderStep.values)
        (
          step == RiderStep.accepted && tracking.riderStep == null
              ? l10n.trackWaitingRider
              : step.forCustomer(l10n),
          step.icon,
        ),
    ];
    return AppSurfaceCard(
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.trackProgressTitle,
            style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < steps.length; i++)
            ProgressStepRow(
              label: steps[i].$1,
              icon: steps[i].$2,
              state: _stateOf(i),
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

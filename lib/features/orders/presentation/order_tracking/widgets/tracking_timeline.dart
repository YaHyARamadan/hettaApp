import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/orders/domain/entities/order_status.dart';
import 'package:hetta/features/orders/presentation/order_tracking/widgets/timeline_step.dart';
import 'package:material_ui/material_ui.dart';

/// The three-step status timeline at the top of the tracking screen.
class TrackingTimeline extends StatelessWidget {
  const TrackingTimeline({super.key, required this.status});

  final OrderStatus status;

  static const List<IconData> _currentIcons = [
    AppIcons.preparing,
    AppIcons.delivery,
    AppIcons.check,
  ];

  TimelineStepState _stateOf(int index) {
    final int current = status.trackingStep;
    if (status == OrderStatus.delivered || index < current) {
      return TimelineStepState.done;
    }
    return index == current
        ? TimelineStepState.current
        : TimelineStepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> labels = [
      l10n.trackingStepPreparing,
      l10n.trackingStepOnTheWay,
      l10n.trackingStepDelivered,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int index = 0; index < labels.length; index++) ...[
          if (index > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 23),
                child: Container(
                  height: 2,
                  color: _stateOf(index) == TimelineStepState.upcoming
                      ? AppColors.onSurface.withValues(alpha: 0.2)
                      : AppColors.onSurface,
                ),
              ),
            ),
          TimelineStep(
            label: labels[index],
            icon: _currentIcons[index],
            state: _stateOf(index),
          ),
        ],
      ],
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_choice_card.dart';
import 'package:hetta/features/couriers/domain/entities/courier_application.dart';
import 'package:hetta/features/couriers/presentation/shared/courier_text.dart';
import 'package:material_ui/material_ui.dart';

/// On foot, bicycle, motorcycle or car, two by two.
class CourierVehicleSelector extends StatelessWidget {
  const CourierVehicleSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final CourierVehicle? selected;
  final ValueChanged<CourierVehicle> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget option(CourierVehicle vehicle) => Expanded(
      child: AppChoiceCard(
        icon: CourierText.vehicleIcon(vehicle),
        label: CourierText.vehicle(l10n, vehicle),
        selected: vehicle == selected,
        onTap: () => onSelected(vehicle),
      ),
    );
    return Column(
      children: [
        for (final (int i, List<CourierVehicle> row) in [
          [CourierVehicle.walking, CourierVehicle.bicycle],
          [CourierVehicle.motorcycle, CourierVehicle.car],
        ].indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              option(row.first),
              const SizedBox(width: 8),
              option(row.last),
            ],
          ),
        ],
      ],
    );
  }
}

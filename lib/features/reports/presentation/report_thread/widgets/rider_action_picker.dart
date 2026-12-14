import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/reports/domain/entities/money_decision.dart';
import 'package:material_ui/material_ui.dart';

/// Keep, suspend or ban the rider's account.
class RiderActionPicker extends StatelessWidget {
  const RiderActionPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final RiderAction value;
  final ValueChanged<RiderAction> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SegmentedButton<RiderAction>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: RiderAction.none,
          icon: const Icon(AppIcons.check),
          label: Text(l10n.riderActionNone),
        ),
        ButtonSegment(
          value: RiderAction.suspend,
          icon: const Icon(AppIcons.pause),
          label: Text(l10n.riderActionSuspend),
        ),
        ButtonSegment(
          value: RiderAction.ban,
          icon: const Icon(AppIcons.block),
          label: Text(l10n.riderActionBan),
        ),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// Opening and closing times, side by side.
class StoreHoursFields extends StatelessWidget {
  const StoreHoursFields({
    super.key,
    required this.opens,
    required this.closes,
  });

  final TextEditingController opens;
  final TextEditingController closes;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppTextField(
            label: l10n.storeOpensAt,
            hint: '09:00',
            controller: opens,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: AppTextField(
            label: l10n.storeClosesAt,
            hint: '23:00',
            controller: closes,
          ),
        ),
      ],
    );
  }
}

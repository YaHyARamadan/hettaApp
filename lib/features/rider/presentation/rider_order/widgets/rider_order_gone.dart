import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/features/rider/presentation/shared/widgets/rider_note.dart';
import 'package:material_ui/material_ui.dart';

/// Another rider took the order, or the customer cancelled it.
class RiderOrderGone extends StatelessWidget {
  const RiderOrderGone({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Align(
      alignment: Alignment.topCenter,
      child: RiderNote(
        icon: AppIcons.info,
        text: AppLocalizations.of(context).riderOrderGone,
      ),
    ),
  );
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Trash action for the orders header; asks first, then calls [onConfirmed].
class ClearHistoryButton extends StatelessWidget {
  const ClearHistoryButton({super.key, required this.onConfirmed});

  final VoidCallback onConfirmed;

  Future<void> _confirm(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        title: Text(l10n.ordersClearTitle),
        content: Text(l10n.ordersClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: Text(
              l10n.ordersClearConfirm,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes == true) onConfirmed();
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).ordersClear,
    onPressed: () => _confirm(context),
    icon: const Icon(AppIcons.delete, color: AppColors.onSurface),
  );
}

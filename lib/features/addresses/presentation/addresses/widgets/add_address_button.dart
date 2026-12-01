import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The outlined pill button under the address list.
class AddAddressButton extends StatelessWidget {
  const AddAddressButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: const Icon(AppIcons.add),
    label: Text(AppLocalizations.of(context).addressesAddNew),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.onSurface,
      minimumSize: const Size.fromHeight(56),
      shape: const StadiumBorder(),
      side: const BorderSide(color: AppColors.onSurface, width: 1.5),
      textStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

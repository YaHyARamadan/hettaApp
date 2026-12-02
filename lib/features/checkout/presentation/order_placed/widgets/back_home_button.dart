import 'package:go_router/go_router.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/routing/route_names.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The outlined "Back to home" pill.
class BackHomeButton extends StatelessWidget {
  const BackHomeButton({super.key});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () => context.goNamed(RouteNames.home),
    icon: const Icon(AppIcons.home),
    label: Text(AppLocalizations.of(context).commonBackToHome),
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.onSurface,
      minimumSize: const Size.fromHeight(56),
      shape: const StadiumBorder(),
      side: const BorderSide(color: AppColors.onSurface, width: 1.5),
      textStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

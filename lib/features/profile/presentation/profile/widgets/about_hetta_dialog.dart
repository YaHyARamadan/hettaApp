import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/hetta_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The app's name, version and a line about it.
abstract final class AboutHettaDialog {
  static Future<void> show(BuildContext context) async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: AppColors.surfaceCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const HettaLogo(width: 96),
        title: Text(
          l10n.appName,
          textAlign: TextAlign.center,
          style: AppTextStyles.title.copyWith(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.aboutTagline,
              textAlign: TextAlign.center,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.aboutVersion(info.version, info.buildNumber),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onSurface,
              shape: const StadiumBorder(),
              minimumSize: const Size(112, 48),
            ),
            child: Text(l10n.commonOk),
          ),
        ],
      ),
    );
  }
}

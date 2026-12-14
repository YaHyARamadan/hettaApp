import 'package:hetta/core/errors/failure_message.dart';
import 'package:hetta/core/errors/failures.dart';
import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_role_style.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_button.dart';
import 'package:hetta/core/widgets/app_icon_circle.dart';
import 'package:material_ui/material_ui.dart';

/// The error state for a screen that failed to load, with a retry button.
///
/// Give it the [failure] and it picks the right look: "No Internet
/// Connection" when the network is down, "Something went wrong!" otherwise.
/// Screens with their own text pass [message] instead.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    super.key,
    this.failure,
    this.message,
    this.retryLabel,
    required this.onRetry,
  }) : assert(
         failure != null || message != null,
         'Pass a failure or a message.',
       );

  final Failure? failure;
  final String? message;

  /// The retry button's label; defaults to "Try again".
  final String? retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool offline = failure is NetworkFailure;
    final String title = offline ? l10n.noInternetTitle : l10n.errorTitle;
    final String body =
        message ??
        (offline ? l10n.noInternetMessage : failureMessage(l10n, failure!));
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            offline
                ? AppIconCircle(
                    icon: AppIcons.wifiOff,
                    size: 96,
                    backgroundColor: AppColors.surfaceCream,
                  )
                : const AppIconCircle(
                    icon: AppIcons.close,
                    size: 96,
                    backgroundColor: AppColors.error,
                    iconColor: AppColors.onError,
                  ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.title.copyWith(
                fontWeight: FontWeight.w700,
                color: AppRoleStyle.of(context).contentForeground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppRoleStyle.of(context).contentForeground
                    .withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: retryLabel ?? l10n.homeRetry,
              trailingIcon: AppIcons.refresh,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

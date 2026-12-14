import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:material_ui/material_ui.dart';

/// Active, suspended or banned, as a small tinted pill.
class AccountStatusChip extends StatelessWidget {
  const AccountStatusChip({super.key, required this.status});

  final AccountStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (Color color, String label) = switch (status) {
      AccountStatus.active => (AppColors.success, l10n.accountActive),
      AccountStatus.suspended => (AppColors.warning, l10n.accountSuspended),
      AccountStatus.banned => (AppColors.error, l10n.accountBanned),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/formatters.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/features/accounts/domain/entities/managed_account.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/account_role_label.dart';
import 'package:hetta/features/accounts/presentation/admin_accounts/widgets/account_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// One account: name, email and phone, role, status, and what it carries
/// (orders, credit, money reports against it).
class AccountTile extends StatelessWidget {
  const AccountTile({super.key, required this.account, required this.onTap});

  final ManagedAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final TextStyle meta = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppSurfaceCard(
        onTap: onTap,
        borderRadius: 16,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    account.fullName.isEmpty ? account.email : account.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                AccountStatusChip(status: account.status),
              ],
            ),
            Text(
              [
                accountRoleLabel(l10n, account.role),
                account.email,
                if (account.phone.isNotEmpty) account.phone,
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: meta,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(l10n.accountOrders(account.orders), style: meta),
                Text(
                  l10n.accountCredit(
                    Formatters.formatPiasters(
                      account.creditInPiasters,
                      language,
                    ),
                  ),
                  style: meta,
                ),
                if (account.reports > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        AppIcons.report,
                        size: 14,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.accountReports(account.reports),
                        style: meta.copyWith(color: AppColors.error),
                      ),
                    ],
                  ),
              ],
            ),
            if (account.statusReason.isNotEmpty &&
                account.status != AccountStatus.active)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(account.statusReason, style: meta),
              ),
          ],
        ),
      ),
    );
  }
}

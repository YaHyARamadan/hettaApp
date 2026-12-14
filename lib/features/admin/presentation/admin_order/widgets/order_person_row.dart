import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_colors.dart';
import 'package:hetta/core/theme/app_icons.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/utils/external_links.dart';
import 'package:hetta/features/admin/domain/entities/order_person.dart';
import 'package:material_ui/material_ui.dart';

/// The customer or the rider: who they are, how to reach them, and a call
/// button when there is a number.
class OrderPersonRow extends StatelessWidget {
  const OrderPersonRow({
    super.key,
    required this.icon,
    required this.role,
    required this.person,
    this.extra = const [],
  });

  final IconData icon;
  final String role;
  final OrderPerson person;

  /// More lines under the contact details (a rider's stars).
  final List<String> extra;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle muted = AppTextStyles.caption.copyWith(
      color: AppColors.ink500,
    );
    final String contact = [
      person.phone,
      person.email,
    ].where((s) => s.isNotEmpty).join(' · ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(role, style: muted),
              Text(
                person.name.isEmpty ? '—' : person.name,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
              ),
              if (contact.isNotEmpty) Text(contact, style: muted),
              for (final String line in extra) Text(line, style: muted),
            ],
          ),
        ),
        if (person.phone.isNotEmpty)
          IconButton(
            tooltip: l10n.adminCallMember,
            onPressed: () => ExternalLinks.call(person.phone),
            icon: const Icon(AppIcons.call),
          ),
      ],
    );
  }
}

import 'package:hetta/core/l10n/app_localizations.dart';
import 'package:hetta/core/theme/app_text_styles.dart';
import 'package:hetta/core/widgets/app_surface_card.dart';
import 'package:hetta/core/widgets/app_text_field.dart';
import 'package:hetta/shared/domain/entities/user_role.dart';
import 'package:material_ui/material_ui.dart';

/// An email field with "Make rider" and "Make admin".
class AddTeamMemberCard extends StatefulWidget {
  const AddTeamMemberCard({super.key, required this.onAdd});

  /// Returns true when the role was given, so the field can be cleared.
  final Future<bool> Function(String email, UserRole role) onAdd;

  @override
  State<AddTeamMemberCard> createState() => _AddTeamMemberCardState();
}

class _AddTeamMemberCardState extends State<AddTeamMemberCard> {
  final TextEditingController _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add(UserRole role) async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final bool done = await widget.onAdd(_email.text, role);
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) _email.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppSurfaceCard(
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.adminTeamHint, style: AppTextStyles.body),
          const SizedBox(height: 8),
          AppTextField(
            label: l10n.adminTeamEmail,
            hint: l10n.emailHint,
            controller: _email,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            enableSuggestions: false,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _add(UserRole.rider),
                  child: Text(l10n.adminMakeRider),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _busy ? null : () => _add(UserRole.admin),
                  child: Text(l10n.adminMakeAdmin),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
